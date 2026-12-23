import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/change_record_type_enum.dart';
import '../../domain/dto/entities/change_type_enum.dart';
import '../../domain/dto/entities/legal_entity_entity.dart';
import '../../domain/dto/params/legal_entity_params.dart';
import '../dto/models/legal_entity_model.dart';
import 'postgres_change_datasource.dart';

/// A PJ is a legal person; its address is one of the person's addresses.
///
/// REFACTOR: a person may have many addresses, but a PJ still has one: saving
/// changes every address it has. Telling its registered address apart comes
/// when a second one is needed.
class PostgresLegalEntityDatasource {
  const PostgresLegalEntityDatasource(
    this.database,
    this.changes, {
    this.legalEntityColumns =
        'person_id as id, cnpj, legal_name, trade_name, '
        'municipal_registration, municipality_code, '
        '(select code from br_tax_regimes '
        'where br_tax_regimes.id = tax_regime_id) as tax_regime',
    this.addressColumns =
        'postal_code, street, street_number, complement, district, city, state',
  });

  final Pool<void> database;

  final PostgresChangeDatasource changes;

  /// The PJ's own columns, in [LegalEntityModel.fromColumns]'s names.
  final String legalEntityColumns;

  /// The address columns, in [LegalEntityModel.fromColumns]'s names.
  final String addressColumns;

  Future<List<LegalEntityEntity>> findByWorkspace(String workspaceId) async {
    final rows = await database.execute(
      Sql.named('''
        select $legalEntityColumns, $addressColumns
        from br_legal_entities
        join lateral (
          select $addressColumns from br_addresses
          where br_addresses.person_id = br_legal_entities.person_id
          order by br_addresses.created_at, br_addresses.id
          limit 1
        ) as address on true
        where br_legal_entities.workspace_id = @workspaceId::uuid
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
        select 1 from br_legal_entities
        where workspace_id = @workspaceId::uuid
          and person_id::text = @legalEntityId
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
        select 1 from br_legal_entities
        where workspace_id = @workspaceId::uuid
          and cnpj = @cnpj
          and person_id::text <> @exceptLegalEntityId
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'cnpj': cnpj,
        'exceptLegalEntityId': exceptLegalEntityId,
      },
    );

    return rows.isNotEmpty;
  }

  /// One transaction, so the person, its PJ details, its address and its
  /// change are saved together or not at all.
  Future<LegalEntityEntity> insert(
    String workspaceId,
    LegalEntityParams params, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
        with new_person as (
          insert into br_persons (workspace_id, person_type_id)
          values (
            @workspaceId::uuid,
            (select id from br_person_types where code = 'legal')
          )
          returning id, workspace_id
        ),
        new_legal_entity as (
          insert into br_legal_entities (
            person_id, workspace_id, cnpj, legal_name, trade_name,
            municipal_registration, municipality_code, tax_regime_id
          )
          select
            id, workspace_id, @cnpj, @legalName, @tradeName,
            @municipalRegistration, @municipalityCode,
            (select id from br_tax_regimes where code = @taxRegime)
          from new_person
          returning $legalEntityColumns
        ),
        new_address as (
          insert into br_addresses (
            person_id, workspace_id, postal_code, street, street_number,
            complement, district, city, state
          )
          select
            id, workspace_id, @postalCode, @street, @streetNumber,
            @complement, @district, @city, @state
          from new_person
          returning $addressColumns
        )
        select * from new_legal_entity, new_address
      '''),
        parameters: {'workspaceId': workspaceId, ...valuesOf(params)},
      );
      final legalEntity = LegalEntityModel.fromColumns(
        rows.single.toColumnMap(),
      );

      await changes.append(
        transaction,
        workspaceId: workspaceId,
        recordType: ChangeRecordTypeEnum.person,
        recordId: legalEntity.id,
        changeType: ChangeTypeEnum.created,
        changedByUserId: changedByUserId,
        recordData: legalEntity.toChangeData(),
      );

      return legalEntity;
    });
  }

  Future<LegalEntityEntity> update(
    String workspaceId,
    String legalEntityId,
    LegalEntityParams params, {
    required String changedByUserId,
  }) {
    final address = params.address;
    final ownerParameters = {
      'workspaceId': workspaceId,
      'legalEntityId': legalEntityId,
    };

    return database.runTx((transaction) async {
      final legalEntityRows = await transaction.execute(
        Sql.named('''
          update br_legal_entities set
            cnpj = @cnpj,
            legal_name = @legalName,
            trade_name = @tradeName,
            municipal_registration = @municipalRegistration,
            municipality_code = @municipalityCode,
            tax_regime_id = (
              select id from br_tax_regimes where code = @taxRegime
            ),
            updated_at = now()
          where workspace_id = @workspaceId::uuid
            and person_id::text = @legalEntityId
          returning $legalEntityColumns
        '''),
        parameters: {
          ...ownerParameters,
          'cnpj': params.cnpj,
          'legalName': params.legalName,
          'tradeName': params.tradeName,
          'municipalRegistration': params.municipalRegistration,
          'municipalityCode': params.municipalityCode,
          'taxRegime': params.taxRegime?.name,
        },
      );

      final addressRows = await transaction.execute(
        Sql.named('''
          update br_addresses set
            postal_code = @postalCode,
            street = @street,
            street_number = @streetNumber,
            complement = @complement,
            district = @district,
            city = @city,
            state = @state,
            updated_at = now()
          where workspace_id = @workspaceId::uuid
            and person_id::text = @legalEntityId
          returning $addressColumns
        '''),
        parameters: {
          ...ownerParameters,
          'postalCode': address.postalCode,
          'street': address.street,
          'streetNumber': address.number,
          'complement': address.complement,
          'district': address.district,
          'city': address.city,
          'state': address.state,
        },
      );

      final legalEntity = LegalEntityModel.fromColumns({
        ...legalEntityRows.single.toColumnMap(),
        ...addressRows.first.toColumnMap(),
      });

      await changes.append(
        transaction,
        workspaceId: workspaceId,
        recordType: ChangeRecordTypeEnum.person,
        recordId: legalEntity.id,
        changeType: ChangeTypeEnum.updated,
        changedByUserId: changedByUserId,
        recordData: legalEntity.toChangeData(),
      );

      return legalEntity;
    });
  }

  Map<String, Object?> valuesOf(LegalEntityParams params) {
    final address = params.address;

    return {
      'cnpj': params.cnpj,
      'legalName': params.legalName,
      'tradeName': params.tradeName,
      'municipalRegistration': params.municipalRegistration,
      'municipalityCode': params.municipalityCode,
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
