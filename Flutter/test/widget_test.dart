import 'package:flutter_test/flutter_test.dart';
import 'package:aegis/main.dart';

void main() {
  testWidgets('Aegis home screen is displayed', (tester) async {
    await tester.pumpWidget(const AegisApp());

    expect(find.text('Aegis'), findsOneWidget);
  });
}
