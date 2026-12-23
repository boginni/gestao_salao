/// Exactly what went to the authority and what came back, for the invoice's
/// audit trail.
class AuthorityExchangeEntity {
  const AuthorityExchangeEntity({
    required this.request,
    required this.response,
  });

  final String request;

  final String response;
}
