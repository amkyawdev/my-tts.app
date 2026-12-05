import 'dart:convert';
import 'package:http/http.dart' as http;

import '../audio/wav.dart';
import '../models/tts_models.dart';

class TtsException implements Exception {
  TtsException(this.message, {this.statusCode, this.detail});

  final String message;
  final int? statusCode;
  final String? detail;

  @override
  String toString() => detail == null ? message : '$message ($detail)';
}

class TtsService {
  TtsService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 90);

  Future<TtsResult> synthesize({
    required TtsProviderSpec provider,
    required ProviderConfig config,
    required String apiKey,
    required TtsVoice voice,
    required String text,
    required double speed,
    String? proxyUrl,
  }) {
    final proxy = (proxyUrl ?? '').trim().isEmpty ? '' : _base(proxyUrl!);
    if (provider.kind.isOffline) return _offline(provider, proxy, voice, text, speed);
    if (proxy.isNotEmpty) return _viaProxy(provider, proxy, config, apiKey, voice, text, speed);

    return switch (provider.kind) {
      ProviderKind.gemini => _gemini(provider, config, apiKey, voice, text),
      ProviderKind.elevenLabs => _elevenLabs(provider, config, apiKey, voice, text, speed),
      ProviderKind.googleCloud => _googleCloud(provider, config, apiKey, voice, text, speed),
      ProviderKind.openAiCompatible => _openAi(provider, config, apiKey, voice, text, speed),
      ProviderKind.azure => _azure(provider, config, apiKey, voice, text, speed),
      _ => throw TtsException('This provider is not available in direct mode.'),
    };
  }

  Future<List<TtsVoice>> fetchVoices({
    required TtsProviderSpec provider,
    required ProviderConfig config,
    required String apiKey,
  }) async {
    if (provider.kind != ProviderKind.elevenLabs) return const [];
    final base = _base(config.baseUrl ?? provider.baseUrl ?? 'https://api.elevenlabs.io');
    final resp = await _client
        .get(Uri.parse('$base/v1/voices'), headers: {'xi-api-key': apiKey})
        .timeout(const Duration(seconds: 30));
    if (resp.statusCode != 200) throw _error(resp);
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    return [
      for (final v in (json['voices'] as List? ?? const []))
        if (v is Map)
          TtsVoice(
            id: v['voice_id'] as String,
            label: (v['name'] as String?) ?? (v['voice_id'] as String),
            gender: ((v['labels'] as Map?)?['gender'] as String?) ?? 'neutral',
            locale: 'my-MM',
            tags: [
              if ((v['labels'] as Map?)?['accent'] is String) (v['labels'] as Map)['accent'] as String,
            ],
          ),
    ];
  }

  Future<TtsResult> _gemini(
    TtsProviderSpec provider,
    ProviderConfig config,
    String apiKey,
    TtsVoice voice,
    String text,
  ) async {
    final base = _base(config.baseUrl ?? provider.baseUrl ?? 'https://generativelanguage.googleapis.com/v1beta');
    final model = config.model ?? provider.defaultModel;
    final resp = await _client
        .post(
          Uri.parse('$base/models/$model:generateContent'),
          headers: {'content-type': 'application/json', 'x-goog-api-key': apiKey},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': _burmesePrompt(text)},
                ],
              },
            ],
            'generationConfig': {
              'responseModalities': ['AUDIO'],
              'speechConfig': {
                'voiceConfig': {'voice': voice.id},
              },
            },
          }),
        )
        .timeout(_timeout);
    if (resp.statusCode != 200) throw _error(resp);

    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    final candidates = json['candidates'] as List? ?? const [];
    if (candidates.isEmpty) {
      throw TtsException('The provider returned no audio. Try shorter text.');
    }
    final parts = ((candidates.first as Map)['content'] as Map?)?['parts'] as List? ?? const [];
    for (final part in parts) {
      if (part is! Map) continue;
      final inline = part['inlineData'] ?? part['inline_data'];
      if (inline is! Map) continue;
      final data = inline['data'] as String?;
      if (data == null) continue;
      final mime = inline['mimeType'] as String? ?? 'audio/L16;codec=pcm;rate=24000';
      final raw = base64Decode(data);
      // 3.8 models may return a finished WAV; older previews return raw PCM.
      final isRiff = raw.length > 12 && raw[0] == 0x52 && raw[1] == 0x49 && raw[2] == 0x46 && raw[3] == 0x46;
      final wav = isRiff ? raw : pcm16ToWav(raw, sampleRate: sampleRateFromMime(mime));
      return TtsResult(
        bytes: wav,
        format: AudioFormat.wav,
        providerId: provider.id,
        voiceId: voice.id,
        text: text,
        nativeSpeed: false,
      );
    }
    throw TtsException('The provider returned no audio payload.');
  }

  Future<TtsResult> _elevenLabs(
    TtsProviderSpec provider,
    ProviderConfig config,
    String apiKey,
    TtsVoice voice,
    String text,
    double speed,
  ) async {
    final base = _base(config.baseUrl ?? provider.baseUrl ?? 'https://api.elevenlabs.io');
    final model = config.model ?? provider.defaultModel;
    final resp = await _client
        .post(
          Uri.parse('$base/v1/text-to-speech/${voice.id}?output_format=mp3_44100_128'),
          headers: {'xi-api-key': apiKey, 'content-type': 'application/json', 'accept': 'audio/mpeg'},
          body: jsonEncode({
            'text': text,
            'model_id': model,
            if (_supportsLanguageCode(model)) 'language_code': 'my',
            'voice_settings': {
              'stability': 0.5,
              'similarity_boost': 0.75,
              'speed': speed.clamp(0.7, 1.2),
            },
          }),
        )
        .timeout(_timeout);
    if (resp.statusCode != 200) throw _error(resp);
    return TtsResult(
      bytes: resp.bodyBytes,
      format: AudioFormat.mp3,
      providerId: provider.id,
      voiceId: voice.id,
      text: text,
      nativeSpeed: true,
    );
  }

  Future<TtsResult> _googleCloud(
    TtsProviderSpec provider,
    ProviderConfig config,
    String apiKey,
    TtsVoice voice,
    String text,
    double speed,
  ) async {
    final base = _base(config.baseUrl ?? provider.baseUrl ?? 'https://texttospeech.googleapis.com');
    final resp = await _client
        .post(
          Uri.parse('$base/v1/text:synthesize'),
          headers: {'content-type': 'application/json', 'x-goog-api-key': apiKey},
          body: jsonEncode({
            'input': {'text': text},
            'voice': {'languageCode': voice.locale, 'name': voice.id},
            'audioConfig': {
              'audioEncoding': 'MP3',
              'speakingRate': speed.clamp(0.25, 4.0),
            },
          }),
        )
        .timeout(_timeout);
    if (resp.statusCode != 200) throw _error(resp);
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    final content = json['audioContent'] as String?;
    if (content == null) throw TtsException('The provider returned no audio payload.');
    return TtsResult(
      bytes: base64Decode(content),
      format: AudioFormat.mp3,
      providerId: provider.id,
      voiceId: voice.id,
      text: text,
      nativeSpeed: true,
    );
  }

  Future<TtsResult> _openAi(
    TtsProviderSpec provider,
    ProviderConfig config,
    String apiKey,
    TtsVoice voice,
    String text,
    double speed,
  ) async {
    final base = _base(config.baseUrl ?? provider.baseUrl ?? 'https://api.openai.com/v1');
    final resp = await _client
        .post(
          Uri.parse('$base/audio/speech'),
          headers: {'authorization': 'Bearer $apiKey', 'content-type': 'application/json'},
          body: jsonEncode({
            'model': config.model ?? provider.defaultModel,
            'input': text,
            'voice': voice.id,
            'speed': speed.clamp(0.25, 4.0),
            'response_format': 'mp3',
          }),
        )
        .timeout(_timeout);
    if (resp.statusCode != 200) throw _error(resp);
    return TtsResult(
      bytes: resp.bodyBytes,
      format: AudioFormat.mp3,
      providerId: provider.id,
      voiceId: voice.id,
      text: text,
      nativeSpeed: true,
    );
  }

  /// Every call can be relayed through the project Worker so user keys never
  /// face the provider directly from the browser.
  Future<TtsResult> _viaProxy(
    TtsProviderSpec provider,
    String proxy,
    ProviderConfig config,
    String apiKey,
    TtsVoice voice,
    String text,
    double speed,
  ) async {
    final resp = await _client
        .post(
          Uri.parse('$proxy/api/proxy'),
          headers: {'content-type': 'application/json'},
          body: jsonEncode({
            'provider': provider.id,
            'kind': provider.kind.name,
            'model': config.model ?? provider.defaultModel,
            'voice': voice.id,
            'locale': voice.locale,
            'text': text,
            'speed': speed,
            'apiKey': apiKey,
            'baseUrl': config.baseUrl ?? provider.baseUrl,
          }),
        )
        .timeout(_timeout);
    if (resp.statusCode != 200) throw _error(resp);
    final mime = resp.headers['content-type'] ?? provider.nativeFormat.mime;
    final format = mime.contains('wav')
        ? AudioFormat.wav
        : (mime.contains('mpeg') || mime.contains('mp3'))
        ? AudioFormat.mp3
        : provider.nativeFormat;
    return TtsResult(
      bytes: resp.bodyBytes,
      format: format,
      providerId: provider.id,
      voiceId: voice.id,
      text: text,
      nativeSpeed: provider.supportsSpeed,
    );
  }

  /// Edge / Facebook engines are executed by the Worker: browsers cannot speak
  /// their websocket or inference protocols directly.
  Future<TtsResult> _offline(
    TtsProviderSpec provider,
    String proxy,
    TtsVoice voice,
    String text,
    double speed,
  ) async {
    if (proxy.isEmpty) {
      throw TtsException('Offline voices need the backend proxy. Add it in Settings.');
    }
    final resp = await _client
        .post(
          Uri.parse('$proxy/api/tts'),
          headers: {'content-type': 'application/json'},
          body: jsonEncode({
            'engine': provider.kind.name,
            'text': text,
            'voice': voice.id,
            'speed': speed,
          }),
        )
        .timeout(_timeout);
    if (resp.statusCode != 200) throw _error(resp);
    final mime = resp.headers['content-type'] ?? 'audio/mpeg';
    return TtsResult(
      bytes: resp.bodyBytes,
      format: mime.contains('wav') ? AudioFormat.wav : AudioFormat.mp3,
      providerId: provider.id,
      voiceId: voice.id,
      text: text,
      nativeSpeed: true,
    );
  }

  /// Azure Speech: the only source of the native my-MM Nilar/Thiha voices.
  Future<TtsResult> _azure(
    TtsProviderSpec provider,
    ProviderConfig config,
    String apiKey,
    TtsVoice voice,
    String text,
    double speed,
  ) async {
    final base = _base(config.baseUrl ?? provider.baseUrl ?? 'https://southeastasia.tts.speech.microsoft.com');
    final rate = ((speed - 1) * 100).round();
    final ssml =
        "<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' xml:lang='${voice.locale}'>"
        "<voice name='${voice.id}'><prosody rate='${rate >= 0 ? '+' : ''}$rate%'>"
        '${_escapeXml(text)}</prosody></voice></speak>';
    final resp = await _client
        .post(
          Uri.parse('$base/cognitiveservices/v1'),
          headers: {
            'Ocp-Apim-Subscription-Key': apiKey,
            'content-type': 'application/ssml+xml',
            'x-microsoft-outputformat': 'audio-24khz-48kbitrate-mono-mp3',
          },
          body: utf8.encode(ssml),
        )
        .timeout(_timeout);
    if (resp.statusCode != 200) throw _error(resp);
    return TtsResult(
      bytes: resp.bodyBytes,
      format: AudioFormat.mp3,
      providerId: provider.id,
      voiceId: voice.id,
      text: text,
      nativeSpeed: true,
    );
  }

  static bool _supportsLanguageCode(String model) =>
      model.startsWith('eleven_v3') ||
      model.startsWith('eleven_turbo') ||
      model.startsWith('eleven_flash');

  /// Gemini auto-detects the language; a short instruction keeps Burmese text
  /// from drifting into a neighbouring language.
  static String _burmesePrompt(String text) =>
      'Read the following Burmese text aloud in Burmese, exactly as written:\n$text';

  static String _escapeXml(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  static String _base(String value) {
    var v = value.trim();
    while (v.endsWith('/')) {
      v = v.substring(0, v.length - 1);
    }
    return v;
  }

  TtsException _error(http.Response resp) {
    String? detail;
    try {
      final decoded = jsonDecode(resp.body);
      if (decoded is Map) {
        final err = decoded['error'];
        if (err is Map) {
          detail = err['message'] as String?;
        } else {
          detail = (decoded['detail'] ?? decoded['message'])?.toString();
        }
      }
    } catch (_) {
      detail = resp.body.isEmpty ? null : resp.body.substring(0, resp.body.length.clamp(0, 240));
    }
    final message = switch (resp.statusCode) {
      400 => 'The provider rejected the request.',
      401 || 403 => 'Invalid or missing API key.',
      404 => 'Model or voice not found.',
      429 => 'Rate limit or quota reached.',
      >= 500 => 'The provider is unavailable right now.',
      _ => 'Request failed (${resp.statusCode}).',
    };
    return TtsException(message, statusCode: resp.statusCode, detail: detail);
  }
}
