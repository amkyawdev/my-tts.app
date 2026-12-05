import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/strings.dart';
import '../models/tts_models.dart';
import '../models/user_profile.dart';

class PrefsStore {
  PrefsStore(this._p);

  final SharedPreferences _p;

  static Future<PrefsStore> open() async => PrefsStore(await SharedPreferences.getInstance());

  static const _kTheme = 'ui.themeMode';
  static const _kLang = 'ui.lang';
  static const _kProfile = 'user.profile';
  static const _kHistory = 'tts.history';
  static const _kConfigs = 'tts.configs';
  static const _kCustom = 'tts.customProviders';
  static const _kAutoPlay = 'tts.autoPlay';
  static const _kProxy = 'tts.proxyUrl';

  ThemeMode readTheme() => ThemeMode.values.asNameMap()[_p.getString(_kTheme) ?? ''] ?? ThemeMode.system;
  Future<void> writeTheme(ThemeMode mode) => _p.setString(_kTheme, mode.name);

  AppLang readLang() => AppLang.values.asNameMap()[_p.getString(_kLang) ?? ''] ?? AppLang.en;
  Future<void> writeLang(AppLang lang) => _p.setString(_kLang, lang.name);

  bool readAutoPlay() => _p.getBool(_kAutoPlay) ?? true;

  String readProxyUrl() {
    final value = _p.getString(_kProxy);
    return (value == null || value.isEmpty) ? 'https://tts.burme.workers.dev' : value;
  }

  Future<void> writeProxyUrl(String value) => _p.setString(_kProxy, value);
  Future<void> writeAutoPlay(bool value) => _p.setBool(_kAutoPlay, value);

  UserProfile readProfile() => _decode(_p.getString(_kProfile), UserProfile.fromJson) ?? const UserProfile();
  Future<void> writeProfile(UserProfile profile) => _p.setString(_kProfile, jsonEncode(profile.toJson()));

  List<HistoryItem> readHistory() {
    final raw = _p.getString(_kHistory);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List;
      return [for (final item in list) HistoryItem.fromJson(item as Map<String, dynamic>)];
    } catch (_) {
      return const [];
    }
  }

  Future<void> writeHistory(List<HistoryItem> items) =>
      _p.setString(_kHistory, jsonEncode([for (final i in items) i.toJson()]));

  Map<String, ProviderConfig> readConfigs() {
    final raw = _p.getString(_kConfigs);
    if (raw == null) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in map.entries)
          entry.key: ProviderConfig.fromJson(entry.value as Map<String, dynamic>),
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> writeConfigs(Map<String, ProviderConfig> configs) => _p.setString(
    _kConfigs,
    jsonEncode({for (final e in configs.entries) e.key: e.value.toJson()}),
  );

  List<TtsProviderSpec> readCustomProviders() {
    final raw = _p.getString(_kCustom);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List;
      return [for (final item in list) TtsProviderSpec.fromJson(item as Map<String, dynamic>)];
    } catch (_) {
      return const [];
    }
  }

  Future<void> writeCustomProviders(List<TtsProviderSpec> providers) => _p.setString(
    _kCustom,
    jsonEncode([for (final p in providers) p.toJson()]),
  );

  static T? _decode<T>(String? raw, T Function(Map<String, dynamic>) parse) {
    if (raw == null) return null;
    try {
      return parse(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
