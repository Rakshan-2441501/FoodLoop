import 'package:flutter_test/flutter_test.dart';
import 'package:food_loop/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const FoodLoopApp());
    // Just check if it builds without crashing
    expect(find.byType(FoodLoopApp), findsOneWidget);
  });
}
