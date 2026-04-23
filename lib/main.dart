import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_theme.dart';
import 'features/navigation/main_navigation_scaffold.dart';
import 'features/onboarding/presentation/providers/profile_provider.dart';
import 'features/onboarding/presentation/screens/user_setup_screen.dart';
import 'features/onboarding/presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const ZervisApp(),
    ),
  );
}

class ZervisApp extends StatefulWidget {
  const ZervisApp({super.key});

  @override
  State<ZervisApp> createState() => _ZervisAppState();
}

class _ZervisAppState extends State<ZervisApp> {
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Zervis AI',
      theme: AppTheme.darkTheme,
      home: _showSplash 
          ? SplashScreen(onComplete: () => setState(() => _showSplash = false))
          : const ZervisRoot(),
    );
  }
}

class ZervisRoot extends ConsumerWidget {
  const ZervisRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileProvider);
    return profileState.isOnboarded 
        ? const MainNavigationScaffold() 
        : const UserSetupScreen();
  }
}
