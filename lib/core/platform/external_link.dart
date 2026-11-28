/// Opens a link in another app (WhatsApp, the phone dialer, the browser)
/// without a third-party plugin: a small method channel on Android/iOS
/// (MainActivity.kt / AppDelegate.swift) and window.open on the web.
///
/// Returns false when nothing could open the link.
library;

export 'external_link_io.dart' if (dart.library.js_interop) 'external_link_web.dart';
