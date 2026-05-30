import 'package:go_router/go_router.dart';
import 'package:live_stream_pro/core/routes/route_paths.dart';
import '../../features/live_streaming/presentation/screens/live_home_screen.dart';
import '../../features/live_streaming/presentation/screens/host_screen.dart';
import 'route_names.dart';

final AppRouter = GoRouter(
  initialLocation: RoutePaths.home,
  routes: [
    GoRoute(
      path: RoutePaths.home,
      name: RouteNames.home,
      builder: (context, state) => const LiveHomeScreen(),
    ),
    GoRoute(
      path: RoutePaths.host,
      name: RouteNames.host,
      builder: (context, state) => const HostScreen(),
    ),
  ],
);
