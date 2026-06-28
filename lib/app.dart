import 'package:flutter/material.dart';
import 'package:number_detectors/core/theme/app_theme.dart';
import 'package:number_detectors/router/app_router.dart';

class NumberDetectorsApp extends StatelessWidget {
  const NumberDetectorsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Number Detectors',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
