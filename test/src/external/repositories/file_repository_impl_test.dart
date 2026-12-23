import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/file_owner_enum.dart';
import 'package:gestao_salao/src/domain/dto/entities/picked_file_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/stored_file_entity.dart';
import 'package:gestao_salao/src/external/datasources/bucket_upload_datasource.dart';
import 'package:gestao_salao/src/external/datasources/file_datasource.dart';
import 'package:gestao_salao/src/external/dto/models/file_upload_model.dart';
import 'package:gestao_salao/src/external/repositories/file_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockFileDatasource extends Mock implements FileDatasource {}

class MockBucketUploadDatasource extends Mock
    implements BucketUploadDatasource {}

void main() {
  late MockFileDatasource datasource;
  late MockBucketUploadDatasource bucketUploadDatasource;
  late FileRepositoryImpl repository;

  final pickedFile = PickedFileEntity(
    name: 'before.jpg',
    contentType: 'image/jpeg',
    bytes: Uint8List.fromList([1, 2, 3]),
  );
  const fileUpload = FileUploadModel(
    fileId: 'file-id',
    uploadUrl: 'http://bucket/objects/path',
    uploadMethod: 'PUT',
    uploadHeaders: {'content-type': 'image/jpeg'},
  );
  final storedFile = StoredFileEntity(
    id: 'file-id',
    name: 'before.jpg',
    contentType: 'image/jpeg',
    sizeBytes: 3,
    uploadedByEmail: 'owner@example.com',
    createdAt: DateTime(2026, 12, 23),
    downloadUrl: 'http://bucket/objects/path?signature=x',
  );

  setUpAll(() {
    registerFallbackValue(FileOwnerEnum.client);
  });

  setUp(() {
    datasource = MockFileDatasource();
    bucketUploadDatasource = MockBucketUploadDatasource();
    repository = FileRepositoryImpl(datasource, bucketUploadDatasource);

    when(
      () => datasource.prepareUpload('workspace-id', pickedFile),
    ).thenAnswer((_) async => fileUpload);
  });

  test(
    'given a picked file '
    'when it is uploaded '
    'then the server signs it, the bucket gets it, then it is attached',
    () async {
      when(
        () => bucketUploadDatasource.send(fileUpload, pickedFile.bytes),
      ).thenAnswer((_) async {});
      when(
        () => datasource.attach(
          'workspace-id',
          FileOwnerEnum.client,
          'client-id',
          fileId: 'file-id',
          pickedFile: pickedFile,
        ),
      ).thenAnswer((_) async => storedFile);

      final result = await repository.upload(
        'workspace-id',
        FileOwnerEnum.client,
        'client-id',
        pickedFile,
      );

      expect(result.success, storedFile);
      verifyInOrder([
        () => datasource.prepareUpload('workspace-id', pickedFile),
        () => bucketUploadDatasource.send(fileUpload, pickedFile.bytes),
        () => datasource.attach(
          'workspace-id',
          FileOwnerEnum.client,
          'client-id',
          fileId: 'file-id',
          pickedFile: pickedFile,
        ),
      ]);
    },
  );

  test('given the bucket refuses the bytes '
      'when a file is uploaded '
      'then it is not attached', () async {
    when(
      () => bucketUploadDatasource.send(fileUpload, pickedFile.bytes),
    ).thenThrow(Exception('bucket refused'));

    final result = await repository.upload(
      'workspace-id',
      FileOwnerEnum.client,
      'client-id',
      pickedFile,
    );

    expect(result.isFailure, isTrue);
    verifyNever(
      () => datasource.attach(
        any(),
        any(),
        any(),
        fileId: any(named: 'fileId'),
        pickedFile: pickedFile,
      ),
    );
  });
}
