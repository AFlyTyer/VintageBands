import 'package:vintage_bands/screens/analyzer_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('RGB display can be hidden while classic display remains',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AnalyzerScreen()),
    );

    expect(find.text('RGB AUDIO SPECTRUM'), findsOneWidget);

    await tester.tap(find.byTooltip('Display settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(find.text('RGB AUDIO SPECTRUM'), findsNothing);
    expect(find.text('FREQUENCY RESPONSE'), findsOneWidget);
  });
}
