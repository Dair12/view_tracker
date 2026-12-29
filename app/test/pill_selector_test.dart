import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:view_tracker/ui/theme/app_theme.dart';
import 'package:view_tracker/ui/widgets/pill_selector.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required double width,
    ValueChanged<int>? onSelected,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: SingleChildScrollView(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: PillSelector<int>(
                selected: 1,
                onSelected: onSelected,
                options: const [
                  PillOption(value: 1, label: 'One'),
                  PillOption(value: 2, label: 'Two'),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('Choices share a row, and stack when they do not fit', (
    tester,
  ) async {
    await pump(tester, width: 400);
    expect(
      tester.getCenter(find.text('One')).dy,
      tester.getCenter(find.text('Two')).dy,
    );

    await pump(tester, width: 90);
    expect(
      tester.getCenter(find.text('Two')).dy,
      greaterThan(tester.getCenter(find.text('One')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('A tap reports the value, also for the selected choice', (
    tester,
  ) async {
    final tapped = <int>[];
    await pump(tester, width: 400, onSelected: tapped.add);

    await tester.tap(find.text('Two'));
    await tester.tap(find.text('One'));

    expect(tapped, [2, 1]);
  });
}
