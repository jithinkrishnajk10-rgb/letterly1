
import 'package:flutter_test/flutter_test.dart';
import 'package:letterly/main.dart';

void main() {
  testWidgets('LETTRA app loads successfully', (WidgetTester tester) async {
    // Build the LETTRA application
    await tester.pumpWidget(const LetterlyaApp());

    // Verify that the app title is displayed
    expect(find.text('LETTRA'), findsWidgets);
  });
}
