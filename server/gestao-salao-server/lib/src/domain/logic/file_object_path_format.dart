/// Where a file's original goes in the bucket. Each workspace has its own
/// folder, so a bucket listing never mixes them.
class FileObjectPathFormat {
  const FileObjectPathFormat();

  String originalPathOf(String workspaceId, String fileId) {
    return 'workspaces/$workspaceId/files/$fileId/original';
  }
}
