import 'package:flutter/widgets.dart';

/// Web has no downloaded content packs; fall back to the placeholder.
Widget localPicture(String path, {required bool svg, required ImageErrorWidgetBuilder onError}) =>
    Builder(builder: (context) => onError(context, UnsupportedError('local files on web'), null));
