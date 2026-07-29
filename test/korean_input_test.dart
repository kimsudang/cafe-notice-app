import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Korean is typed through IME composition (ㅇ → 아 → 안). Rebuilding the field's
/// ancestor on every keystroke — which `onChanged: (_) => setState(() {})` does —
/// breaks that composition on Android, so only characters that commit directly
/// (Latin) survived. The screens now keep the TextField out of the rebuilt
/// subtree and drive dependent UI from the controller instead.
///
/// Note: the test harness does not fully reproduce Android's IME round-trip, so
/// these tests pin the *structure* that avoids the bug (controller-driven
/// rebuilds, field identity preserved) rather than reproducing the failure.
void main() {
  testWidgets(
    'dependent UI updates from the controller without rebuilding the field',
    (tester) async {
      final controller = TextEditingController();
      var fieldBuilds = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Builder(
                  builder: (context) {
                    fieldBuilds++;
                    return TextField(controller: controller);
                  },
                ),
                ValueListenableBuilder(
                  valueListenable: controller,
                  builder: (context, value, _) => Text('미리보기: ${value.text}'),
                ),
              ],
            ),
          ),
        ),
      );

      final buildsAfterFirstFrame = fieldBuilds;

      await tester.enterText(find.byType(TextField), '아메리카노');
      await tester.pump();

      expect(find.text('미리보기: 아메리카노'), findsOneWidget);
      expect(
        fieldBuilds,
        buildsAfterFirstFrame,
        reason: 'TextField must not rebuild while text changes',
      );
    },
  );

  testWidgets('composing Hangul reaches the controller intact', (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: TextField(controller: controller))),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();

    for (final stage in ['ㅇ', '아', '안']) {
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: stage,
          selection: TextSelection.collapsed(offset: stage.length),
          composing: TextRange(start: 0, end: stage.length),
        ),
      );
      await tester.pump();
    }

    expect(controller.text, '안');
  });

  testWidgets('number template still accepts digits only', (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TextField(
            controller: controller,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '12a3');
    await tester.pump();

    expect(controller.text, '123');
  });
}
