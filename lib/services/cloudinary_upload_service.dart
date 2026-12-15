import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_compress/flutter_compress.dart';
import 'package:http/http.dart' as http;

import '../constants/cloudinary_config.dart';
import '../model/feedback_model.dart';

/// Uploads image and video attachments using Cloudinary's unsigned Upload API.
class CloudinaryUploadService {
  CloudinaryUploadService();

  static const _imageTargetSizeKb = 500;
  static const _videoTargetSizeMb = 10;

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

    final uploadPath = await _compressForUpload(attachment, file);
    final compressedOutputPath = uploadPath == localPath ? null : uploadPath;

    final resourceType = attachment.type == AttachmentType.video
        ? 'video'
        : 'image';
    final uri = Uri.https(
      'api.cloudinary.com',
      '/v1_1/${CloudinaryConfig.cloudName}/$resourceType/upload',
    );
    try {
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
        ..files.add(
          await http.MultipartFile.fromPath(
            'file',
            uploadPath,
            filename: File(uploadPath).uri.pathSegments.last,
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
      final deliveryUrl = _ensureFileExtension(
        secureUrl,
        payload['format'] as String?,
      );

      return FeedbackAttachmentModel(
        fileName: attachment.fileName,
        type: attachment.type,
        downloadUrl: deliveryUrl,
        storagePath: payload['public_id'] as String?,
        mimeType: attachment.mimeType,
        sizeBytes: (payload['bytes'] as num?)?.toInt() ?? attachment.sizeBytes,
        localPath: localPath,
      );
    } finally {
      if (compressedOutputPath != null) {
        try {
          await FlutterCompress.instance.releaseOutput(compressedOutputPath);
        } catch (error) {
          if (kDebugMode) {
            debugPrint(
              '[MediaCompression] Could not release temp output: $error',
            );
          }
        }
      }
    }
  }

  Future<String> _compressForUpload(
    FeedbackAttachmentModel attachment,
    File sourceFile,
  ) async {
    final sourcePath = sourceFile.path;
    final sourceSize = await sourceFile.length();
    final compressor = FlutterCompress.instance;

    try {
      if (attachment.type == AttachmentType.image) {
        if (sourceSize <= _imageTargetSizeKb * 1024) return sourcePath;

        final result = await compressor.compressImage(
          sourcePath,
          const ImageCompressConfig(
            targetSizeKB: _imageTargetSizeKb,
            maxWidth: 2560,
            maxHeight: 2560,
            keepOriginalIfLarger: true,
          ),
        );
        _logCompression(
          attachment.fileName,
          result.originalSizeBytes,
          result.compressedSizeBytes,
        );
        return result.outputPath;
      }

      if (sourceSize <= _videoTargetSizeMb * 1024 * 1024) return sourcePath;

      final result = await compressor.compress(
        sourcePath,
        const VideoCompressConfig(
          targetSizeMB: _videoTargetSizeMb,
          codec: VideoCodec.h264,
          container: VideoContainer.mp4,
          maxWidth: 1280,
          maxHeight: 1280,
          keepOriginalIfLarger: true,
        ),
      );
      _logCompression(
        attachment.fileName,
        result.originalSizeBytes,
        result.compressedSizeBytes,
      );
      return result.outputPath;
    } catch (error) {
      if (kDebugMode) {
        debugPrint(
          '[MediaCompression] Compression failed for ${attachment.fileName}; '
          'uploading the original instead: $error',
        );
      }
      return sourcePath;
    }
  }

  void _logCompression(
    String fileName,
    int originalBytes,
    int compressedBytes,
  ) {
    if (!kDebugMode) return;
    final originalMb = originalBytes / (1024 * 1024);
    final compressedMb = compressedBytes / (1024 * 1024);
    final savedPercent = originalBytes == 0
        ? 0.0
        : (1 - compressedBytes / originalBytes) * 100;
    debugPrint(
      '[MediaCompression] $fileName: '
      '${originalMb.toStringAsFixed(2)} MB → '
      '${compressedMb.toStringAsFixed(2)} MB '
      '(${savedPercent.toStringAsFixed(1)}% smaller)',
    );
  }

  String _ensureFileExtension(String secureUrl, String? format) {
    final uri = Uri.tryParse(secureUrl);
    if (uri == null || uri.pathSegments.isEmpty) return secureUrl;

    final segments = uri.pathSegments;
    final lastSegment = segments.last;
    if (lastSegment.contains('.')) return secureUrl;

    final extension = format?.trim().toLowerCase();
    if (extension == null || !RegExp(r'^[a-z0-9]+$').hasMatch(extension)) {
      throw const CloudinaryUploadException(
        'Cloudinary response did not include a valid asset format.',
      );
    }

    return uri
        .replace(
          pathSegments: [
            ...segments.take(segments.length - 1),
            '$lastSegment.$extension',
          ],
        )
        .toString();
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
