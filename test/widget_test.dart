import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/auth/screens/splash_screen.dart';

void main() {
  testWidgets('SplashScreen shows Consivo branding', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SplashScreen(autoNavigate: false)),
      ),
    );
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Consivo'), findsOneWidget);
    // Do not advance past the 2s splash timer — navigation requires Firebase.
  });
}
