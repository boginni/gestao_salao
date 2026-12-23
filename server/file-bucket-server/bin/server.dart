import 'dart:io';

import 'package:file_bucket_self_hosted/file_bucket_self_hosted.dart';
import 'package:file_bucket_server/file_bucket_server.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main() async {
  final settings = ServerSettingsReader(
    const EnvFileReader().readOver(Platform.environment),
  ).read();

  final routes = ServerRoutes(
    objects: ObjectsController(
      ObjectStorageRepositoryImpl(
        DiskObjectDatasource(rootDirectory: settings.storageDirectory),
      ),
      signatureFormat: ObjectSignatureFormat(signingKey: settings.signingKey),
    ),
    allowedOrigin: settings.allowedOrigin,
  );

  final server = await shelf_io.serve(
    routes.handler,
    settings.listenAddress,
    settings.port,
  );

  stdout.writeln(
    'Listening on http://${server.address.host}:${server.port}, '
    'keeping objects in ${settings.storageDirectory}',
  );
}
