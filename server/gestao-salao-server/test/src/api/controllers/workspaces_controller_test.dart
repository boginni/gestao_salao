import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:gestao_salao_server/src/api/controllers/workspaces_controller.dart';
import 'package:gestao_salao_server/src/api/extensions/request_extensions.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/user_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/workspace_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_name_is_empty_failure.dart';
import 'package:gestao_salao_server/src/domain/repositories/workspace_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

class MockWorkspaceRepository extends Mock implements WorkspaceRepository {}

void main() {
  const signedInUser = UserEntity(
    id: 'user-id',
    firebaseUid: 'firebase-uid',
    email: 'owner@example.com',
  );

  const workspace = WorkspaceEntity(
    id: 'workspace-id',
    name: 'Downtown',
    address: '100 Main Street',
  );

  const workspaceJson = {
    'id': 'workspace-id',
    'name': 'Downtown',
    'address': '100 Main Street',
  };

  late MockWorkspaceRepository repository;

  setUpAll(() {
    registerFallbackValue(const CreateWorkspaceParams(name: '', address: ''));
  });

  setUp(() {
    repository = MockWorkspaceRepository();
  });

  Request signedInRequest(String method, {String body = ''}) {
    return Request(
      method,
      Uri.parse('http://localhost/workspaces'),
      body: body,
      context: {signedInUserContextKey: signedInUser},
    );
  }

  test('given the user is a member of a workspace '
      'when GET /workspaces is answered '
      'then the body has the fields the app reads', () async {
    when(
      () => repository.findByMember('user-id'),
    ).thenAnswer((_) async => const Result.success([workspace]));

    final response = await WorkspacesController(
      repository,
    ).findMine(signedInRequest('GET'));

    expect(response.statusCode, 200);
    expect(jsonDecode(await response.readAsString()), [workspaceJson]);
  });

  test(
    'given a name and an address '
    'when POST /workspaces is answered '
    'then the signed-in user is the owner and the body is the workspace',
    () async {
      when(
        () => repository.create(any(), ownerUserId: any(named: 'ownerUserId')),
      ).thenAnswer((_) async => const Result.success(workspace));

      final response = await WorkspacesController(repository).create(
        signedInRequest(
          'POST',
          body: jsonEncode({'name': 'Downtown', 'address': '100 Main Street'}),
        ),
      );

      final sentParams =
          verify(
                () => repository.create(
                  captureAny(),
                  ownerUserId: 'user-id',
                ),
              ).captured.single
              as CreateWorkspaceParams;

      expect(response.statusCode, 201);
      expect(jsonDecode(await response.readAsString()), workspaceJson);
      expect(sentParams.name, 'Downtown');
      expect(sentParams.address, '100 Main Street');
    },
  );

  test('given the repository rejects the name '
      'when POST /workspaces is answered '
      'then it answers 400', () async {
    when(
      () => repository.create(any(), ownerUserId: any(named: 'ownerUserId')),
    ).thenAnswer(
      (_) async => const Result.failure(WorkspaceNameIsEmptyFailure()),
    );

    final response = await WorkspacesController(repository).create(
      signedInRequest('POST', body: jsonEncode({'name': ' '})),
    );

    expect(response.statusCode, 400);
  });

  test('given a body that is not a JSON object '
      'when POST /workspaces is answered '
      'then it answers 400 without creating anything', () async {
    final controller = WorkspacesController(repository);

    final notJson = await controller.create(
      signedInRequest('POST', body: 'not json'),
    );
    final notAnObject = await controller.create(
      signedInRequest('POST', body: '[]'),
    );

    expect(notJson.statusCode, 400);
    expect(notAnObject.statusCode, 400);
    verifyNever(
      () => repository.create(any(), ownerUserId: any(named: 'ownerUserId')),
    );
  });
}
