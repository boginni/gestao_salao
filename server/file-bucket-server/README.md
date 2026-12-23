# file_bucket_server

A self-hosted file bucket. It keeps objects on its own disk and accepts only
signed URLs: the calling server (Gestão Salão's) signs them with a key both
share, and the app uploads and downloads straight from here, so file bytes
never pass through the calling server.

It is also the local stand-in for S3 or Firebase Storage: the caller talks to
`FileBucketRepository` (`file_bucket_core`), and each provider is a package
implementing it.

Meant to be shared between projects; nothing in it knows about Gestão Salão.

## Packages

| Package | Holds | Depends on |
| --- | --- | --- |
| `file_bucket_core` | The `FileBucketRepository` contract: sign an upload, sign a download, delete. No I/O | — |
| `file_bucket_self_hosted` | Signing and checking this bucket's URLs (HMAC-SHA256), and its `FileBucketRepository` | core |
| this server | `api/` (shelf), objects on disk, settings | both |

An S3-compatible or Firebase Storage adapter is a new package implementing
`FileBucketRepository`; the caller picks one at its composition root.

## Signed URLs

`/objects/<path>?type=<content type>&size=<max bytes>&expires=<unix seconds>&signature=<hex>`

The signature is HMAC-SHA256, with `SIGNING_KEY`, over the method, path,
type, size and expiry, one per line. Changing any of them breaks it.

| Call | Answers |
| --- | --- |
| `GET /health` | `{"status":"ok"}` |
| `PUT /objects/<path>` | 204 stored; 403 when the signature, expiry, method or `content-type` doesn't match; 413 past `size` (nothing is kept) |
| `GET /objects/<path>` | 200 with the bytes and the signed `type`; 403; 404 |
| `DELETE /objects/<path>` | 204, also when nothing was there; 403 |

Paths are segments of letters, digits, `.`, `_` and `-`; `..` and empty
segments are refused, so nothing leaves `STORAGE_DIRECTORY`.

## Run

```bash
cp example.env .env      # then set SIGNING_KEY and STORAGE_DIRECTORY
dart pub get
dart run bin/server.dart
dart analyze && dart test
(cd packages/file_bucket_self_hosted && dart test)
```

## Not yet

- Image sizes (icon, small, large): only the original is kept.
- S3-compatible and Firebase Storage adapters.
- Cleanup of objects no record points to.
