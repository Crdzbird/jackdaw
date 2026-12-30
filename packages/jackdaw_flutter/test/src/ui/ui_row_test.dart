import 'package:flutter_test/flutter_test.dart';
import 'package:jackdaw_flutter/src/material/material.dart';

import 'support/show_surface.dart';

Future<void> _row(
  WidgetTester tester,
  List<Map<String, Object?>> children, {
  String? justify,
}) => showSurface(tester, [
  c('root', 'Row', {
    'children': [for (final child in children) child['id']],
    'justify': ?justify,
  }),
  ...children,
]);

void main() {
  testWidgets('inputs that would get too narrow go on to the next line', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _row(tester, [
      for (final id in ['a', 'b', 'c'])
        c(id, 'CheckBox', {'label': id, 'value': false}),
      c('icon', 'Icon', {'name': 'star'}),
    ]);
    final (a, b, third) = (
      tester.getTopLeft(find.text('a')),
      tester.getTopLeft(find.text('b')),
      tester.getTopLeft(find.text('c')),
    );
    expect(b.dy, a.dy);
    expect(third.dx, a.dx);
    expect(third.dy, greaterThan(a.dy));
  });

  testWidgets('wide enough rows and weighted ones stay on one line', (
    tester,
  ) async {
    await _row(tester, [
      for (final id in ['a', 'b', 'c'])
        c(id, 'CheckBox', {'label': id, 'value': false}),
    ]);
    expect(find.byType(Wrap), findsNothing);
    await _row(tester, [
      for (var i = 0; i < 9; i++)
        c('$i', 'Card', {'child': 'text', 'weight': 1}),
      c('text', 'Text', {'text': 'x'}),
    ]);
    expect(find.byType(Wrap), findsNothing);
  });

  testWidgets('buttons keep their size and follow justify', (tester) async {
    for (final (justify, expected) in [
      (null, WrapAlignment.start),
      ('center', WrapAlignment.center),
      ('end', WrapAlignment.end),
      ('spaceBetween', WrapAlignment.spaceBetween),
      ('spaceAround', WrapAlignment.spaceAround),
      ('spaceEvenly', WrapAlignment.spaceEvenly),
    ]) {
      await showSurface(tester, [
        c('root', 'Row', {
          'children': ['a', 'b'],
          'justify': ?justify,
        }),
        for (final id in ['a', 'b'])
          c(id, 'Button', {
            'child': 't$id',
            'action': {
              'event': {'name': 'press'},
            },
          }),
        c('ta', 'Text', {'text': 'Save'}),
        c('tb', 'Text', {'text': 'Log out'}),
      ]);
      expect(tester.widget<Wrap>(find.byType(Wrap)).alignment, expected);
      expect(find.text('Log out'), findsOneWidget);
    }
  });
}
