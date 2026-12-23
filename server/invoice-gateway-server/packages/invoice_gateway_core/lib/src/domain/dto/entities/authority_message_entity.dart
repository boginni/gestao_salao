/// One of the erros the authority answers with.
class AuthorityMessageEntity {
  const AuthorityMessageEntity({
    required this.code,
    required this.description,
    required this.complement,
  });

  final String code;

  final String description;

  /// May be empty.
  final String complement;
}
