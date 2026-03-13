import 'package:flutter_test/flutter_test.dart';
import 'package:campus_nav_app/main.dart';

void main() {
  testWidgets('App builds without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const CampusNavApp());
  });
}
