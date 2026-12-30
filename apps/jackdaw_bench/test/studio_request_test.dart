import 'package:flutter_test/flutter_test.dart';
import 'package:jackdaw_bench/src/app/studio_request.dart';

void main() {
  test('a change is asked for together with the screen it changes', () {
    expect(studioRequest(['A form.']).text, 'A form');
    expect(
      studioRequest(['A form.', 'Add a checkbox ', 'Make it blue']).text,
      'A form. Add a checkbox. Make it blue',
    );
  });
}
