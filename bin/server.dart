import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_virtual_directory/shelf_virtual_directory.dart';

Future<void> main() async {
  final root = p.join(Directory.current.path, 'build', 'web');
  if (!Directory(root).existsSync()) {
    stderr.writeln('build/web not found. Run "flutter build web --release" first.');
    exit(1);
  }

  final files = ShelfVirtualDirectory(
    root,
    defaultFile: 'index.html',
    default404File: '404.html',
  ).handler;

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(_spaFallback(files, p.join(root, 'index.html')));

  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final server = await io.serve(handler, InternetAddress.anyIPv4, port);
  print('Serving $root at http://${server.address.host}:${server.port}');
}

Handler _spaFallback(Handler inner, String indexPath) {
  return (Request request) async {
    final response = await inner(request);
    final last = request.url.pathSegments.isEmpty ? '' : request.url.pathSegments.last;
    if (response.statusCode == 404 && !last.contains('.')) {
      final index = File(indexPath);
      if (await index.exists()) {
        return Response.ok(
          await index.readAsBytes(),
          headers: {HttpHeaders.contentTypeHeader: 'text/html; charset=utf-8'},
        );
      }
    }
    return response;
  };
}
