// Generates launcher / store icons from the in-app logo (AppLogoPainter).
//
//   flutter test tool/icons/generate_icons_test.dart
//
// Writes:
//   android/app/src/main/res/mipmap-*/ic_launcher.png   (rounded, with alpha)
//   ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png (full-bleed, RGB, NO alpha)
//   store/play_icon_512.png                              (full-bleed, 512x512)
//   store/app_store_icon_1024.png                        (full-bleed, RGB, no alpha)
//
// No third-party image package: PNGs are encoded here with dart:io zlib.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanazada/core/theme/app_colors.dart';
import 'package:hagahajanazada/presentation/components/app_logo.dart';

Future<Uint8List> _rgba(int size, {required bool fullBleed}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  AppLogoPainter(
    background: AppColors.green700,
    foreground: Colors.white,
    accent: AppColors.sand500,
    fullBleed: fullBleed,
  ).paint(canvas, Size(size.toDouble(), size.toDouble()));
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

Future<void> _write(String path, int size, {required bool fullBleed, required bool alpha}) async {
  final f = File(path)..parent.createSync(recursive: true);
  f.writeAsBytesSync(_png(await _rgba(size, fullBleed: fullBleed), size, alpha: alpha));
}

void main() {
  test('generate app icons', () async {
    // Android legacy launcher icons (rounded square, transparent corners).
    const android = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
    for (final e in android.entries) {
      await _write('android/app/src/main/res/mipmap-${e.key}/ic_launcher.png', e.value,
          fullBleed: false, alpha: true);
    }

    // iOS: sizes from Contents.json; full-bleed, no alpha (the OS masks corners).
    const dir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    final contents = jsonDecode(File('$dir/Contents.json').readAsStringSync()) as Map<String, dynamic>;
    final done = <String>{};
    for (final img in contents['images'] as List) {
      final m = img as Map<String, dynamic>;
      final name = m['filename'] as String?;
      if (name == null || !done.add(name)) continue;
      final pt = double.parse((m['size'] as String).split('x').first);
      final scale = int.parse((m['scale'] as String).replaceAll('x', ''));
      await _write('$dir/$name', (pt * scale).round(), fullBleed: true, alpha: false);
    }

    // Store listing icons.
    await _write('store/play_icon_512.png', 512, fullBleed: true, alpha: true);
    await _write('store/app_store_icon_1024.png', 1024, fullBleed: true, alpha: false);

    expect(File('store/play_icon_512.png').existsSync(), isTrue);
  });
}
