import 'package:flutter/material.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'state/app_state.dart';
import 'state/generator_controller.dart';

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

class GenScope extends InheritedNotifier<GeneratorController> {
  const GenScope({super.key, required GeneratorController controller, required super.child})
    : super(notifier: controller);

  static GeneratorController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GenScope>()!.notifier!;
}

class MyTtsApp extends StatelessWidget {
  const MyTtsApp({super.key, required this.app, required this.generator});

  final AppState app;
  final GeneratorController generator;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: app,
      child: GenScope(controller: generator, child: const _Root()),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => MaterialApp.router(
        title: 'Myanmar TTS',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: app.themeMode,
        routerConfig: appRouter,
      ),
    );
  }
}
