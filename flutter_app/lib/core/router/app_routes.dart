import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/auth_screens.dart';
import '../../features/profile/presentation/screens/complete_profile_screen.dart';
import '../../features/chat/presentation/screens/chats_screen.dart';
import '../../features/chat/presentation/screens/chat_detail_screen.dart';
import '../../features/connections/presentation/screens/connections_screen.dart';
import '../../features/connections/presentation/screens/discover_screen.dart';
import '../../shared/widgets/app_shell.dart';
import '../../features/shared_screens.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/groups/presentation/create_group_screen.dart';
import '../../features/groups/presentation/group_info_screen.dart';

part 'app_routes.g.dart';

// Splash / Initialization
@TypedGoRoute<SplashRoute>(path: '/splash')
class SplashRoute extends GoRouteData with $SplashRoute {
  const SplashRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const SplashScreen();
}

// Auth
@TypedGoRoute<LoginRoute>(path: '/login')
class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const LoginScreen();
}

@TypedGoRoute<OtpVerifyRoute>(path: '/otp-verify')
class OtpVerifyRoute extends GoRouteData with $OtpVerifyRoute {
  final String phoneNumber;
  const OtpVerifyRoute({required this.phoneNumber});
  @override
  Widget build(BuildContext context, GoRouterState state) => OtpVerifyScreen(phoneNumber: phoneNumber);
}

// Access Restrictions
@TypedGoRoute<AccountSuspendedRoute>(path: '/account-suspended')
class AccountSuspendedRoute extends GoRouteData with $AccountSuspendedRoute {
  const AccountSuspendedRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const AccountSuspendedScreen();
}

@TypedGoRoute<CompleteProfileRoute>(path: '/complete-profile')
class CompleteProfileRoute extends GoRouteData with $CompleteProfileRoute {
  const CompleteProfileRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const CompleteProfileScreen();
}

@TypedGoRoute<StartupErrorRoute>(path: '/startup-error')
class StartupErrorRoute extends GoRouteData with $StartupErrorRoute {
  final String error;
  const StartupErrorRoute({required this.error});
  @override
  Widget build(BuildContext context, GoRouterState state) => StartupErrorScreen(error: error);
}

// StatefulShellRoute
@TypedStatefulShellRoute<AppShellRoute>(
  branches: <TypedStatefulShellBranch<StatefulShellBranchData>>[
    TypedStatefulShellBranch<ChatsBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ChatsRoute>(
          path: '/chats',
          routes: [
            // Before ':chatId' so 'new-group' is not read as a chat id.
            TypedGoRoute<CreateGroupRoute>(path: 'new-group'),
            TypedGoRoute<ChatDetailRoute>(
              path: ':chatId',
              routes: [
                TypedGoRoute<GroupInfoRoute>(path: 'info'),
              ],
            ),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<StoriesBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<StoriesRoute>(path: '/stories'),
      ],
    ),
    TypedStatefulShellBranch<ConnectionsBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ConnectionsRoute>(
          path: '/connections',
          routes: [
            TypedGoRoute<DiscoverRoute>(path: 'discover'),
          ],
        ),
      ],
    ),
  ],
)
class AppShellRoute extends StatefulShellRouteData {
  const AppShellRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return AppShell(navigationShell: navigationShell);
  }
}

// Chats Branch
class ChatsBranch extends StatefulShellBranchData {
  const ChatsBranch();
}
class ChatsRoute extends GoRouteData with $ChatsRoute {
  const ChatsRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const ChatsScreen();
}
class ChatDetailRoute extends GoRouteData with $ChatDetailRoute {
  final String chatId;
  const ChatDetailRoute({required this.chatId});
  @override
  Widget build(BuildContext context, GoRouterState state) => ChatDetailScreen(chatId: chatId);
}
class CreateGroupRoute extends GoRouteData with $CreateGroupRoute {
  const CreateGroupRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const CreateGroupScreen();
}
class GroupInfoRoute extends GoRouteData with $GroupInfoRoute {
  final String chatId;
  const GroupInfoRoute({required this.chatId});
  @override
  Widget build(BuildContext context, GoRouterState state) => GroupInfoScreen(conversationId: chatId);
}

// Stories Branch
class StoriesBranch extends StatefulShellBranchData {
  const StoriesBranch();
}
class StoriesRoute extends GoRouteData with $StoriesRoute {
  const StoriesRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const StoriesScreen();
}

// Connections Branch
class ConnectionsBranch extends StatefulShellBranchData {
  const ConnectionsBranch();
}
class ConnectionsRoute extends GoRouteData with $ConnectionsRoute {
  const ConnectionsRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const ConnectionsScreen();
}
class DiscoverRoute extends GoRouteData with $DiscoverRoute {
  const DiscoverRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const DiscoverScreen();
}

// Independent authenticated routes
@TypedGoRoute<SettingsRoute>(path: '/settings')
class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const SettingsScreen();
}

@TypedGoRoute<ProfileRoute>(path: '/profile')
class ProfileRoute extends GoRouteData with $ProfileRoute {
  const ProfileRoute();
  @override
  Widget build(BuildContext context, GoRouterState state) => const ProfileScreen();
}
