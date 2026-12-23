/// Where to send the bytes, as the server signed it.
class FileUploadModel {
  const FileUploadModel({
    required this.fileId,
    required this.uploadUrl,
    required this.uploadMethod,
    required this.uploadHeaders,
  });

  factory FileUploadModel.fromJson(Map<String, dynamic> json) {
    return FileUploadModel(
      fileId: json['fileId'] as String,
      uploadUrl: json['uploadUrl'] as String,
      uploadMethod: json['uploadMethod'] as String,
      uploadHeaders: (json['uploadHeaders'] as Map<String, dynamic>).map(
        (headerName, headerValue) => MapEntry(headerName, '$headerValue'),
      ),
    );
  }

  final String fileId;

  final String uploadUrl;

  final String uploadMethod;

  final Map<String, String> uploadHeaders;
}
