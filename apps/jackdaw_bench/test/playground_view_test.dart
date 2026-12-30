import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_bench/src/app/playground_view.dart';
import 'package:jackdaw_test/jackdaw_test.dart';

import 'fake_device.dart';

Future<void> _show(WidgetTester tester, FinishReason reason) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlaygroundView(
            device: FakeDevice(
              ScriptedModel([
                [const TextDelta('A small crow.'), FinishEvent(reason: reason)],
              ]),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('an answer is shown, and a cut one says so', (tester) async {
    for (final (reason, status) in [
      (FinishReason.stop, 'Done'),
      (FinishReason.length, 'Done. Cut off at the limit of 512 tokens.'),
    ]) {
      await _show(tester, reason);
      await tester.tap(find.text('Generate'));
      await tester.pumpAndSettle();
      expect(find.textContaining('A small crow.'), findsOneWidget);
      expect(find.text(status), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('an empty prompt is not sent', (tester) async {
    await _show(tester, FinishReason.stop);
    await tester.enterText(find.byType(TextField), '  ');
    await tester.tap(find.text('Generate'));
    await tester.pumpAndSettle();
    expect(find.text('Write a prompt first.'), findsOneWidget);
    expect(find.textContaining('A small crow.'), findsNothing);
  });
}
