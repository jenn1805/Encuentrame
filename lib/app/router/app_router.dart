import 'package:go_router/go_router.dart';

import '../../features/asteria_map/asteria_map_screen.dart';
import '../../features/code_city/code_city_screen.dart';
import '../../features/minigames/disordered_core/disordered_core_screen.dart';
import '../../features/umbral/umbral_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const UmbralScreen()),
    GoRoute(path: '/map', builder: (context, state) => const AsteriaMapScreen()),
    GoRoute(path: '/code-city', builder: (context, state) => const CodeCityScreen()),
    GoRoute(path: '/minigames/disordered-core', builder: (context, state) => const DisorderedCoreScreen()),
  ],
);
