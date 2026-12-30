import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Whether the page runs in WebKit: Safari, and every browser on iOS.
bool get inWebKit {
  final navigator = globalContext['navigator']! as JSObject;
  final vendor = navigator['vendor'].dartify();
  return vendor is String && vendor.startsWith('Apple');
}

/// The parameters wllama loads a chat model with.
///
/// In WebKit a prompt goes to the GPU 128 tokens at a time. A step of 512,
/// the default of wllama, does not finish there within the 30 seconds after
/// which wllama gives up on the GPU and stops working. A batch is no larger
/// than a step, since wllama only looks between batches whether to stop: a
/// request would wait until text that is read ahead is read to its end.
JSObject chatParams({required int contextTokens, required bool webKit}) =>
    {
          'n_ctx': contextTokens,
          if (webKit) ...{'n_batch': 128, 'n_ubatch': 128},
        }.jsify()!
        as JSObject;
