/// What the fake authority has accepted, kept while the process runs.
class FakeNfseAuthorityStore {
  final Set<String> acceptedDpsIds = {};

  final Map<String, int> lastNfseNumberByCnpj = {};
}
