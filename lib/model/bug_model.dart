enum BugType {
  feedback,
  issue,
  bug;

  String get label => switch (this) {
    BugType.feedback => 'Feedback',
    BugType.issue => 'Issue',
    BugType.bug => 'Bug report',
  };

  static BugType fromValue(Object? value) => BugType.values.firstWhere(
    (type) => type.name == value,
    orElse: () => BugType.feedback,
  );
}

enum AttachmentType {
  image,
  video;

  static AttachmentType fromValue(Object? value) =>
      AttachmentType.values.firstWhere(
        (type) => type.name == value,
        orElse: () => AttachmentType.image,
      );
}

/// A feedback, issue, or bug report submitted by a user.
class BugModel {
  const BugModel({
    this.id,
    required this.name,
    required this.email,
    required this.contactNumber,
    required this.type,
    required this.title,
    required this.description,
    this.attachments = const [],
    this.createdAt,
  });

  final String? id;
  final String name;
  final String email;
  final String contactNumber;
  final BugType type;
  final String title;
  final String description;
  final List<BugAttachmentModel> attachments;
  final DateTime? createdAt;

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'contactNumber': contactNumber,
    'type': type.name,
    'title': title,
    'description': description,
    'attachments': attachments.map((attachment) => attachment.toMap()).toList(),
    'createdAt': createdAt?.toIso8601String(),
  };

  factory BugModel.fromMap(Map<String, Object?> map) => BugModel(
    id: map['id'] as String?,
    name: map['name'] as String? ?? '',
    email: map['email'] as String? ?? '',
    contactNumber: map['contactNumber'] as String? ?? '',
    type: BugType.fromValue(map['type']),
    title: map['title'] as String? ?? '',
    description: map['description'] as String? ?? '',
    attachments: (map['attachments'] as List<Object?>? ?? const [])
        .whereType<Map>()
        .map(
          (attachment) =>
              BugAttachmentModel.fromMap(Map<String, Object?>.from(attachment)),
        )
        .toList(growable: false),
    createdAt: _parseDateTime(map['createdAt']),
  );
}

/// Metadata for an uploaded image or video attached to a report.
class BugAttachmentModel {
  const BugAttachmentModel({
    required this.fileName,
    required this.type,
    this.downloadUrl,
    this.storagePath,
    this.mimeType,
    this.sizeBytes,
    this.localPath,
  });

  final String fileName;
  final AttachmentType type;
  final String? downloadUrl;
  final String? storagePath;
  final String? mimeType;
  final int? sizeBytes;

  /// Temporary device path used before upload. It is intentionally not stored
  /// in [toMap], because a local path is not available on other devices.
  final String? localPath;

  Map<String, Object?> toMap() => {
    'fileName': fileName,
    'type': type.name,
    'downloadUrl': downloadUrl,
    'storagePath': storagePath,
    'mimeType': mimeType,
    'sizeBytes': sizeBytes,
  };

  factory BugAttachmentModel.fromMap(Map<String, Object?> map) =>
      BugAttachmentModel(
        fileName: map['fileName'] as String? ?? '',
        type: AttachmentType.fromValue(map['type']),
        downloadUrl: map['downloadUrl'] as String?,
        storagePath: map['storagePath'] as String?,
        mimeType: map['mimeType'] as String?,
        sizeBytes: (map['sizeBytes'] as num?)?.toInt(),
      );
}

DateTime? _parseDateTime(Object? value) {
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}
