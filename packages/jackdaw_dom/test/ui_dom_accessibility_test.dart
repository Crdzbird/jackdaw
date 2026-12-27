@TestOn('browser')
library;

import 'package:test/test.dart';

import 'support/show_dom.dart';

void main() {
  test('labels, live regions and hidden parts reach the page', () async {
    final shown = showDom(
      [
        c('root', 'Column', {
          'children': ['total', 'agree', 'line'],
          '@accessibility': {'label': 'Order'},
        }),
        c('total', 'Text', {
          'text': {'@path': '/total'},
          '@accessibility': {
            'label': {'@path': '/spoken'},
            'live': 'polite',
          },
        }),
        c('agree', 'CheckBox', {
          'label': 'OK',
          'value': false,
          '@accessibility': {'label': 'Accept the terms'},
        }),
        c('line', 'Divider', {
          '@accessibility': {
            'hidden': {'@path': '/quiet'},
          },
        }),
      ],
      data: {'total': '3', 'spoken': 'Three items', 'quiet': true},
    );
    final host = shown.host;
    expect(host.firstElementChild!.getAttribute('aria-label'), 'Order');
    expect(host.firstElementChild!.getAttribute('role'), 'group');
    final total = host.querySelector('p')!;
    expect(total.getAttribute('aria-label'), 'Three items');
    expect(total.getAttribute('aria-live'), 'polite');
    expect(
      host.querySelector('input')!.getAttribute('aria-label'),
      'Accept the terms',
    );
    final line = host.querySelector('hr')!;
    expect(line.getAttribute('aria-hidden'), 'true');
    shown.controller.applyAll([
      write('/spoken', 'Four items'),
      write('/quiet', false),
    ]);
    expect(total.getAttribute('aria-label'), 'Four items');
    await Future<void>.delayed(Duration.zero);
    expect(host.querySelector('hr')!.hasAttribute('aria-hidden'), isFalse);
    shown.view.dispose();
  });
}
