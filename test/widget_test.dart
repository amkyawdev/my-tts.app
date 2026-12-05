import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_tts_web/app.dart';
import 'package:my_tts_web/core/theme/app_theme.dart';
import 'package:my_tts_web/data/services/key_store.dart';
import 'package:my_tts_web/data/services/prefs_store.dart';
import 'package:my_tts_web/features/about/about_page.dart';
import 'package:my_tts_web/features/docs/docs_page.dart';
import 'package:my_tts_web/features/download/download_page.dart';
import 'package:my_tts_web/features/landing/get_started_page.dart';
import 'package:my_tts_web/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _state() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await PrefsStore.open();
  final app = AppState(prefs: prefs, keys: KeyStore.memory());
  await app.load();
  return app;
}

Widget _wrap(AppState app, Widget page) => AppScope(
  state: app,
  child: MaterialApp(
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    home: Scaffold(body: page),
  ),
);

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('landing page lays out at desktop width', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final app = await _state();
    await tester.pumpWidget(_wrap(app, const GetStartedPage()));
    await tester.pump(const Duration(milliseconds: 120));

    expect(tester.takeException(), isNull);
    expect(find.text('MYANMAR TTS STUDIO'), findsOneWidget);
  });

  testWidgets('landing page lays out at phone width', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final app = await _state();
    await tester.pumpWidget(_wrap(app, const GetStartedPage()));
    await tester.pump(const Duration(milliseconds: 120));

    expect(tester.takeException(), isNull);
  });

  testWidgets('docs page filters sections', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final app = await _state();
    await tester.pumpWidget(_wrap(app, const DocsPage()));
    await tester.pump();

    expect(find.text('Quick start'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'cors');
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Quick start'), findsNothing);
  });

  testWidgets('about and download pages render', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final app = await _state();
    await tester.pumpWidget(_wrap(app, const AboutPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_wrap(app, const DownloadPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
