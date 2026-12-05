import 'package:flutter/material.dart';

import 'app.dart';
import 'data/services/key_store.dart';
import 'data/services/prefs_store.dart';
import 'state/app_state.dart';
import 'state/generator_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await PrefsStore.open();
  final app = AppState(prefs: prefs, keys: KeyStore.secure());
  await app.load();
  final generator = GeneratorController(app: app);
  runApp(MyTtsApp(app: app, generator: generator));
}
