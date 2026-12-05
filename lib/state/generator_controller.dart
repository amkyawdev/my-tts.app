import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_selector/file_selector.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';

import '../core/utils/text.dart';
import '../data/models/tts_models.dart';
import '../data/services/provider_registry.dart';
import '../data/services/tts_service.dart';
import 'app_state.dart';

enum GenStatus { idle, connecting, generating, ready, error }

class GeneratorController extends ChangeNotifier {
  GeneratorController({required this.app, TtsService? service, AudioPlayer? player})
    : _service = service ?? TtsService(),
      _player = player ?? AudioPlayer() {
    _player.onPlayerComplete.listen((_) {
      _playing = false;
      notifyListeners();
    });
    _player.onPlayerStateChanged.listen((state) {
      final playing = state == PlayerState.playing;
      if (playing != _playing) {
        _playing = playing;
        notifyListeners();
      }
    });
  }

  final AppState app;
  final TtsService _service;
  final AudioPlayer _player;

  static const wordLimit = 5000;

  String _providerId = 'auto';
  String? _voiceId;
  String _text = '';
  double _speed = 1.0;
  GenStatus _status = GenStatus.idle;
  String? _error;
  TtsResult? _result;
  bool _playing = false;
  bool _loaded = false;
  bool _loadingVoices = false;
  String? _notice;
  Duration? _lastDuration;
  List<TtsVoice> _remoteVoices = const [];
  int _job = 0;

  String get providerId => _providerId;
  String get text => _text;
  double get speed => _speed;
  GenStatus get status => _status;
  String? get error => _error;
  TtsResult? get result => _result;
  bool get isPlaying => _playing;
  bool get isLoadingVoices => _loadingVoices;
  String? get notice => _notice;
  Duration? get lastDuration => _lastDuration;

  bool get isAuto => _providerId == 'auto';

  /// Auto mode picks the first keyed provider, then falls back to the offline
  /// engines so the app still speaks Burmese without a key.
  TtsProviderSpec get provider {
    if (isAuto) {
      for (final id in ProviderRegistry.autoOrder) {
        final spec = ProviderRegistry.byId(id, app.customProviders);
        if (spec != null && app.hasKey(spec.id)) return spec;
      }
      return ProviderRegistry.byId('edge', app.customProviders) ?? ProviderRegistry.builtIn.first;
    }
    return ProviderRegistry.byId(_providerId, app.customProviders) ?? ProviderRegistry.builtIn.first;
  }

  bool get isOfflineEngine => provider.kind.isOffline;

  ProviderConfig get config => app.configFor(provider.id);

  /// Speaker list is Myanmar-only: providers that cannot speak Burmese are
  /// hidden from the picker instead of showing English voices.
  List<TtsVoice> get voices {
    final all = _remoteVoices.isEmpty ? provider.voices : _remoteVoices;
    final burmese = all.where((v) => v.myanmar).toList(growable: false);
    return burmese.isEmpty ? all : burmese;
  }

  TtsVoice get voice {
    for (final v in voices) {
      if (v.id == _voiceId) return v;
    }
    return voices.isEmpty ? const TtsVoice(id: '', label: '—') : voices.first;
  }

  int get wordCount => countWords(_text);
  int get charCount => countRunes(_text);
  bool get isBusy => _status == GenStatus.connecting || _status == GenStatus.generating;
  bool get canGenerate => _text.trim().isNotEmpty && wordCount <= wordLimit && !isBusy;
  bool get needsKey => provider.requiresKey;
  bool get hasKey => !provider.requiresKey || app.hasKey(provider.id);

  /// The active provider cannot re-encode, so only its native format is offered.
  AudioFormat? get downloadableFormat => _result?.format;

  void setProvider(String id) {
    if (id == _providerId) return;
    _providerId = id;
    _voiceId = null;
    _remoteVoices = const [];
    _result = null;
    _loaded = false;
    _error = null;
    _status = GenStatus.idle;
    notifyListeners();
    _loadRemoteVoices();
  }

  void setVoice(String id) {
    _voiceId = id;
    notifyListeners();
  }

  void setText(String value) {
    _text = value;
    notifyListeners();
  }

  void clearText() => setText('');

  void setSpeed(double value) {
    _speed = double.parse(value.toStringAsFixed(2));
    final current = _result;
    if (current != null && !current.nativeSpeed) {
      _player.setPlaybackRate(_speed);
    }
    notifyListeners();
  }

  Future<void> _loadRemoteVoices() async {
    final spec = provider;
    if (!spec.voicesAreRemote || !app.hasKey(spec.id)) return;
    final key = await app.keys.read(spec.id);
    if (key == null) return;
    _loadingVoices = true;
    notifyListeners();
    try {
      final fetched = await _service.fetchVoices(provider: spec, config: config, apiKey: key);
      if (fetched.isNotEmpty) _remoteVoices = fetched;
    } on TtsException {
      // Fall back to the built-in voice list.
    } finally {
      _loadingVoices = false;
      notifyListeners();
    }
  }

  Future<void> generate() async {
    final spec = provider;
    final trimmed = _text.trim();
    if (trimmed.isEmpty) {
      _fail(app.l10n.t('err.emptyText'));
      return;
    }
    if (wordCount > wordLimit) {
      _fail(app.l10n.t('err.tooLong'));
      return;
    }
    final key = await app.keys.read(spec.id);
    if (key == null && spec.requiresKey) {
      _fail(app.l10n.t('err.noKey'));
      return;
    }

    final job = ++_job;
    _error = null;
    _status = GenStatus.connecting;
    notifyListeners();

    try {
      _status = GenStatus.generating;
      notifyListeners();
      final started = DateTime.now();
      final result = await _service.synthesize(
        provider: spec,
        config: config,
        apiKey: key ?? '',
        proxyUrl: app.proxyUrl,
        voice: voice,
        text: trimmed,
        speed: _speed,
      );
      if (job != _job) return;
      _lastDuration = DateTime.now().difference(started);
      _result = result;
      _loaded = false;
      _status = GenStatus.ready;
      _notice = null;
      notifyListeners();
      if (app.autoPlay) {
        // Playback must never hold the result hostage.
        unawaited(_safePlay());
      }
      await app.addHistory(
        HistoryItem(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          text: trimmed,
          providerId: spec.id,
          providerName: spec.name,
          voiceId: voice.id,
          voiceLabel: voice.label,
          speed: _speed,
          createdAt: DateTime.now(),
          format: result.format.ext,
          byteLength: result.byteLength,
        ),
      );
    } on TimeoutException {
      if (job != _job) return;
      _status = GenStatus.error;
      _error = app.l10n.t('err.timeout');
    } on TtsException catch (e) {
      if (job != _job) return;
      _status = GenStatus.error;
      _error = e.detail == null ? e.message : '${e.message} ${e.detail}';
    } catch (e) {
      if (job != _job) return;
      _status = GenStatus.error;
      _error = '${app.l10n.t('err.network')} ($e)';
    } finally {
      if (job == _job) notifyListeners();
    }
  }

  void _fail(String message) {
    _status = GenStatus.error;
    _error = message;
    notifyListeners();
  }

  Future<void> _safePlay() async {
    try {
      await _play().timeout(const Duration(seconds: 8));
    } catch (error) {
      _notice = 'Playback failed: $error';
      notifyListeners();
    }
  }

  Future<void> _play() async {
    final current = _result;
    if (current == null) return;
    if (_loaded) {
      await _player.resume();
    } else {
      await _player.play(BytesSource(current.bytes, mimeType: current.mime));
      _loaded = true;
    }
    if (!current.nativeSpeed) await _player.setPlaybackRate(_speed);
  }

  Future<void> togglePlay() async {
    try {
      if (_playing) {
        await _player.pause();
      } else {
        await _play();
      }
    } catch (error) {
      _notice = 'Playback failed: $error';
      notifyListeners();
    }
  }

  Future<void> stop() async {
    await _player.stop();
    _loaded = false;
    _playing = false;
    notifyListeners();
  }

  Future<String?> download() async {
    final current = _result;
    if (current == null) return null;
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final mp3 = current.format == AudioFormat.mp3;
    return FileSaver.instance.saveFile(
      name: 'myanmar-tts-$stamp',
      bytes: current.bytes,
      ext: current.format.ext,
      mimeType: mp3 ? MimeType.mp3 : MimeType.custom,
      customMimeType: mp3 ? null : current.format.mime,
    );
  }

  Future<void> pickFile() async {
    const group = XTypeGroup(label: 'Subtitles', extensions: ['srt', 'vtt', 'txt']);
    final file = await openFile(acceptedTypeGroups: const [group]);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    var content = utf8.decode(bytes, allowMalformed: true);
    final name = file.name.toLowerCase();
    if (name.endsWith('.srt') || name.endsWith('.vtt')) {
      content = subtitlesToPlain(content);
    }
    setText(content);
  }

  void restore(HistoryItem item) {
    setProvider(item.providerId);
    _voiceId = item.voiceId;
    _speed = item.speed;
    _text = item.text;
    _result = null;
    _loaded = false;
    _status = GenStatus.idle;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
