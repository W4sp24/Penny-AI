import 'package:app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app builds and shows the dashboard', (tester) async {
    await tester.pumpWidget(const PennyApp());
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsWidgets);
  });
}
