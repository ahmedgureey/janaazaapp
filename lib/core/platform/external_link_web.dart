import 'dart:js_interop';

@JS('window.open')
external JSAny? _windowOpen(String url, String target);

/// Opens [url] in a new tab (tel: links are handed to the system).
Future<bool> openExternal(String url) async {
  _windowOpen(url, '_blank');
  return true;
}
