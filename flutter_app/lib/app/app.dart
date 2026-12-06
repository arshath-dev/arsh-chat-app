import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_form_field/phone_form_field.dart';
import '../core/router/app_router.dart';
import '../core/providers/theme_provider.dart';
import '../core/theme/app_theme.dart';

class ArshChatApp extends ConsumerWidget {
  const ArshChatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'Arsh',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      localizationsDelegates: PhoneFieldLocalization.delegates.toList(),
    );
  }
}
