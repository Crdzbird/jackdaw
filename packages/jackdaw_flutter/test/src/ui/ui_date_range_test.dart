import 'package:flutter_test/flutter_test.dart';

import 'support/show_surface.dart';

void main() {
  testWidgets('a day outside the allowed range opens at its edge', (
    tester,
  ) async {
    for (final (day, min, max, picked) in [
      ('2020-05-05', '2026-01-10', '2026-12-31', '2026-01-10'),
      ('2030-05-05', '2026-01-10', '2026-12-31', '2026-12-31'),
      ('2020-05-05', '2026-01-10', '2025-01-01', '2026-01-10'),
    ]) {
      final controller = await showSurface(
        tester,
        [
          c('root', 'DateTimeInput', {
            'label': 'When',
            'value': {'@path': '/when'},
            'enableDate': true,
            'min': min,
            'max': max,
          }),
        ],
        data: {'when': day},
      );
      await tester.tap(find.text('When'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(dataAt(controller, '/when'), picked);
    }
  });
}
