import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'app_routes.dart';
import 'router_refresh_notifier.dart';
import '../providers/app_access_provider.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerRefreshNotifierProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: notifier,
    routes: $appRoutes,
    redirect: (BuildContext context, GoRouterState state) {
      final appAccess = ref.read(appAccessProvider);
      final currentLoc = state.uri.toString();

      // Let errors through to startup error screen
      if (appAccess is AppInitializationFailed) {
        if (currentLoc != '/startup-error') {
          return StartupErrorRoute(error: appAccess.error.toString()).location;
        }
        return null;
      }

      // Initializing -> splash
      if (appAccess is AppInitializing || appAccess is AppProfileLoading) {
        if (currentLoc != '/splash') return const SplashRoute().location;
        return null;
      }

      // Unauthenticated -> login (unless they are already on login or otp-verify)
      if (appAccess is AppUnauthenticated) {
        if (currentLoc.startsWith('/login') || currentLoc.startsWith('/otp-verify')) {
          return null; // allowed to be here
        }
        return const LoginRoute().location;
      }

      // Suspended account -> account suspended
      if (appAccess is AppSuspended) {
        if (currentLoc != '/account-suspended') return const AccountSuspendedRoute().location;
        return null;
      }

      // Profile missing -> complete profile
      if (appAccess is AppProfileMissing) {
        if (currentLoc != '/complete-profile') return const CompleteProfileRoute().location;
        return null;
      }

      // App is Authenticated and Active.
      // If they are on a login/auth-only route or splash, redirect them to home (chats).
      // Otherwise, let them proceed to their intended deep link.
      // (Includes the gate screens: finishing the profile must leave
      // /complete-profile, and a lifted suspension must leave its screen.)
      if (currentLoc == '/splash' ||
          currentLoc.startsWith('/login') ||
          currentLoc.startsWith('/otp-verify') ||
          currentLoc == '/complete-profile' ||
          currentLoc == '/account-suspended' ||
          currentLoc.startsWith('/startup-error')) {
        return const ChatsRoute().location;
      }

      return null;
    },
  );
});
