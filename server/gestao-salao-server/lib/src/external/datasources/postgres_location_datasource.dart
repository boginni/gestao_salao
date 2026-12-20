import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/location_entity.dart';
import '../../domain/dto/params/location_params.dart';
import '../dto/models/location_model.dart';

class PostgresLocationDatasource {
  const PostgresLocationDatasource(
    this.database, {
    this.columns =
        'id, name, postal_code, street, street_number, complement, '
        'district, city, state, default_legal_entity_id',
  });

  final Pool<void> database;

  /// What every query answers with, in [LocationModel.fromColumns]'s names.
  final String columns;

  Future<List<LocationEntity>> findByWorkspace(String workspaceId) async {
    final rows = await database.execute(
      Sql.named('''
        select $columns from locations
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
        select 1 from locations
        where workspace_id = @workspaceId::uuid and id::text = @locationId
      '''),
      parameters: {'workspaceId': workspaceId, 'locationId': locationId},
    );

    return rows.isNotEmpty;
  }

  Future<LocationEntity> insert(
    String workspaceId,
    LocationParams params,
  ) async {
    final rows = await database.execute(
      Sql.named('''
        insert into locations (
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

    return LocationModel.fromColumns(rows.single.toColumnMap());
  }

  Future<LocationEntity> update(
    String workspaceId,
    String locationId,
    LocationParams params,
  ) async {
    final rows = await database.execute(
      Sql.named('''
        update locations set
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

    return LocationModel.fromColumns(rows.single.toColumnMap());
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
