import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:local_auth/local_auth.dart';

import '../model/feedback_model.dart';

class FeedbackCsvExportService {
  FeedbackCsvExportService({LocalAuthentication? localAuth})
    : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  Future<Uri?> saveFeedback(List<FeedbackModel> feedbacks) async {
    final bool authenticated;
    try {
      authenticated = await _localAuth.authenticate(
        localizedReason: 'Verify your identity to export feedback as a CSV.',
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      throw const CsvExportAuthenticationException();
    }
    if (!authenticated) throw const CsvExportAuthenticationException();

    final now = DateTime.now();
    final fileName =
        'feedback_${now.year.toString().padLeft(4, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}.csv';
    final csv = _buildCsv(feedbacks);
    final bytes = Uint8List.fromList(utf8.encode('\uFEFF$csv'));

    return FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'text/csv',
      dialogTitle: 'Save feedback CSV',
    );
  }

  String _buildCsv(List<FeedbackModel> feedbacks) {
    const headers = [
      'Submitted At',
      'Device Owner',
      'Email',
      'Contact Number',
      'Location',
      'Bug/Issue',
      'User Device',
      'Description',
      'Media Links',
    ];
    final rows = <List<String>>[
      headers,
      for (final feedback in feedbacks)
        [
          feedback.createdAt?.toIso8601String() ?? '',
          feedback.name,
          feedback.email,
          feedback.contactNumber,
          feedback.location,
          feedback.feedback,
          feedback.userDevice,
          feedback.description,
          feedback.attachments
              .map((attachment) => attachment.downloadUrl?.trim() ?? '')
              .where((url) => url.isNotEmpty)
              .join(' | '),
        ],
    ];

    return rows.map((row) => row.map(_escapeCell).join(',')).join('\r\n');
  }

  String _escapeCell(String value) {
    final safeValue = RegExp(r'^\s*[=+\-@]').hasMatch(value)
        ? "'$value"
        : value;
    return '"${safeValue.replaceAll('"', '""')}"';
  }
}

class CsvExportAuthenticationException implements Exception {
  const CsvExportAuthenticationException();
}
