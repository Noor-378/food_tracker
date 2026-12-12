import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../data/local/data_change_notifier.dart';
import '../database/app_database.dart';
import 'image_storage_service.dart';
import 'settings_service.dart';

typedef DirectoryProvider = Future<Directory> Function();

class BackupException implements Exception {
  const BackupException(this.messageKey, [this.detail]);

  final String messageKey;
  final Object? detail;

  @override
  String toString() => 'BackupException($messageKey${detail == null ? '' : ': $detail'})';
}

class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.schemaVersion,
    required this.appVersion,
    required this.createdAt,
    required this.counts,
    required this.databaseSha256,
    required this.imageCount,
  });

  factory BackupManifest.fromJson(Map<String, Object?> json) {
    final formatVersion = json['formatVersion'];
    final schemaVersion = json['schemaVersion'];
    final createdAt = json['createdAtUtc'];
    final sha = json['databaseSha256'];
    final counts = json['counts'];
    if (formatVersion is! int || schemaVersion is! int || createdAt is! String || sha is! String || counts is! Map) {
      throw const FormatException('Incomplete backup manifest');
    }
    final parsedCounts = <String, int>{};
    for (final MapEntry(:key, :value) in counts.entries) {
      if (key is! String || value is! int) throw const FormatException('Invalid backup counts');
      parsedCounts[key] = value;
    }
    final imageCount = json['imageCount'];
    return BackupManifest(
      formatVersion: formatVersion,
      schemaVersion: schemaVersion,
      appVersion: json['appVersion'] is String ? json['appVersion']! as String : '',
      createdAt: DateTime.parse(createdAt).toUtc(),
      counts: parsedCounts,
      databaseSha256: sha,
      imageCount: imageCount is int ? imageCount : 0,
    );
  }

  final int formatVersion;
  final int schemaVersion;
  final String appVersion;
  final DateTime createdAt;
  final Map<String, int> counts;
  final String databaseSha256;
  final int imageCount;

  int countOf(String table) => counts[table] ?? 0;

  Map<String, Object> toJson() => {
        'formatVersion': formatVersion,
        'schemaVersion': schemaVersion,
        'appVersion': appVersion,
        'createdAtUtc': createdAt.toUtc().toIso8601String(),
        'counts': counts,
        'databaseSha256': databaseSha256,
        'imageCount': imageCount,
      };
}

class StagedBackup {
  const StagedBackup({
    required this.manifest,
    required this.directory,
    required this.preferences,
    required this.imageNames,
  });

  final BackupManifest manifest;
  final Directory directory;
  final Map<String, String> preferences;
  final List<String> imageNames;

  File get databaseFile => File(p.join(directory.path, BackupService.databaseEntry));
}

class BackupService {
  BackupService({
    required this._database,
    required this._images,
    required this._settings,
    required this._notifier,
    DirectoryProvider? workDirectory,
    DateTime Function()? clock,
  })  : _workDirectory = workDirectory ?? defaultWorkDirectory,
        _clock = clock ?? DateTime.now;

  static const int formatVersion = 1;
  static const String appVersion = '1.0.0+1';
  static const String fileExtension = 'ftbak';
  static const String mimeType = 'application/zip';
  static const String manifestEntry = 'manifest.json';
  static const String databaseEntry = 'database.sqlite';
  static const String preferencesEntry = 'prefs.json';
  static const String imagesFolder = ImageStorageService.imagesFolder;
  static const int maxArchiveBytes = 2 * 1024 * 1024 * 1024;
  static const String attachedName = 'backup_source';

  final AppDatabase _database;
  final ImageStorageService _images;
  final SettingsService _settings;
  final DataChangeNotifier _notifier;
  final DirectoryProvider _workDirectory;
  final DateTime Function() _clock;

  static Future<Directory> defaultWorkDirectory() async =>
      Directory(p.join((await getTemporaryDirectory()).path, 'food_tracker_transfer'));

  static bool isAllowedEntry(String name) {
    if (name == manifestEntry || name == databaseEntry || name == preferencesEntry) return true;
    final parts = name.split('/');
    if (parts.length != 2 || parts.first != imagesFolder) return false;
    final fileName = parts.last;
    return fileName.isNotEmpty &&
        fileName != '.' &&
        fileName != '..' &&
        !fileName.contains('\\') &&
        !fileName.contains(':') &&
        p.basename(fileName) == fileName;
  }

  static String fileNameFor(DateTime at) {
    String two(int value) => value.toString().padLeft(2, '0');
    return 'food_tracker_backup_${at.year}${two(at.month)}${two(at.day)}_${two(at.hour)}${two(at.minute)}.$fileExtension';
  }

  Future<Directory> clearWorkDirectory() async {
    final root = await _workDirectory();
    if (await root.exists()) await root.delete(recursive: true);
    await root.create(recursive: true);
    return root;
  }

  Future<(File, BackupManifest)> createBackup() async {
    final root = await clearWorkDirectory();
    final staging = await Directory(p.join(root.path, 'snapshot')).create(recursive: true);
    final databaseFile = File(p.join(staging.path, databaseEntry));
    await _database.customStatement('VACUUM INTO ?', [databaseFile.path]);
    final (counts, schemaVersion) = await _withAttached(
      databaseFile,
      () async => (await _countTables(attachedName), await _userVersion(attachedName)),
    );

    final images = <String, String>{};
    for (final relativePath in await _referencedImages()) {
      final name = p.posix.basename(relativePath);
      final file = _images.resolve(relativePath);
      if (isAllowedEntry('$imagesFolder/$name') && await file.exists()) images['$imagesFolder/$name'] = file.path;
    }

    final manifest = BackupManifest(
      formatVersion: formatVersion,
      schemaVersion: schemaVersion,
      appVersion: appVersion,
      createdAt: _clock().toUtc(),
      counts: counts,
      databaseSha256: await _sha256(databaseFile),
      imageCount: images.length,
    );
    final manifestFile = File(p.join(staging.path, manifestEntry));
    await manifestFile.writeAsString(jsonEncode(manifest.toJson()));
    final preferencesFile = File(p.join(staging.path, preferencesEntry));
    await preferencesFile.writeAsString(jsonEncode(_settings.exportPreferences()));

    final archivePath = p.join(root.path, fileNameFor(_clock()));
    final entries = <String, String>{
      manifestEntry: manifestFile.path,
      databaseEntry: databaseFile.path,
      preferencesEntry: preferencesFile.path,
      ...images,
    };
    await _runWriteArchive(archivePath, entries);
    await staging.delete(recursive: true);
    return (File(archivePath), manifest);
  }

  Future<StagedBackup> stage(File source) async {
    final root = await _workDirectory();
    final directory = Directory(p.join(root.path, 'restore_${_clock().microsecondsSinceEpoch}'));
    try {
      if (!await source.exists()) throw const BackupException('backup_error_invalid');
      if (await source.length() > maxArchiveBytes) throw const BackupException('backup_error_too_large');
      await directory.create(recursive: true);
      final extracted = await _runExtractArchive(source.path, directory.path);
      if (extracted == null) throw const BackupException('backup_error_invalid');
      if (!extracted.contains(manifestEntry) || !extracted.contains(databaseEntry)) {
        throw const BackupException('backup_error_invalid');
      }

      final manifest = await _readManifest(File(p.join(directory.path, manifestEntry)));
      if (manifest.formatVersion != formatVersion) throw const BackupException('backup_error_version');
      if (manifest.schemaVersion > _database.schemaVersion) throw const BackupException('backup_error_newer');
      if (manifest.schemaVersion < 1) throw const BackupException('backup_error_invalid');

      final databaseFile = File(p.join(directory.path, databaseEntry));
      if (await _sha256(databaseFile) != manifest.databaseSha256) throw const BackupException('backup_error_corrupt');
      await _verifyDatabase(databaseFile, manifest.schemaVersion);
      if (manifest.schemaVersion < _database.schemaVersion) {
        await _migrate(databaseFile);
        await _verifyDatabase(databaseFile, _database.schemaVersion);
      }

      return StagedBackup(
        manifest: manifest,
        directory: directory,
        preferences: await _readPreferences(File(p.join(directory.path, preferencesEntry))),
        imageNames: [
          for (final name in extracted)
            if (name.startsWith('$imagesFolder/')) name.substring(imagesFolder.length + 1),
        ],
      );
    } catch (error) {
      await _deleteQuietly(directory);
      if (error is BackupException) rethrow;
      throw BackupException('backup_error_invalid', error);
    }
  }

  Future<void> restore(StagedBackup staged) async {
    try {
      await _images.imagesDirectory.create(recursive: true);
      for (final name in staged.imageNames) {
        final target = _images.resolve(p.posix.join(imagesFolder, name));
        if (!await target.exists()) {
          await File(p.join(staged.directory.path, imagesFolder, name)).copy(target.path);
        }
      }
      final tables = [for (final table in _database.allTables) table.actualTableName];
      await _withAttached(staged.databaseFile, () async {
        final columns = <String, List<String>>{};
        for (final table in tables) {
          columns[table] = await _columnsOf('main', table);
        }
        final hasSequence = await _hasTable(attachedName, 'sqlite_sequence');
        await _database.transaction(() async {
          await _database.customStatement('PRAGMA defer_foreign_keys = ON');
          for (final table in tables.reversed) {
            await _database.customStatement('DELETE FROM main."$table"');
          }
          for (final table in tables) {
            final list = columns[table]!.map((column) => '"$column"').join(', ');
            await _database.customStatement('INSERT INTO main."$table" ($list) SELECT $list FROM $attachedName."$table"');
          }
          if (hasSequence) {
            await _database.customStatement('DELETE FROM main.sqlite_sequence');
            await _database.customStatement('INSERT INTO main.sqlite_sequence (name, seq) SELECT name, seq FROM $attachedName.sqlite_sequence');
          }
        });
      });
    } on BackupException {
      rethrow;
    } catch (error) {
      throw BackupException('backup_error_restore', error);
    } finally {
      await _deleteQuietly(staged.directory);
    }
    for (final change in DataChange.values) {
      _notifier.notify(change);
    }
  }

  Future<void> discard(StagedBackup staged) => _deleteQuietly(staged.directory);

  Future<Set<String>> _referencedImages() async {
    final rows = await _database.customSelect(
      'SELECT image_path FROM food_entries WHERE image_path IS NOT NULL '
      'UNION SELECT image_path FROM food_templates WHERE image_path IS NOT NULL',
    ).get();
    return rows.map((row) => row.read<String>('image_path')).toSet();
  }

  Future<T> _withAttached<T>(File file, Future<T> Function() action) async {
    await _database.customStatement('ATTACH DATABASE ? AS $attachedName', [file.path]);
    try {
      return await action();
    } finally {
      await _database.customStatement('DETACH DATABASE $attachedName');
    }
  }

  Future<Map<String, int>> _countTables(String schema) async {
    final counts = <String, int>{};
    for (final table in _database.allTables) {
      final name = table.actualTableName;
      final row = await _database.customSelect('SELECT COUNT(*) AS c FROM $schema."$name"').getSingle();
      counts[name] = row.read<int>('c');
    }
    return counts;
  }

  Future<int> _userVersion(String schema) async {
    final row = await _database.customSelect('PRAGMA $schema.user_version').getSingle();
    return row.data.values.first as int;
  }

  Future<void> _verifyDatabase(File file, int expectedVersion) async {
    await _withAttached(file, () async {
      final integrity = await _database.customSelect('PRAGMA $attachedName.integrity_check').get();
      if (integrity.length != 1 || integrity.single.data.values.first != 'ok') {
        throw const BackupException('backup_error_corrupt');
      }
      final version = await _userVersion(attachedName);
      if (version != expectedVersion) throw const BackupException('backup_error_corrupt');
      for (final table in _database.allTables) {
        final name = table.actualTableName;
        if (!await _hasTable(attachedName, name)) throw const BackupException('backup_error_invalid');
        final missing = (await _columnsOf('main', name)).toSet().difference((await _columnsOf(attachedName, name)).toSet());
        if (missing.isNotEmpty) throw const BackupException('backup_error_invalid');
      }
    });
  }

  Future<bool> _hasTable(String schema, String table) async {
    final rows = await _database.customSelect(
      "SELECT 1 FROM $schema.sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable.withString(table)],
    ).get();
    return rows.isNotEmpty;
  }

  Future<List<String>> _columnsOf(String schema, String table) async {
    final rows = await _database.customSelect('PRAGMA $schema.table_info("$table")').get();
    return [for (final row in rows) row.read<String>('name')];
  }

  Future<void> _migrate(File file) async {
    final staged = AppDatabase(NativeDatabase(file));
    try {
      await staged.customSelect('SELECT 1').get();
    } finally {
      await staged.close();
    }
  }

  static Future<BackupManifest> _readManifest(File file) async {
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, Object?>) throw const FormatException('Manifest is not an object');
      return BackupManifest.fromJson(decoded);
    } on FormatException catch (error) {
      throw BackupException('backup_error_invalid', error);
    }
  }

  static Future<Map<String, String>> _readPreferences(File file) async {
    if (!await file.exists()) return const {};
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return const {};
      return {
        for (final MapEntry(:key, :value) in decoded.entries)
          if (key is String && value is String) key: value,
      };
    } on FormatException {
      return const {};
    }
  }

  static Future<String> _sha256(File file) async => (await sha256.bind(file.openRead()).first).toString();

  static Future<void> _deleteQuietly(Directory directory) async {
    try {
      if (await directory.exists()) await directory.delete(recursive: true);
    } on FileSystemException {
      return;
    }
  }

  static Future<void> _runWriteArchive(String archivePath, Map<String, String> entries) =>
      Isolate.run(() => _writeArchive(archivePath, entries));

  static Future<List<String>?> _runExtractArchive(String sourcePath, String targetPath) =>
      Isolate.run(() => _extractArchive(sourcePath, targetPath));

  static Future<void> _writeArchive(String archivePath, Map<String, String> entries) async {
    final encoder = ZipFileEncoder()..create(archivePath);
    try {
      for (final MapEntry(key: name, value: path) in entries.entries) {
        await encoder.addFile(File(path), name);
      }
    } finally {
      await encoder.close();
    }
  }

  static List<String>? _extractArchive(String sourcePath, String targetPath) {
    final input = InputFileStream(sourcePath);
    try {
      final archive = ZipDecoder().decodeStream(input, verify: true);
      var totalBytes = 0;
      final names = <String>[];
      for (final entry in archive) {
        if (!entry.isFile) continue;
        if (!isAllowedEntry(entry.name) || names.contains(entry.name)) return null;
        totalBytes += entry.size;
        if (totalBytes > maxArchiveBytes) return null;
        names.add(entry.name);
      }
      for (final entry in archive) {
        if (!entry.isFile) continue;
        final target = File(p.joinAll([targetPath, ...entry.name.split('/')]));
        target.parent.createSync(recursive: true);
        final output = OutputFileStream(target.path);
        try {
          entry.writeContent(output);
        } finally {
          output.closeSync();
        }
      }
      return names;
    } on Object {
      return null;
    } finally {
      input.closeSync();
    }
  }
}
