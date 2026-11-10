import 'package:flutter_test/flutter_test.dart';
import 'package:UmrahaGo/main.dart';

void main() {
  testWidgets('UmrahaGo app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const UmrahaGoApp());

    // Verify that UmrahaGo title and Search Package button exist
    expect(find.text('UmrahaGo'), findsWidgets);
    expect(find.text('Search Package'), findsOneWidget);
    expect(find.text('Why Choose UmrahaGo?'), findsOneWidget);
  });
}
