import 'package:flutter_test/flutter_test.dart';
import 'package:rsna_research_app/main.dart';

void main() {
  testWidgets('Shows research upload screen', (tester) async {
    await tester.pumpWidget(const ResearchApp());
    expect(find.text('Opacity Research'), findsOneWidget);
    expect(find.text('Chest X-ray analysis'), findsOneWidget);
    expect(find.text('Check connection'), findsOneWidget);
  });
}
