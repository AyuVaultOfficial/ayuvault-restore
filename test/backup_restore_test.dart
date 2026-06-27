import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:ayuvault_restore/ayuvault_restore.dart';
import 'package:cryptography/cryptography.dart' as cryptography;
import 'package:pointycastle/export.dart';
import 'package:test/test.dart';

void main() {
  group('safeRestorePath', () {
    test('accepts normal relative paths', () {
      final path = safeRestorePath(
        restoreRootPath: Directory.systemTemp.path,
        archiveEntryName: 'documents/report.pdf',
      );

      expect(path, isNotNull);
      expect(path, contains('documents'));
    });

    test('rejects unsafe paths', () {
      final root = Directory.systemTemp.path;
      expect(
        safeRestorePath(restoreRootPath: root, archiveEntryName: '../x'),
        isNull,
      );
      expect(
        safeRestorePath(restoreRootPath: root, archiveEntryName: '/x'),
        isNull,
      );
      expect(
        safeRestorePath(restoreRootPath: root, archiveEntryName: r'C:\x'),
        isNull,
      );
      expect(
        safeRestorePath(restoreRootPath: root, archiveEntryName: 'a/./b'),
        isNull,
      );
    });
  });

  test('verifies and extracts a compatible .avault backup', () async {
    final temp =
        await Directory.systemTemp.createTemp('ayuvault_restore_test_');
    addTearDown(() async {
      if (temp.existsSync()) {
        await temp.delete(recursive: true);
      }
    });

    final backup = File('${temp.path}/sample.avault');
    await _writeEncryptedBackup(backup, pin: '123456');

    final tool = const AyuVaultBackupTool();
    final summary = await tool.verify(backupPath: backup.path, pin: '123456');
    expect(summary.appVersion, '1.0.0');
    expect(summary.profileCount, 1);
    expect(summary.documentCount, 1);

    final result = await tool.extract(
      backupPath: backup.path,
      pin: '123456',
      outputDirectory: '${temp.path}/restore',
    );

    expect(result.extractedFiles, 2);
    expect(File('${temp.path}/restore/ayuvault.db').readAsStringSync(), 'db');
    expect(
      File('${temp.path}/restore/documents/report.txt').readAsStringSync(),
      'report',
    );
  });

  test('verifies and extracts a current v2 Argon2id .avault backup', () async {
    final temp =
        await Directory.systemTemp.createTemp('ayuvault_restore_test_');
    addTearDown(() async {
      if (temp.existsSync()) {
        await temp.delete(recursive: true);
      }
    });

    final backup = File('${temp.path}/sample_v2.avault');
    await _writeEncryptedV2Backup(backup, pin: '123456');

    final tool = const AyuVaultBackupTool();
    final summary = await tool.verify(backupPath: backup.path, pin: '123456');
    expect(summary.appVersion, '1.0.0');
    expect(summary.profileCount, 1);
    expect(summary.documentCount, 1);

    final result = await tool.extract(
      backupPath: backup.path,
      pin: '123456',
      outputDirectory: '${temp.path}/restore_v2',
    );

    expect(result.extractedFiles, 2);
    expect(
        File('${temp.path}/restore_v2/ayuvault.db').readAsStringSync(), 'db');
    expect(
      File('${temp.path}/restore_v2/documents/report.txt').readAsStringSync(),
      'report',
    );
  });

  test('rejects wrong PIN', () async {
    final temp =
        await Directory.systemTemp.createTemp('ayuvault_restore_test_');
    addTearDown(() async {
      if (temp.existsSync()) {
        await temp.delete(recursive: true);
      }
    });

    final backup = File('${temp.path}/sample.avault');
    await _writeEncryptedBackup(backup, pin: '123456');

    expect(
      const AyuVaultBackupTool().verify(
        backupPath: backup.path,
        pin: '000000',
      ),
      throwsA(isA<WrongPinOrDamagedBackupException>()),
    );
  });

  test('rejects invalid backup file selections', () async {
    final temp =
        await Directory.systemTemp.createTemp('ayuvault_restore_test_');
    addTearDown(() async {
      if (temp.existsSync()) {
        await temp.delete(recursive: true);
      }
    });

    final textFile = File('${temp.path}/sample.txt')..writeAsStringSync('x');
    final directory = Directory('${temp.path}/folder')..createSync();

    expect(
      const AyuVaultBackupTool().verify(
        backupPath: '',
        pin: '123456',
      ),
      throwsA(isA<BackupFormatException>()),
    );
    expect(
      const AyuVaultBackupTool().verify(
        backupPath: textFile.path,
        pin: '123456',
      ),
      throwsA(isA<BackupFormatException>()),
    );
    expect(
      const AyuVaultBackupTool().verify(
        backupPath: directory.path,
        pin: '123456',
      ),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('rejects empty PIN and invalid output folder', () async {
    final temp =
        await Directory.systemTemp.createTemp('ayuvault_restore_test_');
    addTearDown(() async {
      if (temp.existsSync()) {
        await temp.delete(recursive: true);
      }
    });

    final backup = File('${temp.path}/sample.avault');
    final existingFile = File('${temp.path}/existing.txt')
      ..writeAsStringSync('not a folder');
    await _writeEncryptedBackup(backup, pin: '123456');

    expect(
      const AyuVaultBackupTool().verify(
        backupPath: backup.path,
        pin: '',
      ),
      throwsA(isA<BackupFormatException>()),
    );
    expect(
      const AyuVaultBackupTool().extract(
        backupPath: backup.path,
        pin: '123456',
        outputDirectory: '',
      ),
      throwsA(isA<BackupFormatException>()),
    );
    expect(
      const AyuVaultBackupTool().extract(
        backupPath: backup.path,
        pin: '123456',
        outputDirectory: existingFile.path,
      ),
      throwsA(isA<BackupFormatException>()),
    );
  });
}

Future<void> _writeEncryptedBackup(File output, {required String pin}) async {
  final archive = Archive()
    ..addFile(ArchiveFile.string('app.db', 'db'))
    ..addFile(ArchiveFile.string('documents/report.txt', 'report'))
    ..addFile(
      ArchiveFile.string(
        'manifest.json',
        jsonEncode({
          'version': '1.0.0',
          'created_at': '2026-06-23T12:00:00.000Z',
          'profile_count': 1,
          'profile_names': ['Demo'],
          'document_count': 1,
          'document_ids': ['doc1'],
        }),
      ),
    );
  final zipBytes = ZipEncoder().encode(archive);
  final salt = Uint8List.fromList(List<int>.generate(32, (i) => i + 1));
  final iv = Uint8List.fromList(List<int>.generate(12, (i) => i + 2));
  final key = deriveBackupKey(pin: pin, salt: salt);
  final cipher = GCMBlockCipher(AESEngine())
    ..init(true, AEADParameters(KeyParameter(key), 128, iv, Uint8List(0)));
  final encrypted = cipher.process(Uint8List.fromList(zipBytes));
  await output.writeAsBytes([...salt, ...iv, ...encrypted]);
}

Future<void> _writeEncryptedV2Backup(File output, {required String pin}) async {
  final archive = _sampleArchive();
  final zipBytes = ZipEncoder().encode(archive);
  final salt = Uint8List.fromList(List<int>.generate(32, (i) => i + 1));
  final iv = Uint8List.fromList(List<int>.generate(12, (i) => i + 2));
  final header = buildCurrentBackupHeaderBytes(salt: salt, iv: iv);
  final key = await _deriveArgon2idTestKey(pin: pin, salt: salt);
  final cipher = GCMBlockCipher(AESEngine())
    ..init(true, AEADParameters(KeyParameter(key), 128, iv, header));
  final encrypted = cipher.process(Uint8List.fromList(zipBytes));
  await output.writeAsBytes([...header, ...encrypted]);
}

Archive _sampleArchive() {
  return Archive()
    ..addFile(ArchiveFile.string('app.db', 'db'))
    ..addFile(ArchiveFile.string('documents/report.txt', 'report'))
    ..addFile(
      ArchiveFile.string(
        'manifest.json',
        jsonEncode({
          'version': '1.0.0',
          'created_at': '2026-06-23T12:00:00.000Z',
          'profile_count': 1,
          'profile_names': ['Demo'],
          'document_count': 1,
          'document_ids': ['doc1'],
        }),
      ),
    );
}

Future<Uint8List> _deriveArgon2idTestKey({
  required String pin,
  required Uint8List salt,
}) async {
  final algorithm = cryptography.Argon2id(
    memory: argon2MemoryKiB,
    iterations: argon2Iterations,
    parallelism: argon2Parallelism,
    hashLength: keyLengthBytes,
  );
  final key = await algorithm.deriveKeyFromPassword(
    password: pin,
    nonce: salt,
  );
  return Uint8List.fromList(await key.extractBytes());
}
