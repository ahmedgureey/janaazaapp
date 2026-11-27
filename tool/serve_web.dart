// Local preview server for the Flutter web build.
// Usage: dart run tool/serve_web.dart build/web [port]
// The port comes from the PORT environment variable if set, else the second
// argument, else 8090.
import 'dart:io';

Future<void> main(List<String> args) async {
  final root = Directory(args.isNotEmpty ? args[0] : 'build/web');
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ??
      (args.length > 1 ? int.parse(args[1]) : 8090);
  const types = {
    'html': 'text/html', 'js': 'application/javascript', 'mjs': 'application/javascript',
    'json': 'application/json', 'wasm': 'application/wasm', 'css': 'text/css',
    'png': 'image/png', 'svg': 'image/svg+xml', 'otf': 'font/otf', 'ttf': 'font/ttf',
    'ico': 'image/x-icon',
  };
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('Serving ${root.path} on http://localhost:$port');
  await for (final req in server) {
    var path = Uri.decodeComponent(req.uri.path);
    if (path == '/' || path.isEmpty) path = '/index.html';
    final file = File('${root.path}$path');
    if (await file.exists()) {
      final ext = path.split('.').last;
      req.response.headers.contentType = ContentType.parse(types[ext] ?? 'application/octet-stream');
      await req.response.addStream(file.openRead());
    } else {
      req.response.statusCode = 404;
    }
    await req.response.close();
  }
}
