import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Shows an illustration downloaded by a content update (mobile/desktop).
Widget localPicture(String path, {required bool svg, required ImageErrorWidgetBuilder onError}) {
  final file = File(path);
  return svg
      ? SvgPicture.file(file, fit: BoxFit.contain, excludeFromSemantics: true, errorBuilder: onError)
      : Image.file(file, fit: BoxFit.contain, excludeFromSemantics: true, errorBuilder: onError);
}
