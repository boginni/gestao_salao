import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/client_entity.dart';
import 'package:gestao_salao/src/domain/dto/params/client_params.dart';
import 'package:gestao_salao/src/domain/failures/invalid_client_params_failure.dart';
import 'package:gestao_salao/src/external/datasources/client_datasource.dart';
import 'package:gestao_salao/src/external/repositories/client_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockClientDatasource extends Mock implements ClientDatasource {}

void main() {
  late MockClientDatasource datasource;
  late ClientRepositoryImpl repository;

  const client = ClientEntity(
    id: 'client-id',
    name: 'Ana Souza',
    cpf: '12345678909',
    email: 'ana@example.com',
    phone: '',
  );

  setUpAll(() {
    registerFallbackValue(
      const ClientParams(name: '', cpf: '', email: '', phone: ''),
    );
  });

  setUp(() {
    datasource = MockClientDatasource();
    repository = ClientRepositoryImpl(datasource);
  });

  test('given a CPF with punctuation and an email in capitals '
      'when a client is created '
      'then the datasource gets digits and a lowercase email', () async {
    when(
      () => datasource.create('workspace-id', any()),
    ).thenAnswer((_) async => client);

    await repository.create(
      'workspace-id',
      const ClientParams(
        name: ' Ana Souza ',
        cpf: '123.456.789-09',
        email: 'Ana@Example.com',
        phone: '',
      ),
    );

    final sentParams =
        verify(
              () => datasource.create('workspace-id', captureAny()),
            ).captured.single
            as ClientParams;
    expect(sentParams.name, 'Ana Souza');
    expect(sentParams.cpf, '12345678909');
    expect(sentParams.email, 'ana@example.com');
  });

  test('given a CPF with wrong check digits '
      'when a client is created '
      'then it fails before sending anything', () async {
    final result = await repository.create(
      'workspace-id',
      const ClientParams(
        name: 'Ana Souza',
        cpf: '123.456.789-00',
        email: '',
        phone: '',
      ),
    );

    expect(result.failure, isA<InvalidClientParamsFailure>());
    verifyNever(() => datasource.create(any(), any()));
  });

  test('given no CPF '
      'when a client is created '
      'then it is sent, as the CPF is optional', () async {
    when(
      () => datasource.create('workspace-id', any()),
    ).thenAnswer((_) async => client);

    final result = await repository.create(
      'workspace-id',
      const ClientParams(name: 'Ana Souza', cpf: '', email: '', phone: ''),
    );

    expect(result.isSuccess, isTrue);
  });
}
