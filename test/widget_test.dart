import 'package:flutter_test/flutter_test.dart';
import 'package:shomo/main.dart';

void main() {
  testWidgets('App starts on the login screen', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Shomo Glow'), findsOneWidget);
  });
}
