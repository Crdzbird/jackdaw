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
/// which wllama gives up on the GPU and stops working.
JSObject chatParams({required int contextTokens, required bool webKit}) =>
    {'n_ctx': contextTokens, if (webKit) 'n_ubatch': 128}.jsify()! as JSObject;
