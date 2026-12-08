
import 'package:flutter_test/flutter_test.dart';
import 'package:aig_care/main.dart';

void main() {
  testWidgets('AIG Care splash screen test',
      (WidgetTester tester) async {

    await tester.pumpWidget(const AIGCareApp());

    expect(
      find.text('AIG CARE'),
      findsOneWidget,
    );

    expect(
      find.text('Your Care, Our Priority'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 3));

    await tester.pumpAndSettle();

    expect(
      find.text('Welcome to AIG Care'),
      findsOneWidget,
    );
  });
}
