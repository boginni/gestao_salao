import 'dart:io';

import 'package:invoice_gateway_core/invoice_gateway_core.dart';
import 'package:invoice_gateway_danfse/invoice_gateway_danfse.dart';
import 'package:invoice_gateway_fake/invoice_gateway_fake.dart';
import 'package:invoice_gateway_server/invoice_gateway_server.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main() async {
  final settings = ServerSettingsReader(
    const EnvFileReader().readOver(Platform.environment),
  ).read();

  final NfseRepository nfseRepository = switch (settings.nfseAuthority) {
    NfseAuthorityEnum.fake => FakeNfseRepositoryImpl(
      FakeNfseAuthorityDatasource(FakeNfseAuthorityStore()),
      const DanfsePdfFactoryImpl(),
    ),
  };

  final routes = ServerRoutes(
    apiKey: ApiKeyController(acceptedApiKey: settings.apiKey),
    nfse: NfseController(nfseRepository),
  );

  final server = await shelf_io.serve(
    routes.handler,
    settings.listenAddress,
    settings.port,
  );

  stdout.writeln(
    'Listening on http://${server.address.host}:${server.port} '
    'with the ${settings.nfseAuthority.name} NFS-e authority',
  );
}
