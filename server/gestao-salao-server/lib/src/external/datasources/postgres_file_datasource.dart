import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/file_owner_enum.dart';
import '../../domain/dto/params/file_attachment_params.dart';
import '../dto/models/stored_file_model.dart';

class PostgresFileDatasource {
  const PostgresFileDatasource(this.database);

  final Pool<void> database;

  Future<String> newFileId() async {
    final rows = await database.execute('select gen_random_uuid()::text');

    return rows.single.single! as String;
  }

  Future<bool> ownerExists(
    Session session,
    String workspaceId,
    FileOwnerEnum owner,
    String ownerId,
  ) async {
    final query = switch (owner) {
      FileOwnerEnum.catalogItem =>
        '''
        select 1 from ctl_items
        where workspace_id = @workspaceId::uuid and id::text = @ownerId
      ''',
      FileOwnerEnum.client =>
        '''
        select 1 from br_clients
        where workspace_id = @workspaceId::uuid and person_id::text = @ownerId
      ''',
      FileOwnerEnum.session =>
        '''
        select 1 from sc_sessions
        where workspace_id = @workspaceId::uuid and id::text = @ownerId
      ''',
    };

    final rows = await session.execute(
      Sql.named(query),
      parameters: {'workspaceId': workspaceId, 'ownerId': ownerId},
    );

    return rows.isNotEmpty;
  }

  /// Null when the owner isn't in the workspace; nothing is saved then.
  Future<StoredFileModel?> attach(
    String workspaceId,
    FileAttachmentParams params, {
    required String objectPath,
    required String uploadedByUserId,
  }) {
    return database.runTx((transaction) async {
      final hasOwner = await ownerExists(
        transaction,
        workspaceId,
        params.owner,
        params.ownerId,
      );

      if (hasOwner == false) {
        return null;
      }

      final parameters = {
        'fileId': params.fileId,
        'workspaceId': workspaceId,
        'ownerId': params.ownerId,
      };

      await transaction.execute(
        Sql.named('''
          insert into sys_files (
            id, workspace_id, name, content_type, uploaded_by_user_id
          )
          values (
            @fileId::uuid, @workspaceId::uuid, @name, @contentType,
            @userId::uuid
          )
        '''),
        parameters: {
          'fileId': params.fileId,
          'workspaceId': workspaceId,
          'name': params.file.name,
          'contentType': params.file.contentType,
          'userId': uploadedByUserId,
        },
      );
      await transaction.execute(
        Sql.named('''
          insert into sys_file_variants (
            file_id, workspace_id, variant_type_id, bucket_path, size_bytes
          )
          values (
            @fileId::uuid, @workspaceId::uuid,
            (select id from sys_file_variant_types where code = 'original'),
            @objectPath, @sizeBytes
          )
        '''),
        parameters: {
          'fileId': params.fileId,
          'workspaceId': workspaceId,
          'objectPath': objectPath,
          'sizeBytes': params.file.sizeBytes,
        },
      );
      await transaction.execute(
        Sql.named(switch (params.owner) {
          FileOwnerEnum.catalogItem =>
            '''
            insert into ctl_item_n_files (
              item_id, file_id, workspace_id, position
            )
            select @ownerId::uuid, @fileId::uuid, @workspaceId::uuid,
              coalesce(max(position) + 1, 0)
            from ctl_item_n_files where item_id = @ownerId::uuid
          ''',
          FileOwnerEnum.client =>
            '''
            insert into br_client_n_files (
              client_person_id, file_id, workspace_id, position
            )
            select @ownerId::uuid, @fileId::uuid, @workspaceId::uuid,
              coalesce(max(position) + 1, 0)
            from br_client_n_files where client_person_id = @ownerId::uuid
          ''',
          FileOwnerEnum.session =>
            '''
            insert into sc_session_n_files (
              session_id, file_id, workspace_id, position
            )
            select @ownerId::uuid, @fileId::uuid, @workspaceId::uuid,
              coalesce(max(position) + 1, 0)
            from sc_session_n_files where session_id = @ownerId::uuid
          ''',
        }),
        parameters: parameters,
      );

      final rows = await transaction.execute(
        Sql.named('''
        select sys_files.id, sys_files.name, sys_files.content_type,
          sys_files.created_at, ac_users.email as uploaded_by_email,
          sys_file_variants.bucket_path, sys_file_variants.size_bytes
        from sys_files
        join sys_file_variants on sys_file_variants.file_id = sys_files.id
          and sys_file_variants.variant_type_id =
            (select id from sys_file_variant_types where code = 'original')
        left join ac_users on ac_users.id = sys_files.uploaded_by_user_id
        where sys_files.workspace_id = @workspaceId::uuid
          and sys_files.id::text = @fileId
      '''),
        parameters: {'workspaceId': workspaceId, 'fileId': params.fileId},
      );

      return StoredFileModel.fromColumns(rows.single.toColumnMap());
    });
  }

  /// Null when the owner isn't in the workspace.
  Future<List<StoredFileModel>?> findByOwner(
    String workspaceId,
    FileOwnerEnum owner,
    String ownerId,
  ) async {
    final hasOwner = await ownerExists(database, workspaceId, owner, ownerId);

    if (hasOwner == false) {
      return null;
    }

    final query = switch (owner) {
      FileOwnerEnum.catalogItem =>
        '''
        select sys_files.id, sys_files.name, sys_files.content_type,
          sys_files.created_at, ac_users.email as uploaded_by_email,
          sys_file_variants.bucket_path, sys_file_variants.size_bytes
        from sys_files
        join ctl_item_n_files as link on link.file_id = sys_files.id
          and link.item_id::text = @ownerId
        join sys_file_variants on sys_file_variants.file_id = sys_files.id
          and sys_file_variants.variant_type_id =
            (select id from sys_file_variant_types where code = 'original')
        left join ac_users on ac_users.id = sys_files.uploaded_by_user_id
        where sys_files.workspace_id = @workspaceId::uuid
        order by link.position, sys_files.created_at
      ''',
      FileOwnerEnum.client =>
        '''
        select sys_files.id, sys_files.name, sys_files.content_type,
          sys_files.created_at, ac_users.email as uploaded_by_email,
          sys_file_variants.bucket_path, sys_file_variants.size_bytes
        from sys_files
        join br_client_n_files as link on link.file_id = sys_files.id
          and link.client_person_id::text = @ownerId
        join sys_file_variants on sys_file_variants.file_id = sys_files.id
          and sys_file_variants.variant_type_id =
            (select id from sys_file_variant_types where code = 'original')
        left join ac_users on ac_users.id = sys_files.uploaded_by_user_id
        where sys_files.workspace_id = @workspaceId::uuid
        order by link.position, sys_files.created_at
      ''',
      FileOwnerEnum.session =>
        '''
        select sys_files.id, sys_files.name, sys_files.content_type,
          sys_files.created_at, ac_users.email as uploaded_by_email,
          sys_file_variants.bucket_path, sys_file_variants.size_bytes
        from sys_files
        join sc_session_n_files as link on link.file_id = sys_files.id
          and link.session_id::text = @ownerId
        join sys_file_variants on sys_file_variants.file_id = sys_files.id
          and sys_file_variants.variant_type_id =
            (select id from sys_file_variant_types where code = 'original')
        left join ac_users on ac_users.id = sys_files.uploaded_by_user_id
        where sys_files.workspace_id = @workspaceId::uuid
        order by link.position, sys_files.created_at
      ''',
    };

    final rows = await database.execute(
      Sql.named(query),
      parameters: {'workspaceId': workspaceId, 'ownerId': ownerId},
    );

    return rows
        .map((row) => StoredFileModel.fromColumns(row.toColumnMap()))
        .toList();
  }

  /// What the file is attached to; null when it isn't in the workspace. Only
  /// an item's file needs a manager, so anything else counts as the client's.
  Future<FileOwnerEnum?> ownerOf(String workspaceId, String fileId) async {
    final rows = await database.execute(
      Sql.named('''
        select exists (
          select 1 from ctl_item_n_files where file_id = sys_files.id
        ) as is_item_file
        from sys_files
        where workspace_id = @workspaceId::uuid and id::text = @fileId
      '''),
      parameters: {'workspaceId': workspaceId, 'fileId': fileId},
    );

    if (rows.isEmpty) {
      return null;
    }

    final isItemFile = rows.single.toColumnMap()['is_item_file'] as bool;

    return isItemFile ? FileOwnerEnum.catalogItem : FileOwnerEnum.client;
  }

  /// The bucket paths of what was removed: the file's variants.
  Future<List<String>> delete(String workspaceId, String fileId) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
          select bucket_path from sys_file_variants
          where workspace_id = @workspaceId::uuid and file_id::text = @fileId
        '''),
        parameters: {'workspaceId': workspaceId, 'fileId': fileId},
      );

      await transaction.execute(
        Sql.named('''
          delete from sys_files
          where workspace_id = @workspaceId::uuid and id::text = @fileId
        '''),
        parameters: {'workspaceId': workspaceId, 'fileId': fileId},
      );

      return rows.map((row) => row.single! as String).toList();
    });
  }
}
