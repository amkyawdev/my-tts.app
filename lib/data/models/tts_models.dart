import 'dart:typed_data';

enum AudioFormat {
  mp3('mp3', 'audio/mpeg'),
  wav('wav', 'audio/wav'),
  opus('opus', 'audio/ogg'),
  aac('aac', 'audio/aac'),
  flac('flac', 'audio/flac');

  const AudioFormat(this.ext, this.mime);
  final String ext;
  final String mime;
}

class TtsVoice {
  const TtsVoice({
    required this.id,
    required this.label,
    this.gender = 'neutral',
    this.locale = 'my-MM',
    this.tags = const [],
    this.myanmar = true,
  });

  final String id;
  final String label;
  final String gender;
  final String locale;
  final List<String> tags;

  /// Only voices that can speak Burmese are offered in the picker.
  final bool myanmar;
}

enum ProviderKind { gemini, elevenLabs, googleCloud, openAiCompatible, edge, facebook, azure }

extension ProviderKindX on ProviderKind {
  bool get isOffline => this == ProviderKind.edge || this == ProviderKind.facebook;
}

class TtsProviderSpec {
  const TtsProviderSpec({
    required this.id,
    required this.name,
    required this.kind,
    required this.voices,
    required this.models,
    required this.defaultModel,
    this.baseUrl,
    this.keyHint = '',
    this.docsUrl = '',
    this.blurb = '',
    this.supportsSpeed = false,
    this.nativeFormat = AudioFormat.mp3,
    this.builtIn = true,
    this.voicesAreRemote = false,
    this.requiresKey = true,
    this.hidden = false,
    this.burmeseNote = '',
  });

  final String id;
  final String name;
  final ProviderKind kind;
  final List<TtsVoice> voices;
  final List<String> models;
  final String defaultModel;
  final String? baseUrl;
  final String keyHint;
  final String docsUrl;
  final String blurb;
  final bool supportsSpeed;
  final AudioFormat nativeFormat;
  final bool builtIn;
  final bool voicesAreRemote;
  final bool requiresKey;

  /// Offline engines stay out of the provider picker.
  final bool hidden;

  /// Short statement about Burmese coverage, shown in the UI.
  final String burmeseNote;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'kind': kind.name,
    'voices': [
      for (final v in voices)
        {
          'id': v.id,
          'label': v.label,
          'gender': v.gender,
          'locale': v.locale,
          'tags': v.tags,
          'myanmar': v.myanmar,
        },
    ],
    'models': models,
    'defaultModel': defaultModel,
    'baseUrl': baseUrl,
    'keyHint': keyHint,
    'docsUrl': docsUrl,
    'blurb': blurb,
    'supportsSpeed': supportsSpeed,
    'nativeFormat': nativeFormat.name,
    'builtIn': builtIn,
    'voicesAreRemote': voicesAreRemote,
    'requiresKey': requiresKey,
    'hidden': hidden,
    'burmeseNote': burmeseNote,
  };

  factory TtsProviderSpec.fromJson(Map<String, dynamic> j) => TtsProviderSpec(
    id: j['id'] as String,
    name: j['name'] as String,
    kind: ProviderKind.values.byName(j['kind'] as String),
    voices: [
      for (final v in (j['voices'] as List? ?? const []))
        TtsVoice(
          id: (v as Map)['id'] as String,
          label: v['label'] as String,
          gender: v['gender'] as String? ?? 'neutral',
          locale: v['locale'] as String? ?? 'my-MM',
          tags: [for (final t in (v['tags'] as List? ?? const [])) t as String],
          myanmar: v['myanmar'] as bool? ?? true,
        ),
    ],
    models: [for (final m in (j['models'] as List? ?? const [])) m as String],
    defaultModel: j['defaultModel'] as String? ?? '',
    baseUrl: j['baseUrl'] as String?,
    keyHint: j['keyHint'] as String? ?? '',
    docsUrl: j['docsUrl'] as String? ?? '',
    blurb: j['blurb'] as String? ?? '',
    supportsSpeed: j['supportsSpeed'] as bool? ?? false,
    nativeFormat: AudioFormat.values.byName(j['nativeFormat'] as String? ?? 'mp3'),
    builtIn: j['builtIn'] as bool? ?? false,
    voicesAreRemote: j['voicesAreRemote'] as bool? ?? false,
    requiresKey: j['requiresKey'] as bool? ?? true,
    hidden: j['hidden'] as bool? ?? false,
    burmeseNote: j['burmeseNote'] as String? ?? '',
  );
}

class ProviderConfig {
  const ProviderConfig({
    required this.providerId,
    this.baseUrl,
    this.model,
    this.enabled = true,
  });

  final String providerId;
  final String? baseUrl;
  final String? model;
  final bool enabled;

  ProviderConfig copyWith({String? baseUrl, String? model, bool? enabled}) => ProviderConfig(
    providerId: providerId,
    baseUrl: baseUrl ?? this.baseUrl,
    model: model ?? this.model,
    enabled: enabled ?? this.enabled,
  );

  Map<String, dynamic> toJson() => {
    'providerId': providerId,
    'baseUrl': baseUrl,
    'model': model,
    'enabled': enabled,
  };

  factory ProviderConfig.fromJson(Map<String, dynamic> j) => ProviderConfig(
    providerId: j['providerId'] as String,
    baseUrl: j['baseUrl'] as String?,
    model: j['model'] as String?,
    enabled: j['enabled'] as bool? ?? true,
  );
}

class TtsResult {
  const TtsResult({
    required this.bytes,
    required this.format,
    required this.providerId,
    required this.voiceId,
    required this.text,
    this.nativeSpeed = false,
    this.duration,
  });

  final Uint8List bytes;
  final AudioFormat format;
  final String providerId;
  final String voiceId;
  final String text;

  /// Whether the provider applied the requested rate server side.
  final bool nativeSpeed;
  final Duration? duration;

  String get mime => format.mime;
  int get byteLength => bytes.length;
}

class HistoryItem {
  const HistoryItem({
    required this.id,
    required this.text,
    required this.providerId,
    required this.providerName,
    required this.voiceId,
    required this.voiceLabel,
    required this.speed,
    required this.createdAt,
    required this.format,
    required this.byteLength,
  });

  final String id;
  final String text;
  final String providerId;
  final String providerName;
  final String voiceId;
  final String voiceLabel;
  final double speed;
  final DateTime createdAt;
  final String format;
  final int byteLength;

  String get preview {
    final trimmed = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final runes = trimmed.runes.toList();
    if (runes.length <= 72) return trimmed;
    return '${String.fromCharCodes(runes.take(72))}…';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'providerId': providerId,
    'providerName': providerName,
    'voiceId': voiceId,
    'voiceLabel': voiceLabel,
    'speed': speed,
    'createdAt': createdAt.toIso8601String(),
    'format': format,
    'byteLength': byteLength,
  };

  factory HistoryItem.fromJson(Map<String, dynamic> j) => HistoryItem(
    id: j['id'] as String,
    text: j['text'] as String? ?? '',
    providerId: j['providerId'] as String? ?? '',
    providerName: j['providerName'] as String? ?? '',
    voiceId: j['voiceId'] as String? ?? '',
    voiceLabel: j['voiceLabel'] as String? ?? '',
    speed: (j['speed'] as num?)?.toDouble() ?? 1.0,
    createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
    format: j['format'] as String? ?? 'mp3',
    byteLength: (j['byteLength'] as num?)?.toInt() ?? 0,
  );
}
