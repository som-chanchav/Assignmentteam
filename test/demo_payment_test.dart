import 'package:assignmentteam/View/payment/demo_payment_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Demo QR finishes only after the five-second countdown', (
    tester,
  ) async {
    bool? completed;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              completed = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => const DemoQrScreen(method: 'aba'),
                ),
              );
            },
            child: const Text('Open QR'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open QR'));
    await tester.pumpAndSettle();
    expect(find.text('00:05'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('00:01'), findsOneWidget);
    expect(completed, isNull);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(completed, isTrue);
  });
}
