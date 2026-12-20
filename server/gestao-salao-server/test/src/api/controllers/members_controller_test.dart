import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:gestao_salao_server/src/api/controllers/members_controller.dart';
import 'package:gestao_salao_server/src/api/extensions/request_extensions.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_addition_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/user_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/add_member_params.dart';
import 'package:gestao_salao_server/src/domain/failures/member_already_exists_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao_server/src/domain/repositories/member_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:test/test.dart';

class MockMemberRepository extends Mock implements MemberRepository {}

void main() {
  const member = MemberEntity(
    userId: 'user-id',
    email: 'owner@example.com',
    role: MemberRoleEnum.owner,
  );

  late MockMemberRepository repository;

  setUpAll(() {
    registerFallbackValue(const AddMemberParams(email: '', role: null));
  });

  setUp(() {
    repository = MockMemberRepository();
  });

  Handler routed(MembersController controller) {
    Handler signedIn(Handler handler) {
      return (request) => handler(
        request.change(
          context: {
            signedInUserContextKey: const UserEntity(
              id: 'user-id',
              firebaseUid: 'firebase-uid',
              email: 'owner@example.com',
            ),
          },
        ),
      );
    }

    return (Router()
          ..get(
            '/workspaces/<workspaceId>/members',
            signedIn(controller.findByWorkspace),
          )
          ..post(
            '/workspaces/<workspaceId>/members',
            signedIn(controller.add),
          ))
        .call;
  }

  Future<Response> send(String method, {String body = ''}) async {
    return routed(MembersController(repository))(
      Request(
        method,
        Uri.parse('http://localhost/workspaces/workspace-id/members'),
        body: body,
      ),
    );
  }

  test('given the user manages the workspace '
      'when GET members is answered '
      'then the body lists email and role', () async {
    when(
      () => repository.findByWorkspace(
        'workspace-id',
        requestedByUserId: 'user-id',
      ),
    ).thenAnswer((_) async => const Result.success([member]));

    final response = await send('GET');

    expect(response.statusCode, 200);
    expect(jsonDecode(await response.readAsString()), [
      {'userId': 'user-id', 'email': 'owner@example.com', 'role': 'owner'},
    ]);
  });

  test('given the user may not manage members '
      'when GET members is answered '
      'then it answers 403', () async {
    when(
      () => repository.findByWorkspace(
        'workspace-id',
        requestedByUserId: 'user-id',
      ),
    ).thenAnswer(
      (_) async => const Result.failure(WorkspaceAccessDeniedFailure()),
    );

    final response = await send('GET');

    expect(response.statusCode, 403);
  });

  test(
    'given an email and a role '
    'when POST members is answered '
    'then it answers 201 with the member and whether an account was created',
    () async {
      when(
        () => repository.add(
          'workspace-id',
          any(),
          requestedByUserId: 'user-id',
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          MemberAdditionEntity(member: member, hasCreatedAccount: true),
        ),
      );

      final response = await send(
        'POST',
        body: jsonEncode({'email': 'new@example.com', 'role': 'worker'}),
      );

      final sentParams =
          verify(
                () => repository.add(
                  'workspace-id',
                  captureAny(),
                  requestedByUserId: 'user-id',
                ),
              ).captured.single
              as AddMemberParams;

      expect(response.statusCode, 201);
      expect(jsonDecode(await response.readAsString()), {
        'member': {
          'userId': 'user-id',
          'email': 'owner@example.com',
          'role': 'owner',
        },
        'hasCreatedAccount': true,
      });
      expect(sentParams.email, 'new@example.com');
      expect(sentParams.role, MemberRoleEnum.worker);
    },
  );

  test('given the person is already a member '
      'when POST members is answered '
      'then it answers 409', () async {
    when(
      () => repository.add(
        'workspace-id',
        any(),
        requestedByUserId: 'user-id',
      ),
    ).thenAnswer(
      (_) async => const Result.failure(MemberAlreadyExistsFailure()),
    );

    final response = await send(
      'POST',
      body: jsonEncode({'email': 'new@example.com', 'role': 'worker'}),
    );

    expect(response.statusCode, 409);
  });
}
