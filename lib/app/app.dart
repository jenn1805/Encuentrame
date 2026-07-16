import 'package:flutter/material.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';

class OrigenApp extends StatelessWidget {
  const OrigenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Origen',
      debugShowCheckedModeBanner: false,
      theme: buildOrigenTheme(),
      routerConfig: appRouter,
    );
  }
}
