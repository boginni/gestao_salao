import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/change_record_type_enum.dart';
import '../../domain/dto/entities/change_type_enum.dart';
import '../../domain/dto/entities/location_entity.dart';
import '../../domain/dto/params/location_params.dart';
import '../dto/models/location_model.dart';
import 'postgres_change_datasource.dart';

class PostgresLocationDatasource {
  const PostgresLocationDatasource(
    this.database,
    this.changes, {
    this.columns =
        'id, name, postal_code, street, street_number, complement, '
        'district, city, state, default_legal_entity_id',
  });

  final Pool<void> database;

  final PostgresChangeDatasource changes;

  /// What every query answers with, in [LocationModel.fromColumns]'s names.
  final String columns;

  Future<List<LocationEntity>> findByWorkspace(String workspaceId) async {
    final rows = await database.execute(
      Sql.named('''
        select $columns from ws_locations
        where workspace_id = @workspaceId::uuid
        order by name
      '''),
      parameters: {'workspaceId': workspaceId},
    );

    return rows
        .map((row) => LocationModel.fromColumns(row.toColumnMap()))
        .toList();
  }

  Future<bool> exists(String workspaceId, String locationId) async {
    final rows = await database.execute(
      Sql.named('''
        select 1 from ws_locations
        where workspace_id = @workspaceId::uuid and id::text = @locationId
      '''),
      parameters: {'workspaceId': workspaceId, 'locationId': locationId},
    );

    return rows.isNotEmpty;
  }

  Future<LocationEntity> insert(
    String workspaceId,
    LocationParams params, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
        insert into ws_locations (
          workspace_id, name, postal_code, street, street_number, complement,
          district, city, state, default_legal_entity_id
        )
        values (
          @workspaceId::uuid, @name, @postalCode, @street, @streetNumber,
          @complement, @district, @city, @state, @defaultLegalEntityId::uuid
        )
        returning $columns
      '''),
        parameters: {'workspaceId': workspaceId, ...valuesOf(params)},
      );

      final location = LocationModel.fromColumns(rows.single.toColumnMap());

      await changes.append(
        transaction,
        workspaceId: workspaceId,
        recordType: ChangeRecordTypeEnum.location,
        recordId: location.id,
        changeType: ChangeTypeEnum.created,
        changedByUserId: changedByUserId,
        recordData: location.toChangeData(),
      );

      return location;
    });
  }

  Future<LocationEntity> update(
    String workspaceId,
    String locationId,
    LocationParams params, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
        update ws_locations set
          name = @name,
          postal_code = @postalCode,
          street = @street,
          street_number = @streetNumber,
          complement = @complement,
          district = @district,
          city = @city,
          state = @state,
          default_legal_entity_id = @defaultLegalEntityId::uuid,
          updated_at = now()
        where workspace_id = @workspaceId::uuid and id::text = @locationId
        returning $columns
      '''),
        parameters: {
          'workspaceId': workspaceId,
          'locationId': locationId,
          ...valuesOf(params),
        },
      );

      final location = LocationModel.fromColumns(rows.single.toColumnMap());

      await changes.append(
        transaction,
        workspaceId: workspaceId,
        recordType: ChangeRecordTypeEnum.location,
        recordId: location.id,
        changeType: ChangeTypeEnum.updated,
        changedByUserId: changedByUserId,
        recordData: location.toChangeData(),
      );

      return location;
    });
  }

  Map<String, Object?> valuesOf(LocationParams params) {
    final address = params.address;

    return {
      'name': params.name,
      'postalCode': address.postalCode,
      'street': address.street,
      'streetNumber': address.number,
      'complement': address.complement,
      'district': address.district,
      'city': address.city,
      'state': address.state,
      'defaultLegalEntityId': params.defaultLegalEntityId,
    };
  }
}
