import 'authority_exchange_entity.dart';
import 'authority_message_entity.dart';
import 'nfse_entity.dart';

/// How the authority answered a DPS. Both answers carry the [exchange].
sealed class NfseIssueResponseEntity {
  const NfseIssueResponseEntity({required this.dpsId, required this.exchange});

  const factory NfseIssueResponseEntity.issued({
    required String dpsId,
    required AuthorityExchangeEntity exchange,
    required NfseEntity nfse,
  }) = NfseIssuedResponseEntity;

  const factory NfseIssueResponseEntity.rejected({
    required String dpsId,
    required AuthorityExchangeEntity exchange,
    required List<AuthorityMessageEntity> errors,
  }) = DpsRejectedResponseEntity;

  final String dpsId;

  final AuthorityExchangeEntity exchange;
}

class NfseIssuedResponseEntity extends NfseIssueResponseEntity {
  const NfseIssuedResponseEntity({
    required super.dpsId,
    required super.exchange,
    required this.nfse,
  });

  final NfseEntity nfse;
}

class DpsRejectedResponseEntity extends NfseIssueResponseEntity {
  const DpsRejectedResponseEntity({
    required super.dpsId,
    required super.exchange,
    required this.errors,
  });

  final List<AuthorityMessageEntity> errors;
}
