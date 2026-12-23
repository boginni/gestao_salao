# file_bucket_self_hosted

The self-hosted bucket's side of `file_bucket_core`, used by both ends:

- **Callers** (Gestão Salão's server) use `SelfHostedFileBucketRepositoryImpl`
  to sign upload and download URLs locally, with no call to the bucket, and
  to delete objects with a signed `DELETE`.
- **The bucket server** uses `ObjectSignatureFormat` and `ObjectPathFormat`
  to check what it receives.

Both ends hold the same signing key. A signature is HMAC-SHA256 over the
method, path, content type, max size and expiry, one per line, in lowercase
hex; see the server's README for the URL format.
