import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:UmrahaGo/widgets/three_d_dual_color_button.dart';

void main() {
  group('ThreeDDualColorButton Tests', () {
    testWidgets('renders button text and icon correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ThreeDDualColorButton(
              onPressed: () {},
              text: 'Login to Portal',
              icon: Icons.login_rounded,
            ),
          ),
        ),
      );

      expect(find.text('Login to Portal'), findsOneWidget);
      expect(find.byIcon(Icons.login_rounded), findsOneWidget);
    });

    testWidgets('shows CircularProgressIndicator when isLoading is true', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ThreeDDualColorButton(
              onPressed: () {},
              isLoading: true,
              text: 'Login to Portal',
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Login to Portal'), findsNothing);
    });

    testWidgets('triggers onPressed callback when tapped', (WidgetTester tester) async {
      bool wasTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ThreeDDualColorButton(
              onPressed: () {
                wasTapped = true;
              },
              text: 'Create Account',
            ),
          ),
        ),
      );

      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      expect(wasTapped, isTrue);
    });
  });
}
