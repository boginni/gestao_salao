# file_bucket_core

The contract every file bucket follows for its callers: sign an upload, sign
a download, delete an object. Entities and params only; no I/O.

Implementations are packages of their own (`file_bucket_self_hosted`, later
S3-compatible and Firebase Storage). A caller depends on this package and
picks one implementation at its composition root.
