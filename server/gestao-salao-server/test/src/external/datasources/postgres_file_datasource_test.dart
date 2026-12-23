@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/file_owner_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/catalog_item_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/client_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/file_attachment_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/file_upload_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_catalog_item_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_client_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_file_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../../../postgres_test_database.dart';

void main() {
  final testDatabase = PostgresTestDatabase(schemaName: 'test_files');
  const changes = PostgresChangeDatasource();
  late Pool<void> database;
  late PostgresFileDatasource datasource;
  late String userId;
  late String workspaceId;
  late String clientId;
  late String itemId;

  Future<FileAttachmentParams> photoFor(
    FileOwnerEnum owner,
    String ownerId,
    String name,
  ) async {
    return FileAttachmentParams(
      fileId: await datasource.newFileId(),
      file: FileUploadParams(
        name: name,
        contentType: 'image/jpeg',
        sizeBytes: 1200,
      ),
      owner: owner,
      ownerId: ownerId,
    );
  }

  Future<void> attach(FileAttachmentParams params) async {
    await datasource.attach(
      workspaceId,
      params,
      objectPath: 'workspaces/$workspaceId/files/${params.fileId}/original',
      uploadedByUserId: userId,
    );
  }

  setUp(() async {
    database = await testDatabase.open();
    datasource = PostgresFileDatasource(database);
    userId = (await PostgresUserDatasource(database).saveSignIn(
      const VerifiedTokenEntity(firebaseUid: 'owner-uid', email: 'o@x.com'),
    )).id;
    workspaceId =
        (await PostgresWorkspaceDatasource(
              database,
              PostgresMemberDatasource(database, changes),
              changes,
            ).createWithOwner(
              const CreateWorkspaceParams(name: 'Downtown', address: ''),
              ownerUserId: userId,
            ))
            .id;
    clientId = (await PostgresClientDatasource(database, changes).insert(
      workspaceId,
      const ClientParams(name: 'Ana', cpf: '', email: '', phone: ''),
      changedByUserId: userId,
    )).id;
    itemId = (await PostgresCatalogItemDatasource(database, changes).insert(
      workspaceId,
      const CatalogItemParams(
        kind: CatalogItemKindEnum.product,
        name: 'Shampoo',
        description: '',
        priceCents: 3000,
      ),
      changedByUserId: userId,
    )).id;
  });

  tearDown(() async {
    await testDatabase.close();
  });

  test('given two photos attached to a client '
      'when the client files are listed '
      'then both come in the order attached, with their uploader', () async {
    await attach(await photoFor(FileOwnerEnum.client, clientId, 'antes.jpg'));
    await attach(await photoFor(FileOwnerEnum.client, clientId, 'depois.jpg'));

    final storedFiles = await datasource.findByOwner(
      workspaceId,
      FileOwnerEnum.client,
      clientId,
    );

    expect(storedFiles?.map((file) => file.name), ['antes.jpg', 'depois.jpg']);
    expect(storedFiles?.first.sizeBytes, 1200);
    expect(storedFiles?.first.uploadedByEmail, 'o@x.com');
  });

  test('given a client photo '
      'when the item files are listed '
      'then it is not among them', () async {
    await attach(await photoFor(FileOwnerEnum.client, clientId, 'antes.jpg'));

    final storedFiles = await datasource.findByOwner(
      workspaceId,
      FileOwnerEnum.catalogItem,
      itemId,
    );

    expect(storedFiles, isEmpty);
  });

  test('given a client that is not in the workspace '
      'when a file is attached to it '
      'then nothing is saved', () async {
    final params = await photoFor(
      FileOwnerEnum.client,
      '00000000-0000-0000-0000-000000000000',
      'antes.jpg',
    );

    final storedFile = await datasource.attach(
      workspaceId,
      params,
      objectPath: 'workspaces/x/files/y/original',
      uploadedByUserId: userId,
    );

    final rows = await database.execute('select count(*) from sys_files');
    expect(storedFile, isNull);
    expect(rows.single.single, 0);
  });

  test('given an item photo '
      'when it is deleted '
      'then its bucket path comes back and its link is gone', () async {
    final params = await photoFor(FileOwnerEnum.catalogItem, itemId, 'a.jpg');
    await attach(params);

    final owner = await datasource.ownerOf(workspaceId, params.fileId);
    final objectPaths = await datasource.delete(workspaceId, params.fileId);
    final storedFiles = await datasource.findByOwner(
      workspaceId,
      FileOwnerEnum.catalogItem,
      itemId,
    );

    expect(owner, FileOwnerEnum.catalogItem);
    expect(objectPaths, [
      'workspaces/$workspaceId/files/${params.fileId}/original',
    ]);
    expect(storedFiles, isEmpty);
  });
}
