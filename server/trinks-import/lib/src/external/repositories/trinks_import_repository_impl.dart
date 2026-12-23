import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:gestao_salao_server/gestao_salao_server.dart';

import '../../domain/dto/entities/trinks_establishment_entity.dart';
import '../../domain/dto/entities/trinks_import_outcome_entity.dart';
import '../../domain/dto/entities/trinks_import_result_enum.dart';
import '../../domain/dto/entities/trinks_product_entity.dart';
import '../../domain/dto/entities/trinks_record_kind_enum.dart';
import '../../domain/failures/import_user_not_found_failure.dart';
import '../../domain/repositories/trinks_import_repository.dart';
import '../datasources/postgres_import_user_datasource.dart';
import '../datasources/trinks_datasource.dart';

class TrinksImportRepositoryImpl implements TrinksImportRepository {
  const TrinksImportRepositoryImpl(
    this.trinksDatasource,
    this.userDatasource,
    this.clientRepository,
    this.catalogItemRepository,
    this.stockMovementRepository, {
    this.cpfFormat = const CpfFormat(),
    this.stockReason = 'Importado da Trinks',
  });

  final TrinksDatasource trinksDatasource;

  final PostgresImportUserDatasource userDatasource;

  final ClientRepository clientRepository;

  final CatalogItemRepository catalogItemRepository;

  final StockMovementRepository stockMovementRepository;

  final CpfFormat cpfFormat;

  /// What the movement that brings a product's Trinks stock says.
  final String stockReason;

  @override
  Future<Result<List<TrinksEstablishmentEntity>>> findEstablishments() async {
    try {
      return Result.success(await trinksDatasource.findEstablishments());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<TrinksImportOutcomeEntity>>> importEstablishment(
    String establishmentId, {
    required String workspaceId,
    required String importedByUserEmail,
  }) async {
    try {
      final userId = await userDatasource.findIdByEmail(importedByUserEmail);

      if (userId == null) {
        return Result.failure(ImportUserNotFoundFailure(StackTrace.current));
      }

      final clientOutcomesResult = await importClients(
        establishmentId,
        workspaceId: workspaceId,
        userId: userId,
      );

      if (clientOutcomesResult.isFailure) {
        return Result.failure(clientOutcomesResult.failure);
      }

      final catalogOutcomesResult = await importCatalog(
        establishmentId,
        workspaceId: workspaceId,
        userId: userId,
      );

      if (catalogOutcomesResult.isFailure) {
        return Result.failure(catalogOutcomesResult.failure);
      }

      return Result.success([
        ...clientOutcomesResult.success,
        ...catalogOutcomesResult.success,
      ]);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  /// An invalid CPF is dropped rather than losing the client.
  Future<Result<List<TrinksImportOutcomeEntity>>> importClients(
    String establishmentId, {
    required String workspaceId,
    required String userId,
  }) async {
    final existingClientsResult = await clientRepository.findByWorkspace(
      workspaceId,
      requestedByUserId: userId,
    );

    if (existingClientsResult.isFailure) {
      return Result.failure(existingClientsResult.failure);
    }

    final knownNames = existingClientsResult.success
        .map((client) => client.name.toLowerCase())
        .toSet();
    final knownCpfs = existingClientsResult.success
        .map((client) => client.cpf)
        .where((cpf) => cpf.isNotEmpty)
        .toSet();
    final trinksClients = await trinksDatasource.findClients(establishmentId);
    final outcomes = <TrinksImportOutcomeEntity>[];

    for (final trinksClient in trinksClients) {
      final cpf = cpfFormat.isValid(trinksClient.cpf) ? trinksClient.cpf : '';
      final isKnownName = knownNames.contains(trinksClient.name.toLowerCase());
      final isKnownCpf = knownCpfs.contains(cpf);

      if (isKnownName || isKnownCpf) {
        outcomes.add(
          TrinksImportOutcomeEntity(
            kind: TrinksRecordKindEnum.client,
            name: trinksClient.name,
            result: TrinksImportResultEnum.skippedAsDuplicate,
          ),
        );
        continue;
      }

      final createdClientResult = await clientRepository.create(
        workspaceId,
        ClientParams(
          name: trinksClient.name,
          cpf: cpf,
          email: trinksClient.email,
          phone: trinksClient.phone,
        ),
        requestedByUserId: userId,
      );

      if (createdClientResult.isFailure) {
        outcomes.add(
          TrinksImportOutcomeEntity(
            kind: TrinksRecordKindEnum.client,
            name: trinksClient.name,
            result: TrinksImportResultEnum.failed,
            reason: '${createdClientResult.failure}',
          ),
        );
        continue;
      }

      knownNames.add(trinksClient.name.toLowerCase());
      knownCpfs.add(cpf);
      outcomes.add(
        TrinksImportOutcomeEntity(
          kind: TrinksRecordKindEnum.client,
          name: trinksClient.name,
          result: TrinksImportResultEnum.imported,
        ),
      );
    }

    return Result.success(outcomes);
  }

  /// Services, then products with what Trinks has in stock as one movement.
  Future<Result<List<TrinksImportOutcomeEntity>>> importCatalog(
    String establishmentId, {
    required String workspaceId,
    required String userId,
  }) async {
    final existingItemsResult = await catalogItemRepository.findByWorkspace(
      workspaceId,
      requestedByUserId: userId,
    );

    if (existingItemsResult.isFailure) {
      return Result.failure(existingItemsResult.failure);
    }

    final knownNames = existingItemsResult.success
        .map((item) => '${item.kind.name}:${item.name.toLowerCase()}')
        .toSet();
    final services = await trinksDatasource.findServices(establishmentId);
    final products = await trinksDatasource.findProducts(establishmentId);
    final outcomes = <TrinksImportOutcomeEntity>[];

    for (final service in services) {
      outcomes.add(
        await importCatalogItem(
          CatalogItemParams(
            kind: CatalogItemKindEnum.service,
            name: service.name,
            description: service.description,
            priceCents: service.priceCents,
          ),
          workspaceId: workspaceId,
          userId: userId,
          knownNames: knownNames,
        ),
      );
    }

    for (final product in products) {
      final outcome = await importCatalogItem(
        CatalogItemParams(
          kind: CatalogItemKindEnum.product,
          name: product.name,
          description: product.description,
          priceCents: product.priceCents,
        ),
        workspaceId: workspaceId,
        userId: userId,
        knownNames: knownNames,
        product: product,
      );

      outcomes.add(outcome);
    }

    return Result.success(outcomes);
  }

  /// Adds the item's name to [knownNames] once saved, so Trinks' own
  /// duplicates are skipped too.
  Future<TrinksImportOutcomeEntity> importCatalogItem(
    CatalogItemParams params, {
    required String workspaceId,
    required String userId,
    required Set<String> knownNames,
    TrinksProductEntity? product,
  }) async {
    final kind = params.kind ?? CatalogItemKindEnum.service;
    final recordKind = kind == CatalogItemKindEnum.service
        ? TrinksRecordKindEnum.service
        : TrinksRecordKindEnum.product;
    final nameKey = '${kind.name}:${params.name.toLowerCase()}';

    if (knownNames.contains(nameKey)) {
      return TrinksImportOutcomeEntity(
        kind: recordKind,
        name: params.name,
        result: TrinksImportResultEnum.skippedAsDuplicate,
      );
    }

    final createdItemResult = await catalogItemRepository.create(
      workspaceId,
      params,
      requestedByUserId: userId,
    );

    if (createdItemResult.isFailure) {
      return TrinksImportOutcomeEntity(
        kind: recordKind,
        name: params.name,
        result: TrinksImportResultEnum.failed,
        reason: '${createdItemResult.failure}',
      );
    }

    knownNames.add(nameKey);
    final quantityInStock = product?.quantityInStock ?? 0;

    if (quantityInStock == 0) {
      return TrinksImportOutcomeEntity(
        kind: recordKind,
        name: params.name,
        result: TrinksImportResultEnum.imported,
      );
    }

    final movementResult = await stockMovementRepository.record(
      workspaceId,
      createdItemResult.success.id,
      StockMovementParams(
        direction: quantityInStock > 0
            ? StockMovementDirectionEnum.incoming
            : StockMovementDirectionEnum.outgoing,
        quantity: quantityInStock.abs(),
        reason: stockReason,
      ),
      requestedByUserId: userId,
    );

    return TrinksImportOutcomeEntity(
      kind: recordKind,
      name: params.name,
      result: TrinksImportResultEnum.imported,
      reason: movementResult.isFailure
          ? 'stock not imported: ${movementResult.failure}'
          : '',
    );
  }
}
