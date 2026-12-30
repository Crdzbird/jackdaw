@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:jackdaw_web/src/chat_params.dart';
import 'package:test/test.dart';

void main() {
  test('only WebKit reads prompts in smaller steps', () {
    expect(chatParams(contextTokens: 4096, webKit: true).dartify(), {
      'n_ctx': 4096,
      'n_batch': 128,
      'n_ubatch': 128,
    });
    expect(chatParams(contextTokens: 4096, webKit: false).dartify(), {
      'n_ctx': 4096,
    });
  });

  test('Chrome is not WebKit', () => expect(inWebKit, isFalse));
}
