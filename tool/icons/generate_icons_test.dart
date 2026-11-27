// Generates every app icon from the owner-supplied logo
// (tool/icons/app_icon_source.webp: a green rounded square with a white
// mosque, gold crescent and door, on a white margin).
//
//   flutter test tool/icons/generate_icons_test.dart
//
// The green rounded square is found automatically (the white margin is
// cropped) and its corner radius measured, then:
//   android/app/src/main/res/mipmap-*/ic_launcher.png   rounded, transparent corners
//   ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png full-bleed, RGB, NO alpha
//   web/icons/*.png, web/favicon.png                     rounded / full-bleed (maskable)
//   store/play_icon_512.png, store/app_store_icon_1024.png
//   assets/branding/app_logo.png                         in-app logo (rounded)
//
// No third-party image package: PNGs are encoded here with dart:io zlib.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _source = 'tool/icons/app_icon_source.webp';

class _Logo {
  _Logo(this.image, this.box, this.radius, this.green);
  final ui.Image image;
  final Rect box; // the green rounded square inside the source
  final double radius; // its corner radius, in source pixels
  final Color green;
}

Future<_Logo> _load() async {
  final codec = await ui.instantiateImageCodec(File(_source).readAsBytesSync());
  final image = (await codec.getNextFrame()).image;
  final px = (await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!;
  final w = image.width, h = image.height;
  bool isGreen(int x, int y) {
    final i = (y * w + x) * 4;
    final r = px.getUint8(i), g = px.getUint8(i + 1), b = px.getUint8(i + 2);
    return g > r + 40 && g > b + 10 && r < 80; // dark green, not white/gold
  }

  // Bounding box of the green square along the middle row / column.
  int scan(Iterable<int> range, bool Function(int) hit) => range.firstWhere(hit);
  final midY = h ~/ 2, midX = w ~/ 2;
  final left = scan(Iterable.generate(w), (x) => isGreen(x, midY));
  final right = scan(Iterable.generate(w, (i) => w - 1 - i), (x) => isGreen(x, midY));
  final top = scan(Iterable.generate(h), (y) => isGreen(midX, y));
  final bottom = scan(Iterable.generate(h, (i) => h - 1 - i), (y) => isGreen(midX, y));
  // Corner radius from the diagonal: a circle of radius r starts r(1-1/√2) in.
  final t = scan(Iterable.generate(math.min(right - left, bottom - top) ~/ 2), (d) => isGreen(left + d, top + d));
  final radius = t / (1 - 1 / math.sqrt2);
  final gi = (((top + 20) * w) + midX) * 4;
  final green = Color.fromARGB(255, px.getUint8(gi), px.getUint8(gi + 1), px.getUint8(gi + 2));
  return _Logo(image, Rect.fromLTRB(left + 2.0, top + 2.0, right - 1.0, bottom - 1.0), radius, green);
}

/// [fullBleed]: square filled edge to edge (the OS applies its own mask);
/// otherwise the rounded square with transparent corners.
Future<Uint8List> _rgba(_Logo logo, int size, {required bool fullBleed}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final dst = Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble());
  final paint = Paint()..filterQuality = FilterQuality.high;
  final scale = size / logo.box.width;
  if (fullBleed) {
    // Corners: the logo's own background (the part inside its rounded corners,
    // stretched edge to edge), so a gradient background gets no seams. The
    // logo itself is then drawn on top at its normal size.
    final inset = logo.radius * (1 - 1 / math.sqrt2) + logo.box.width * 0.01;
    canvas.drawImageRect(logo.image, logo.box.deflate(inset), dst, paint);
  }
  canvas.save();
  // Slightly inside the anti-aliased edge so no light fringe shows on the fill.
  final edge = fullBleed ? 1.5 * scale : 0.0;
  canvas.clipRRect(RRect.fromRectAndRadius(dst.deflate(edge), Radius.circular(logo.radius * scale)));
  canvas.drawImageRect(logo.image, logo.box, dst, paint);
  canvas.restore();
  final image = await recorder.endRecording().toImage(size, size);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
  return data!.buffer.asUint8List();
}

int _crc(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final b in bytes) {
    c ^= b;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1;
    }
  }
  return c ^ 0xFFFFFFFF;
}

List<int> _chunk(String type, List<int> data) {
  final t = ascii.encode(type);
  final len = ByteData(4)..setUint32(0, data.length);
  final crc = ByteData(4)..setUint32(0, _crc([...t, ...data]));
  return [...len.buffer.asUint8List(), ...t, ...data, ...crc.buffer.asUint8List()];
}

/// Encodes RGBA pixels as PNG; [alpha] false drops the alpha channel (RGB).
Uint8List _png(Uint8List rgba, int size, {required bool alpha}) {
  final channels = alpha ? 4 : 3;
  final raw = BytesBuilder();
  for (var y = 0; y < size; y++) {
    raw.addByte(0); // filter: none
    for (var x = 0; x < size; x++) {
      final i = (y * size + x) * 4;
      raw.add(rgba.sublist(i, i + channels));
    }
  }
  final ihdr = ByteData(13)
    ..setUint32(0, size)
    ..setUint32(4, size)
    ..setUint8(8, 8) // bit depth
    ..setUint8(9, alpha ? 6 : 2) // RGBA : RGB
    ..setUint8(10, 0)
    ..setUint8(11, 0)
    ..setUint8(12, 0);
  return Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
    ..._chunk('IHDR', ihdr.buffer.asUint8List()),
    ..._chunk('IDAT', ZLibCodec(level: 9).encode(raw.toBytes())),
    ..._chunk('IEND', const []),
  ]);
}

void main() {
  test('generate app icons from the supplied logo', () async {
    final logo = await TestWidgetsFlutterBinding.ensureInitialized().runAsync(_load);
    final l = logo!;
    // ignore: avoid_print
    print('logo box ${l.box}, corner radius ${l.radius.toStringAsFixed(1)}, green ${l.green}');

    Future<void> write(String path, int size, {required bool fullBleed, required bool alpha}) async {
      final rgba = await TestWidgetsFlutterBinding.instance.runAsync(() => _rgba(l, size, fullBleed: fullBleed));
      File(path)
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(_png(rgba!, size, alpha: alpha));
    }

    // Android legacy launcher icons.
    const android = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
    for (final e in android.entries) {
      await write('android/app/src/main/res/mipmap-${e.key}/ic_launcher.png', e.value, fullBleed: false, alpha: true);
    }

    // iOS: sizes from Contents.json.
    const dir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    final contents = jsonDecode(File('$dir/Contents.json').readAsStringSync()) as Map<String, dynamic>;
    final done = <String>{};
    for (final img in contents['images'] as List) {
      final m = img as Map<String, dynamic>;
      final name = m['filename'] as String?;
      if (name == null || !done.add(name)) continue;
      final pt = double.parse((m['size'] as String).split('x').first);
      final scale = int.parse((m['scale'] as String).replaceAll('x', ''));
      await write('$dir/$name', (pt * scale).round(), fullBleed: true, alpha: false);
    }

    // Web.
    await write('web/icons/Icon-192.png', 192, fullBleed: false, alpha: true);
    await write('web/icons/Icon-512.png', 512, fullBleed: false, alpha: true);
    await write('web/icons/Icon-maskable-192.png', 192, fullBleed: true, alpha: true);
    await write('web/icons/Icon-maskable-512.png', 512, fullBleed: true, alpha: true);
    await write('web/favicon.png', 32, fullBleed: false, alpha: true);

    // Stores and the in-app logo.
    await write('store/play_icon_512.png', 512, fullBleed: true, alpha: true);
    await write('store/app_store_icon_1024.png', 1024, fullBleed: true, alpha: false);
    await write('assets/branding/app_logo.png', 512, fullBleed: false, alpha: true);

    expect(File('assets/branding/app_logo.png').existsSync(), isTrue);
  });
}
