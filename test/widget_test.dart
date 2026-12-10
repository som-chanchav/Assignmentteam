import 'package:flutter_test/flutter_test.dart';
import 'package:assignmentteam/View/onboarding/onboarding_screen.dart';
import 'package:assignmentteam/main.dart';
import 'package:assignmentteam/widgets/responsive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  testWidgets('Onboarding uses the browser width and a desktop split layout', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(320, 740);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final screen = find.byType(Scaffold).first;
    expect(tester.getSize(screen).width, 320);
    expect(find.byType(ResponsiveSplitLayout), findsNothing);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expect(tester.getSize(screen).width, 1440);
    expect(find.byType(ResponsiveSplitLayout), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Main navigation swaps the mobile bottom bar for a sidebar', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(360, 800);

    await tester.pumpWidget(const MyApp(isSignedIn: true));
    await tester.pumpAndSettle();
    final scaffold = find.byType(Scaffold).first;
    expect(tester.widget<Scaffold>(scaffold).bottomNavigationBar, isNotNull);
    expect(find.text('House Rental'), findsNothing);

    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expect(tester.widget<Scaffold>(scaffold).bottomNavigationBar, isNull);
    expect(find.text('House Rental'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Onboarding updates when the locale changes', (
    WidgetTester tester,
  ) async {
    final locale = ValueNotifier(const Locale('km'));
    addTearDown(locale.dispose);
    await tester.pumpWidget(
      ValueListenableBuilder(
        valueListenable: locale,
        builder: (context, value, child) => MaterialApp(
          locale: value,
          supportedLocales: const [Locale('km'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const OnboardingScreen(),
        ),
      ),
    );

    // Verify first screen Khmer titles
    expect(find.text('ស្វែងរក'), findsOneWidget);
    expect(find.text('ផ្ទះថ្មីរបស់អ្នក'), findsOneWidget);
    expect(find.text('បន្ទាប់'), findsOneWidget);
    expect(find.text('រំលង'), findsOneWidget);

    locale.value = const Locale('en');
    await tester.pumpAndSettle();
    expect(find.text('Your New Home'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    locale.value = const Locale('km');
    await tester.pumpAndSettle();
    expect(find.text('ផ្ទះថ្មីរបស់អ្នក'), findsOneWidget);
    expect(find.text('បន្ទាប់'), findsOneWidget);
  });
}
