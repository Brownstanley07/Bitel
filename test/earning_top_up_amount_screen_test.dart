import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ibanking/views/subscription/screen/earning_top_up_amount_screen.dart';

void main() {
  testWidgets('top-up amount is editable and enforces the bank transfer minimum',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: EarningTopUpAmountScreen(suggestedAmount: 50),
    ));
    expect(find.text('100.00'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '50');
    await tester.pump();
    await tester.tap(find.text('Continue to bank transfer'));
    await tester.pump();
    expect(find.text('Enter an amount from ₦100 to ₦150,000,000.'),
        findsOneWidget);
  });
}
