import 'package:flutter/services.dart';

const _channel = MethodChannel('hagaha/external');

/// Asks the platform to open [url] (https:, tel:). See external_link.dart.
Future<bool> openExternal(String url) async {
  try {
    return await _channel.invokeMethod<bool>('open', url) ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false; // e.g. widget tests, desktop
  }
}
