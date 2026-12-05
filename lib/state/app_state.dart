import 'package:flutter/material.dart';

import '../data/models/tts_models.dart';
import '../data/models/user_profile.dart';
import '../data/services/key_store.dart';
import '../data/services/prefs_store.dart';
import '../data/services/provider_registry.dart';
import '../l10n/strings.dart';

class AppState extends ChangeNotifier {
  AppState({required PrefsStore prefs, required KeyStore keys}) : _prefs = prefs, _keys = keys;

  final PrefsStore _prefs;
  final KeyStore _keys;

  ThemeMode _themeMode = ThemeMode.system;
  AppLang _lang = AppLang.en;
  UserProfile _profile = const UserProfile();
  List<HistoryItem> _history = const [];
  Map<String, ProviderConfig> _configs = {};
  List<TtsProviderSpec> _customProviders = const [];
  bool _autoPlay = true;
  String _proxyUrl = kDefaultProxyUrl;

  static const kDefaultProxyUrl = 'https://tts.burme.workers.dev';
  final Set<String> _keyed = {};

  ThemeMode get themeMode => _themeMode;
  AppLang get lang => _lang;
  L10n get l10n => L10n(_lang);
  UserProfile get profile => _profile;
  List<HistoryItem> get history => _history;
  List<TtsProviderSpec> get customProviders => _customProviders;
  bool get autoPlay => _autoPlay;
  String get proxyUrl => _proxyUrl;
  KeyStore get keys => _keys;

  List<TtsProviderSpec> get providers => [...ProviderRegistry.builtIn, ..._customProviders];

  Future<void> load() async {
    _themeMode = _prefs.readTheme();
    _lang = _prefs.readLang();
    _profile = _prefs.readProfile();
    _history = _prefs.readHistory();
    _configs = _prefs.readConfigs();
    _customProviders = _prefs.readCustomProviders();
    _autoPlay = _prefs.readAutoPlay();
    _proxyUrl = _prefs.readProxyUrl();
    final keys = await Future.wait([
      for (final provider in providers) _keys.read(provider.id),
    ]);
    for (var i = 0; i < providers.length; i++) {
      if (keys[i] != null) _keyed.add(providers[i].id);
    }
    notifyListeners();
  }

  bool hasKey(String providerId) => _keyed.contains(providerId);

  Future<void> saveKey(String providerId, String value) async {
    await _keys.write(providerId, value);
    if (value.trim().isEmpty) {
      _keyed.remove(providerId);
    } else {
      _keyed.add(providerId);
    }
    notifyListeners();
  }

  Future<void> removeKey(String providerId) async {
    await _keys.delete(providerId);
    _keyed.remove(providerId);
    notifyListeners();
  }

  ProviderConfig configFor(String providerId) =>
      _configs[providerId] ?? ProviderConfig(providerId: providerId);

  Future<void> updateConfig(ProviderConfig config) async {
    _configs = {..._configs, config.providerId: config};
    await _prefs.writeConfigs(_configs);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.writeTheme(mode);
    notifyListeners();
  }

  Future<void> setLang(AppLang lang) async {
    _lang = lang;
    await _prefs.writeLang(lang);
    notifyListeners();
  }

  Future<void> setProxyUrl(String value) async {
    _proxyUrl = value.trim();
    await _prefs.writeProxyUrl(_proxyUrl);
    notifyListeners();
  }

  Future<void> setAutoPlay(bool value) async {
    _autoPlay = value;
    await _prefs.writeAutoPlay(value);
    notifyListeners();
  }

  Future<void> saveProfile(UserProfile profile) async {
    _profile = profile;
    await _prefs.writeProfile(profile);
    notifyListeners();
  }

  Future<void> addHistory(HistoryItem item) async {
    _history = [item, ..._history].take(40).toList(growable: false);
    await _prefs.writeHistory(_history);
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _history = const [];
    await _prefs.writeHistory(_history);
    notifyListeners();
  }

  Future<void> addCustomProvider(TtsProviderSpec spec) async {
    _customProviders = [..._customProviders, spec];
    await _prefs.writeCustomProviders(_customProviders);
    notifyListeners();
  }

  Future<void> removeCustomProvider(String id) async {
    _customProviders = _customProviders.where((p) => p.id != id).toList(growable: false);
    await _prefs.writeCustomProviders(_customProviders);
    await _keys.delete(id);
    _keyed.remove(id);
    notifyListeners();
  }
}
