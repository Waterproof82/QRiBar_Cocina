import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qribar_cocina/app/const/globals.dart';

void main() {
  test('Globals.navigatorKey should not be null', () {
    expect(Globals.navigatorKey, isNotNull);
  });

  test('Globals.navigatorKey should be a GlobalKey of NavigatorState', () {
    expect(Globals.navigatorKey, isA<GlobalKey<NavigatorState>>());
  });

  testWidgets('Navigation works using Globals.navigatorKey', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: Globals.navigatorKey,
        home: Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const Scaffold(body: Text('Second Page')),
                    ),
                  );
                },
                child: const Text('Navigate'),
              ),
            ),
          ),
        ),
      ),
    );

    // Tap to trigger navigation
    await tester.tap(find.text('Navigate'));
    await tester.pumpAndSettle();

    expect(find.text('Second Page'), findsOneWidget);
  });
}
