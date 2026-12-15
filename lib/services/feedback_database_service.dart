import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../model/feedback_model.dart';

/// Stores feedback and its attachment files locally until they are synced.
///
/// Call [getPendingFeedback] from the future sync worker, upload each item,
/// then call [markSynced] after the server confirms the upload.
class FeedbackDatabaseService {
  FeedbackDatabaseService();

  static const _databaseName = 'feedback_app.db';
  static const _databaseVersion = 3;
  static const _feedbackTable = 'feedback';
  static const _attachmentsTable = 'feedback_attachments';
  static const _settingsTable = 'app_settings';

  Database? _database;

  Future<Database> get _db async => _database ??= await _openDatabase();

  Future<Database> _openDatabase() async {
    final databasesPath = await getDatabasesPath();
    final databasePath = p.join(databasesPath, _databaseName);

    return openDatabase(
      databasePath,
      version: _databaseVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE $_feedbackTable "
            "ADD COLUMN user_device TEXT NOT NULL DEFAULT ''",
          );
        }
        if (oldVersion < 3) {
          await db.execute('''
            CREATE TABLE $_settingsTable (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            )
          ''');
        }
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_feedbackTable (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            email TEXT NOT NULL,
            contact_number TEXT NOT NULL,
            location TEXT NOT NULL,
            feedback TEXT NOT NULL,
            description TEXT NOT NULL,
            user_device TEXT NOT NULL DEFAULT '',
            created_at TEXT NOT NULL,
            sync_status TEXT NOT NULL DEFAULT 'pending',
            remote_id TEXT,
            sync_error TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE $_attachmentsTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            feedback_id TEXT NOT NULL,
            file_name TEXT NOT NULL,
            type TEXT NOT NULL,
            download_url TEXT,
            storage_path TEXT,
            mime_type TEXT,
            size_bytes INTEGER,
            local_path TEXT,
            FOREIGN KEY (feedback_id) REFERENCES $_feedbackTable(id)
              ON DELETE CASCADE
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_feedback_sync_status '
          'ON $_feedbackTable(sync_status, created_at)',
        );
        await db.execute('''
          CREATE TABLE $_settingsTable (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
      },
    );
  }

  /// Saves a report as pending and copies selected media into app storage.
  /// Returns the saved model with a stable local id and durable attachment paths.
  Future<FeedbackModel> saveFeedback(FeedbackModel feedback) async {
    final db = await _db;
    final id = feedback.id ?? _newLocalId();
    final attachments = await _persistAttachments(id, feedback.attachments);
    final createdAt = feedback.createdAt ?? DateTime.now();

    await db.transaction((txn) async {
      await txn.insert(_feedbackTable, {
        'id': id,
        'name': feedback.name,
        'email': feedback.email,
        'contact_number': feedback.contactNumber,
        'location': feedback.location,
        'feedback': feedback.feedback,
        'description': feedback.description,
        'user_device': feedback.userDevice,
        'created_at': createdAt.toIso8601String(),
        'sync_status': 'pending',
        'remote_id': null,
        'sync_error': null,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      await txn.delete(
        _attachmentsTable,
        where: 'feedback_id = ?',
        whereArgs: [id],
      );
      for (final attachment in attachments) {
        await txn.insert(_attachmentsTable, {
          'feedback_id': id,
          'file_name': attachment.fileName,
          'type': attachment.type.name,
          'download_url': attachment.downloadUrl,
          'storage_path': attachment.storagePath,
          'mime_type': attachment.mimeType,
          'size_bytes': attachment.sizeBytes,
          'local_path': attachment.localPath,
        });
      }
    });

    final savedFeedback = FeedbackModel(
      id: id,
      name: feedback.name,
      email: feedback.email,
      contactNumber: feedback.contactNumber,
      location: feedback.location,
      feedback: feedback.feedback,
      description: feedback.description,
      userDevice: feedback.userDevice,
      attachments: attachments,
      createdAt: createdAt,
    );
    _printFeedbackTable(savedFeedback);
    return savedFeedback;
  }

  void _printFeedbackTable(FeedbackModel feedback) {
    const labelWidth = 18;
    const valueWidth = 72;
    final rows = <MapEntry<String, String>>[
      MapEntry('ID', feedback.id ?? ''),
      MapEntry('Name', feedback.name),
      MapEntry('Email', feedback.email),
      MapEntry('Contact number', feedback.contactNumber),
      MapEntry('Location', feedback.location),
      MapEntry('Feedback', feedback.feedback),
      MapEntry('Description', feedback.description),
      MapEntry('User device', feedback.userDevice),
      MapEntry('Created at', feedback.createdAt?.toIso8601String() ?? ''),
      MapEntry('Sync status', 'pending'),
      if (feedback.attachments.isEmpty) const MapEntry('Media URL', ''),
      for (var i = 0; i < feedback.attachments.length; i++) ...[
        MapEntry(
          'Media ${i + 1}',
          [
            feedback.attachments[i].type.name,
            feedback.attachments[i].fileName,
            if (feedback.attachments[i].mimeType case final mimeType?)
              'type: $mimeType',
            if (feedback.attachments[i].sizeBytes case final sizeBytes?)
              'size: $sizeBytes bytes',
            if (feedback.attachments[i].localPath case final localPath?)
              'path: $localPath',
          ].join(' | '),
        ),
        MapEntry(
          'Media URL ${i + 1}',
          feedback.attachments[i].downloadUrl ?? '',
        ),
      ],
    ];
    final border = '+${'-' * (labelWidth + 2)}+${'-' * (valueWidth + 2)}+';
    final output = <String>[
      '[SQLite] Feedback saved',
      border,
      _tableRow('FIELD', 'VALUE', labelWidth, valueWidth),
      border,
    ];

    for (final row in rows) {
      final valueLines = _wrapTableValue(row.value, valueWidth);
      for (var i = 0; i < valueLines.length; i++) {
        output.add(
          _tableRow(
            i == 0 ? row.key : '',
            valueLines[i],
            labelWidth,
            valueWidth,
          ),
        );
      }
      output.add(border);
    }

    debugPrint(output.join('\n'));
  }

  String _tableRow(String label, String value, int labelWidth, int valueWidth) {
    return '| ${label.padRight(labelWidth)} | ${value.padRight(valueWidth)} |';
  }

  List<String> _wrapTableValue(String value, int width) {
    final lines = <String>[];
    for (final line in value.isEmpty ? [''] : value.split('\n')) {
      final runes = line.runes.toList(growable: false);
      if (runes.isEmpty) {
        lines.add('');
        continue;
      }
      for (var start = 0; start < runes.length; start += width) {
        lines.add(String.fromCharCodes(runes.skip(start).take(width)));
      }
    }
    return lines;
  }

  /// Updates attachment metadata after remote uploads while keeping local paths.
  Future<void> updateFeedbackAttachments(
    String feedbackId,
    List<FeedbackAttachmentModel> attachments,
  ) async {
    final db = await _db;
    await db.transaction((txn) async {
      final savedFeedback = await txn.query(
        _feedbackTable,
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [feedbackId],
        limit: 1,
      );
      if (savedFeedback.isEmpty) {
        throw StateError('Feedback record $feedbackId was not found.');
      }

      await txn.delete(
        _attachmentsTable,
        where: 'feedback_id = ?',
        whereArgs: [feedbackId],
      );
      for (final attachment in attachments) {
        await txn.insert(_attachmentsTable, {
          'feedback_id': feedbackId,
          'file_name': attachment.fileName,
          'type': attachment.type.name,
          'download_url': attachment.downloadUrl,
          'storage_path': attachment.storagePath,
          'mime_type': attachment.mimeType,
          'size_bytes': attachment.sizeBytes,
          'local_path': attachment.localPath,
        });
      }
    });

    final updatedFeedback = await getFeedback(feedbackId);
    if (updatedFeedback != null) _printFeedbackTable(updatedFeedback);
  }

  /// Returns all locally stored reports, newest first.
  Future<List<FeedbackModel>> getAllFeedback() async {
    final db = await _db;
    final rows = await db.query(_feedbackTable, orderBy: 'created_at DESC');
    return _readFeedbackRows(db, rows);
  }

  Future<bool> getBooleanSetting(String key) async {
    final db = await _db;
    final rows = await db.query(
      _settingsTable,
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isNotEmpty && rows.first['value'] == 'true';
  }

  Future<void> setBooleanSetting(String key, bool value) async {
    final db = await _db;
    await db.insert(_settingsTable, {
      'key': key,
      'value': value ? 'true' : 'false',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Returns unsynced reports in submission order for an offline sync worker.
  Future<List<FeedbackModel>> getPendingFeedback() async {
    final db = await _db;
    final rows = await db.query(
      _feedbackTable,
      where: 'sync_status = ?',
      whereArgs: ['pending'],
      orderBy: 'created_at ASC',
    );
    return _readFeedbackRows(db, rows);
  }

  Future<FeedbackModel?> getFeedback(String id) async {
    final db = await _db;
    final rows = await db.query(
      _feedbackTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final reports = await _readFeedbackRows(db, rows);
    return reports.single;
  }

  /// Marks a report synced after the remote service has accepted it.
  Future<void> markSynced(String id, {String? remoteId}) async {
    final db = await _db;
    await db.update(
      _feedbackTable,
      {'sync_status': 'synced', 'remote_id': remoteId, 'sync_error': null},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Keeps a failed report queued and records the last sync error for debugging.
  Future<void> markSyncFailed(String id, Object error) async {
    final db = await _db;
    await db.update(
      _feedbackTable,
      {'sync_status': 'pending', 'sync_error': error.toString()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteFeedback(String id) async {
    final db = await _db;
    final feedback = await getFeedback(id);
    await db.delete(_feedbackTable, where: 'id = ?', whereArgs: [id]);

    for (final attachment in feedback?.attachments ?? const []) {
      final localPath = attachment.localPath;
      if (localPath == null) continue;
      final file = File(localPath);
      if (await file.exists()) await file.delete();
    }
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    await db?.close();
  }

  Future<List<FeedbackModel>> _readFeedbackRows(
    DatabaseExecutor db,
    List<Map<String, Object?>> rows,
  ) async {
    final reports = <FeedbackModel>[];
    for (final row in rows) {
      final id = row['id']! as String;
      final attachmentRows = await db.query(
        _attachmentsTable,
        where: 'feedback_id = ?',
        whereArgs: [id],
        orderBy: 'id ASC',
      );
      reports.add(
        FeedbackModel(
          id: id,
          name: row['name'] as String? ?? '',
          email: row['email'] as String? ?? '',
          contactNumber: row['contact_number'] as String? ?? '',
          location: row['location'] as String? ?? '',
          feedback: row['feedback'] as String? ?? '',
          description: row['description'] as String? ?? '',
          userDevice: row['user_device'] as String? ?? '',
          createdAt: DateTime.tryParse(row['created_at'] as String? ?? ''),
          attachments: attachmentRows
              .map(
                (attachment) => FeedbackAttachmentModel(
                  fileName: attachment['file_name'] as String? ?? '',
                  type: AttachmentType.fromValue(attachment['type']),
                  downloadUrl: attachment['download_url'] as String?,
                  storagePath: attachment['storage_path'] as String?,
                  mimeType: attachment['mime_type'] as String?,
                  sizeBytes: (attachment['size_bytes'] as num?)?.toInt(),
                  localPath: attachment['local_path'] as String?,
                ),
              )
              .toList(growable: false),
        ),
      );
    }
    return reports;
  }

  Future<List<FeedbackAttachmentModel>> _persistAttachments(
    String feedbackId,
    List<FeedbackAttachmentModel> attachments,
  ) async {
    if (attachments.isEmpty) return const [];

    final databasesPath = await getDatabasesPath();
    final attachmentDirectory = Directory(
      p.join(databasesPath, 'feedback_attachments'),
    );
    await attachmentDirectory.create(recursive: true);

    final persisted = <FeedbackAttachmentModel>[];
    for (var i = 0; i < attachments.length; i++) {
      final attachment = attachments[i];
      final sourcePath = attachment.localPath;
      var durablePath = sourcePath;

      if (sourcePath != null) {
        final source = File(sourcePath);
        if (await source.exists()) {
          final extension = p.extension(attachment.fileName).isNotEmpty
              ? p.extension(attachment.fileName)
              : p.extension(sourcePath);
          final destination = File(
            p.join(attachmentDirectory.path, '$feedbackId-$i$extension'),
          );
          if (source.absolute.path != destination.absolute.path) {
            await source.copy(destination.path);
          }
          durablePath = destination.path;
        }
      }

      persisted.add(
        FeedbackAttachmentModel(
          fileName: attachment.fileName,
          type: attachment.type,
          downloadUrl: attachment.downloadUrl,
          storagePath: attachment.storagePath,
          mimeType: attachment.mimeType,
          sizeBytes: attachment.sizeBytes,
          localPath: durablePath,
        ),
      );
    }
    return persisted;
  }

  String _newLocalId() {
    final randomPart = Random.secure().nextInt(1 << 32).toRadixString(16);
    return '${DateTime.now().microsecondsSinceEpoch}-$randomPart';
  }
}
