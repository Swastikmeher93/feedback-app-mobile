enum AttachmentType {
  image,
  video;

  static AttachmentType fromValue(Object? value) =>
      AttachmentType.values.firstWhere(
        (type) => type.name == value,
        orElse: () => AttachmentType.image,
      );
}

/// Feedback submitted by a user.
class FeedbackModel {
  const FeedbackModel({
    this.id,
    required this.name,
    required this.email,
    required this.contactNumber,
    this.location = '',
    required this.feedback,
    required this.description,
    this.userDevice = '',
    this.attachments = const [],
    this.createdAt,
  });

  final String? id;
  final String name;
  final String email;
  final String contactNumber;
  final String location;
  final String feedback;
  final String description;
  final String userDevice;
  final List<FeedbackAttachmentModel> attachments;
  final DateTime? createdAt;

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'contactNumber': contactNumber,
    'location': location,
    'feedback': feedback,
    'description': description,
    'userDevice': userDevice,
    'attachments': attachments.map((attachment) => attachment.toMap()).toList(),
    'createdAt': createdAt?.toIso8601String(),
  };

  factory FeedbackModel.fromMap(Map<String, Object?> map) => FeedbackModel(
    id: map['id'] as String?,
    name: map['name'] as String? ?? '',
    email: map['email'] as String? ?? '',
    contactNumber: map['contactNumber'] as String? ?? '',
    location: map['location'] as String? ?? '',
    feedback: map['feedback'] as String? ?? '',
    description: map['description'] as String? ?? '',
    userDevice: map['userDevice'] as String? ?? '',
    attachments: (map['attachments'] as List<Object?>? ?? const [])
        .whereType<Map>()
        .map(
          (attachment) => FeedbackAttachmentModel.fromMap(
            Map<String, Object?>.from(attachment),
          ),
        )
        .toList(growable: false),
    createdAt: _parseDateTime(map['createdAt']),
  );
}

/// Image or video metadata for a feedback attachment.
class FeedbackAttachmentModel {
  const FeedbackAttachmentModel({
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

  /// Temporary device path used before upload. Local paths are omitted from
  /// [toMap] because they are not available on other devices.
  final String? localPath;

  Map<String, Object?> toMap() => {
    'fileName': fileName,
    'type': type.name,
    'downloadUrl': downloadUrl,
    'storagePath': storagePath,
    'mimeType': mimeType,
    'sizeBytes': sizeBytes,
  };

  factory FeedbackAttachmentModel.fromMap(Map<String, Object?> map) =>
      FeedbackAttachmentModel(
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
