import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_language.dart';
import 'theme/app_colors.dart';
import 'firebase_bootstrap.dart';
import 'View/home/main_navigation_screen.dart';
import 'View/onboarding/onboarding_screen.dart';
import 'widgets/app_background.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLanguage.load();
  var isSignedIn = false;
  try {
    await initializeAppFirebase();
    isSignedIn = await FirebaseAuth.instance.authStateChanges().first != null;
  } catch (e) {
    debugPrint('Firebase init notice: $e');
    if (kIsWeb) {
      runApp(
        const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'House Rental could not connect to Firebase. Refresh the page or check the Firebase Web configuration.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      );
      return;
    }
  }
  runApp(MyApp(isSignedIn: isSignedIn));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.isSignedIn = false});

  final bool isSignedIn;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: AppLanguage.locale,
      builder: (context, locale, child) => MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('km'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        title: 'Home Rental App',
        theme: ThemeData(
          fontFamily: 'Battambang',
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            primary: AppColors.primary,
            secondary: AppColors.accent,
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: Colors.transparent,
          useMaterial3: true,
        ),
        builder: (context, child) =>
            AppBackground(child: child ?? const SizedBox.shrink()),
        home: isSignedIn
            ? const MainNavigationScreen()
            : const OnboardingScreen(),
      ),
    );
  }
}
