import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/legal_entity_entity.dart';
import '../../domain/dto/params/legal_entity_params.dart';
import '../dto/models/legal_entity_model.dart';

class PostgresLegalEntityDatasource {
  const PostgresLegalEntityDatasource(
    this.database, {
    this.columns =
        'id, cnpj, legal_name, trade_name, municipal_registration, '
        'tax_regime, postal_code, street, street_number, complement, '
        'district, city, state',
  });

  final Pool<void> database;

  /// What every query answers with, in [LegalEntityModel.fromColumns]'s names.
  final String columns;

  Future<List<LegalEntityEntity>> findByWorkspace(String workspaceId) async {
    final rows = await database.execute(
      Sql.named('''
        select $columns from legal_entities
        where workspace_id = @workspaceId::uuid
        order by legal_name
      '''),
      parameters: {'workspaceId': workspaceId},
    );

    return rows
        .map((row) => LegalEntityModel.fromColumns(row.toColumnMap()))
        .toList();
  }

  Future<bool> exists(String workspaceId, String legalEntityId) async {
    final rows = await database.execute(
      Sql.named('''
        select 1 from legal_entities
        where workspace_id = @workspaceId::uuid
          and id::text = @legalEntityId
      '''),
      parameters: {'workspaceId': workspaceId, 'legalEntityId': legalEntityId},
    );

    return rows.isNotEmpty;
  }

  /// Leaves [exceptLegalEntityId] out, so an edit may keep its own CNPJ.
  Future<bool> isCnpjTaken(
    String workspaceId,
    String cnpj, {
    String exceptLegalEntityId = '',
  }) async {
    final rows = await database.execute(
      Sql.named('''
        select 1 from legal_entities
        where workspace_id = @workspaceId::uuid
          and cnpj = @cnpj
          and id::text <> @exceptLegalEntityId
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'cnpj': cnpj,
        'exceptLegalEntityId': exceptLegalEntityId,
      },
    );

    return rows.isNotEmpty;
  }

  Future<LegalEntityEntity> insert(
    String workspaceId,
    LegalEntityParams params,
  ) async {
    final rows = await database.execute(
      Sql.named('''
        insert into legal_entities (
          workspace_id, cnpj, legal_name, trade_name, municipal_registration,
          tax_regime, postal_code, street, street_number, complement,
          district, city, state
        )
        values (
          @workspaceId::uuid, @cnpj, @legalName, @tradeName,
          @municipalRegistration, @taxRegime, @postalCode, @street,
          @streetNumber, @complement, @district, @city, @state
        )
        returning $columns
      '''),
      parameters: {'workspaceId': workspaceId, ...valuesOf(params)},
    );

    return LegalEntityModel.fromColumns(rows.single.toColumnMap());
  }

  Future<LegalEntityEntity> update(
    String workspaceId,
    String legalEntityId,
    LegalEntityParams params,
  ) async {
    final rows = await database.execute(
      Sql.named('''
        update legal_entities set
          cnpj = @cnpj,
          legal_name = @legalName,
          trade_name = @tradeName,
          municipal_registration = @municipalRegistration,
          tax_regime = @taxRegime,
          postal_code = @postalCode,
          street = @street,
          street_number = @streetNumber,
          complement = @complement,
          district = @district,
          city = @city,
          state = @state,
          updated_at = now()
        where workspace_id = @workspaceId::uuid
          and id::text = @legalEntityId
        returning $columns
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'legalEntityId': legalEntityId,
        ...valuesOf(params),
      },
    );

    return LegalEntityModel.fromColumns(rows.single.toColumnMap());
  }

  Map<String, Object?> valuesOf(LegalEntityParams params) {
    final address = params.address;

    return {
      'cnpj': params.cnpj,
      'legalName': params.legalName,
      'tradeName': params.tradeName,
      'municipalRegistration': params.municipalRegistration,
      'taxRegime': params.taxRegime?.name,
      'postalCode': address.postalCode,
      'street': address.street,
      'streetNumber': address.number,
      'complement': address.complement,
      'district': address.district,
      'city': address.city,
      'state': address.state,
    };
  }
}
