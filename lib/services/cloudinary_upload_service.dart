import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants/cloudinary_config.dart';
import '../model/feedback_model.dart';

/// Uploads image and video attachments using Cloudinary's unsigned Upload API.
class CloudinaryUploadService {
  CloudinaryUploadService._();

  static final CloudinaryUploadService instance = CloudinaryUploadService._();

  final http.Client _client = http.Client();

  Future<FeedbackAttachmentModel> uploadAttachment(
    FeedbackAttachmentModel attachment,
  ) async {
    final localPath = attachment.localPath;
    if (localPath == null || localPath.isEmpty) {
      throw const CloudinaryUploadException(
        'The attachment has no local file path.',
      );
    }

    final file = File(localPath);
    if (!await file.exists()) {
      throw const CloudinaryUploadException(
        'The attachment file is no longer available on this device.',
      );
    }

    final resourceType = attachment.type == AttachmentType.video
        ? 'video'
        : 'image';
    final uri = Uri.https(
      'api.cloudinary.com',
      '/v1_1/${CloudinaryConfig.cloudName}/$resourceType/upload',
    );
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
      ..files.add(
        await http.MultipartFile.fromPath(
          'file',
          localPath,
          filename: attachment.fileName,
        ),
      );

    final streamedResponse = await _client
        .send(request)
        .timeout(const Duration(seconds: 90));
    final response = await http.Response.fromStream(streamedResponse);
    final payload = _decodeResponse(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = payload['error'];
      final message = error is Map ? error['message']?.toString() : null;
      throw CloudinaryUploadException(
        message ?? 'Cloudinary upload failed (${response.statusCode}).',
      );
    }

    final secureUrl = payload['secure_url'] as String?;
    if (secureUrl == null || secureUrl.isEmpty) {
      throw const CloudinaryUploadException(
        'Cloudinary response did not include a secure URL.',
      );
    }

    return FeedbackAttachmentModel(
      fileName: attachment.fileName,
      type: attachment.type,
      downloadUrl: secureUrl,
      storagePath: payload['public_id'] as String?,
      mimeType: attachment.mimeType,
      sizeBytes: (payload['bytes'] as num?)?.toInt() ?? attachment.sizeBytes,
      localPath: localPath,
    );
  }

  Map<String, dynamic> _decodeResponse(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      // Return a generic upload error when the server response isn't JSON.
    }
    return const {};
  }
}

class CloudinaryUploadException implements Exception {
  const CloudinaryUploadException(this.message);

  final String message;

  @override
  String toString() => message;
}
