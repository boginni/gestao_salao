import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:file_bucket_core/file_bucket_core.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/file_owner_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/params/file_attachment_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/file_upload_params.dart';
import 'package:gestao_salao_server/src/domain/failures/invalid_file_params_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_file_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/repositories/file_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockPostgresFileDatasource extends Mock
    implements PostgresFileDatasource {}

class MockPostgresMemberDatasource extends Mock
    implements PostgresMemberDatasource {}

class MockFileBucketRepository extends Mock implements FileBucketRepository {}

void main() {
  const workspaceId = 'workspace-id';
  const fileId = '1b4e28ba-2fa1-11d2-883f-0016d3cca427';
  const photo = FileUploadParams(
    name: ' antes.jpg ',
    contentType: 'IMAGE/JPEG',
    sizeBytes: 1200,
  );
  final signedUpload = SignedUrlEntity(
    url: Uri.parse('http://bucket/objects/x'),
    method: 'PUT',
    headers: const {'content-type': 'image/jpeg'},
    expiresAt: DateTime.utc(2026, 12, 23),
  );
  late MockPostgresFileDatasource datasource;
  late MockPostgresMemberDatasource members;
  late MockFileBucketRepository bucket;
  late FileRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const UploadUrlParams(objectPath: '', contentType: '', maxSizeBytes: 0),
    );
  });

  setUp(() {
    datasource = MockPostgresFileDatasource();
    members = MockPostgresMemberDatasource();
    bucket = MockFileBucketRepository();
    repository = FileRepositoryImpl(
      datasource,
      members,
      bucket,
      maxSizeBytes: 5000,
    );
    when(
      () => members.findRole(workspaceId, 'worker-id'),
    ).thenAnswer((_) async => MemberRoleEnum.worker);
    when(
      () => members.canManageMembers(workspaceId, userId: 'worker-id'),
    ).thenAnswer((_) async => false);
  });

  test(
    'given a photo with spaces and an upper case type '
    'when an upload is prepared '
    'then the bucket signs the cleaned type, size and workspace path',
    () async {
      when(() => datasource.newFileId()).thenAnswer((_) async => fileId);
      when(
        () => bucket.signUpload(any()),
      ).thenAnswer((_) async => Result.success(signedUpload));

      final result = await repository.prepareUpload(
        workspaceId,
        photo,
        requestedByUserId: 'worker-id',
      );

      final signedParams =
          verify(() => bucket.signUpload(captureAny())).captured.single
              as UploadUrlParams;
      expect(result.success.fileId, fileId);
      expect(
        signedParams.objectPath,
        'workspaces/$workspaceId/files/$fileId/original',
      );
      expect(signedParams.contentType, 'image/jpeg');
      expect(signedParams.maxSizeBytes, 1200);
    },
  );

  test('given a file past the size limit '
      'when an upload is prepared '
      'then it fails before signing', () async {
    final result = await repository.prepareUpload(
      workspaceId,
      const FileUploadParams(
        name: 'video.mp4',
        contentType: 'video/mp4',
        sizeBytes: 6000,
      ),
      requestedByUserId: 'worker-id',
    );

    expect(result.failure, isA<InvalidFileParamsFailure>());
    verifyNever(() => bucket.signUpload(any()));
  });

  test('given a professional '
      'when they attach a photo to a product '
      'then it is denied', () async {
    final result = await repository.attach(
      workspaceId,
      const FileAttachmentParams(
        fileId: fileId,
        file: photo,
        owner: FileOwnerEnum.catalogItem,
        ownerId: 'shampoo-id',
      ),
      requestedByUserId: 'worker-id',
    );

    expect(result.failure, isA<WorkspaceAccessDeniedFailure>());
  });

  test('given a client photo '
      'when a professional deletes it '
      'then the record and the bucket copy go', () async {
    const objectPath = 'workspaces/$workspaceId/files/$fileId/original';
    when(
      () => datasource.ownerOf(workspaceId, fileId),
    ).thenAnswer((_) async => FileOwnerEnum.client);
    when(
      () => datasource.delete(workspaceId, fileId),
    ).thenAnswer((_) async => [objectPath]);
    when(
      () => bucket.delete(objectPath),
    ).thenAnswer((_) async => const Result.success(null));

    final result = await repository.delete(
      workspaceId,
      fileId,
      requestedByUserId: 'worker-id',
    );

    expect(result.isSuccess, isTrue);
    verify(() => bucket.delete(objectPath)).called(1);
  });
}
