import 'package:flutter/widgets.dart';

import 'strings_en.dart';
import 'strings_mm.dart';

enum AppLang { en, mm }

extension AppLangX on AppLang {
  String get label => switch (this) {
    AppLang.en => 'English',
    AppLang.mm => 'မြန်မာ',
  };

  Locale get locale => Locale(name);
}

class L10n {
  const L10n(this.lang);

  final AppLang lang;

  String t(String key) => _strings[lang]?[key] ?? _strings[AppLang.en]![key] ?? key;

  String p(String key, Map<String, Object> params) {
    var out = t(key);
    params.forEach((k, v) => out = out.replaceAll('{$k}', '$v'));
    return out;
  }
}

const Map<AppLang, Map<String, String>> _strings = {
  AppLang.en: enStrings,
  AppLang.mm: mmStrings,
};
