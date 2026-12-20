import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/workspace_entity.dart';
import 'package:gestao_salao/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao/src/domain/failures/workspace_not_found_failure.dart';
import 'package:gestao_salao/src/external/datasources/workspace_datasource.dart';
import 'package:gestao_salao/src/external/repositories/workspace_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockWorkspaceDatasource extends Mock implements WorkspaceDatasource {}

void main() {
  const downtown = WorkspaceEntity(
    id: 'downtown',
    name: 'Downtown',
    address: '100 Main Street',
  );
  const beach = WorkspaceEntity(
    id: 'beach',
    name: 'Beach',
    address: '200 Ocean Avenue',
  );

  late MockWorkspaceDatasource datasource;
  late WorkspaceRepositoryImpl repository;

  setUp(() {
    datasource = MockWorkspaceDatasource();
    repository = WorkspaceRepositoryImpl(datasource);
  });

  group('findMine', () {
    test('given the datasource returns workspaces '
        'when findMine is called '
        'then returns them', () async {
      when(datasource.findMine).thenAnswer((_) async => [downtown, beach]);

      final result = await repository.findMine();

      expect(result.success, [downtown, beach]);
    });

    test('given the datasource throws '
        'when findMine is called '
        'then returns its failure', () async {
      when(datasource.findMine).thenThrow(const TestFailure());

      final result = await repository.findMine();

      expect(result.failure, isA<TestFailure>());
    });
  });

  group('findMineById', () {
    test('given the user has the workspace '
        'when findMineById is called with its id '
        'then returns it', () async {
      when(datasource.findMine).thenAnswer((_) async => [downtown, beach]);

      final result = await repository.findMineById('beach');

      expect(result.success, beach);
    });

    test('given the user does not have the workspace '
        'when findMineById is called with its id '
        'then returns a WorkspaceNotFoundFailure', () async {
      when(datasource.findMine).thenAnswer((_) async => [downtown]);

      final result = await repository.findMineById('beach');

      expect(result.failure, isA<WorkspaceNotFoundFailure>());
    });
  });

  group('create', () {
    test('given a name and an address with spaces around them '
        'when create is called '
        'then the datasource receives them trimmed', () async {
      const trimmedParams = CreateWorkspaceParams(
        name: 'Downtown',
        address: '100 Main Street',
      );

      when(
        () => datasource.create(trimmedParams),
      ).thenAnswer((_) async => downtown);

      final result = await repository.create(
        const CreateWorkspaceParams(
          name: '  Downtown ',
          address: ' 100 Main Street  ',
        ),
      );

      expect(result.success, downtown);
      verify(() => datasource.create(trimmedParams)).called(1);
    });
  });
}
