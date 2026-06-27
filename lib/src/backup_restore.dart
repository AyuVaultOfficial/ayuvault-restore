import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart' as cryptography;
import 'package:path/path.dart' as p;
import 'package:pointycastle/export.dart';

const backupFormatMagic = 'AVAULT';
const backupFormatVersion = 2;
const backupKdfArgon2id = 'argon2id';
const backupKdfPbkdf2Sha256 = 'pbkdf2-sha256';
const backupCipherAes256Gcm = 'aes-256-gcm';
const saltLengthBytes = 32;
const ivLengthBytes = 12;
const gcmTagBytes = 16;
const legacyPbkdf2Iterations = 200000;
const currentPbkdf2Iterations = 600000;
const argon2MemoryKiB = 47104;
const argon2Iterations = 1;
const argon2Parallelism = 1;
const keyLengthBytes = 32;
const ioChunkBytes = 64 * 1024;
const headerLengthBytes = 4;
const headerChecksumBytes = 32;
const maxHeaderBytes = 16 * 1024;

// Keep these limits aligned with the AyuVault mobile app. They bound memory,
// disk, and archive expansion behavior before any restored file is written.
const maxBackupSourceFileBytes = 150 * 1024 * 1024;
const maxBackupPlaintextBytes = 750 * 1024 * 1024;
const maxBackupEncryptedFileBytes = maxBackupPlaintextBytes +
    saltLengthBytes +
    ivLengthBytes +
    gcmTagBytes +
    (16 * 1024 * 1024);
const backupArchiveDbFileName = 'app.db';
const legacyBackupArchiveDbFileName = 'ayuvault.db';
const restoredDbFileName = 'ayuvault.db';

typedef ProgressCallback = void Function(RestoreProgress progress);

class AyuVaultBackupTool {
  const AyuVaultBackupTool();

  Future<BackupSummary> verify({
    required String backupPath,
    required String pin,
    ProgressCallback? onProgress,
  }) async {
    final decryptedZip = await _decryptBackupToTempZip(
      backupPath: backupPath,
      pin: pin,
      onProgress: onProgress,
    );
    try {
      onProgress?.call(const RestoreProgress('Reading archive', 0.75));
      final archive = await _decodeArchive(decryptedZip);
      final summary = _readSummary(archive);
      _validateArchive(archive);
      onProgress?.call(const RestoreProgress('Verified', 1));
      return summary;
    } finally {
      await _deleteIfExists(decryptedZip);
    }
  }

  Future<ExtractResult> extract({
    required String backupPath,
    required String pin,
    required String outputDirectory,
    ProgressCallback? onProgress,
  }) async {
    _validatePin(pin);
    _validateOutputDirectory(outputDirectory);
    final decryptedZip = await _decryptBackupToTempZip(
      backupPath: backupPath,
      pin: pin,
      onProgress: onProgress,
    );

    try {
      onProgress?.call(const RestoreProgress('Reading archive', 0.65));
      final archive = await _decodeArchive(decryptedZip);
      _validateArchive(archive);
      final summary = _readSummary(archive);
      final outputRoot = Directory(outputDirectory);
      await outputRoot.create(recursive: true);

      var extractedFiles = 0;
      var extractedBytes = 0;
      final files = archive.files
          .where((entry) => entry.isFile && entry.name != 'manifest.json')
          .toList(growable: false);

      for (var i = 0; i < files.length; i++) {
        final entry = files[i];
        final restoreName = switch (entry.name) {
          backupArchiveDbFileName ||
          legacyBackupArchiveDbFileName =>
            restoredDbFileName,
          _ => entry.name,
        };
        final destPath = safeRestorePath(
          restoreRootPath: outputRoot.path,
          archiveEntryName: restoreName,
        );
        if (destPath == null) {
          throw BackupFormatException(
              'Unsafe backup entry path: ${entry.name}');
        }

        final destFile = File(destPath);
        await destFile.parent.create(recursive: true);
        final output = OutputFileStream(destPath);
        try {
          entry.writeContent(output);
        } finally {
          await output.close();
        }

        extractedFiles++;
        extractedBytes += entry.size;
        onProgress?.call(
          RestoreProgress(
            'Extracting ${entry.name}',
            0.70 + 0.30 * ((i + 1) / files.length),
            currentFile: entry.name,
            completedFiles: extractedFiles,
            totalFiles: files.length,
          ),
        );
      }

      onProgress?.call(const RestoreProgress('Complete', 1));
      return ExtractResult(
        outputDirectory: outputRoot.absolute.path,
        extractedFiles: extractedFiles,
        extractedBytes: extractedBytes,
        summary: summary,
      );
    } finally {
      await _deleteIfExists(decryptedZip);
    }
  }

  Future<File> _decryptBackupToTempZip({
    required String backupPath,
    required String pin,
    ProgressCallback? onProgress,
  }) async {
    _validatePin(pin);
    final file = _validateBackupFile(backupPath);

    final encryptedLength = await file.length();
    if (encryptedLength > maxBackupEncryptedFileBytes) {
      throw BackupFormatException(
        'Backup file is too large. Maximum supported encrypted size is '
        '${formatBytes(maxBackupEncryptedFileBytes)}.',
      );
    }
    if (encryptedLength <= saltLengthBytes + ivLengthBytes) {
      throw const BackupFormatException(
          'Backup file is corrupted or too small.');
    }

    onProgress?.call(const RestoreProgress('Reading backup header', 0.05));
    final header = await _readBackupHeader(file);

    onProgress?.call(const RestoreProgress('Deriving backup key', 0.15));
    final key = await _deriveBackupKey(pin: pin, header: header);

    final tempDir = await Directory.systemTemp.createTemp('ayuvault_restore_');
    final tempZip = File(p.join(tempDir.path, 'backup.zip'));

    try {
      await _decryptFileAesGcm(
        input: file,
        output: tempZip,
        key: key,
        iv: header.iv,
        encryptedOffset: header.encryptedOffset,
        aad: header.aad,
        encryptedLength: encryptedLength,
        onProgress: (progress) {
          onProgress?.call(
            RestoreProgress('Decrypting backup', 0.20 + 0.45 * progress),
          );
        },
      );
      final zipLength = await tempZip.length();
      if (zipLength > maxBackupPlaintextBytes) {
        throw BackupFormatException(
          'Backup archive is too large. Maximum supported archive size is '
          '${formatBytes(maxBackupPlaintextBytes)}.',
        );
      }
      return tempZip;
    } catch (_) {
      await _deleteIfExists(tempZip);
      await _deleteDirectoryIfEmpty(tempDir);
      rethrow;
    }
  }
}

File _validateBackupFile(String backupPath) {
  final trimmedPath = backupPath.trim();
  if (trimmedPath.isEmpty) {
    throw const BackupFormatException('Backup path is required.');
  }
  if (p.extension(trimmedPath).toLowerCase() != '.avault') {
    throw const BackupFormatException(
        'Backup file must use the .avault extension.');
  }
  final entityType = FileSystemEntity.typeSync(trimmedPath);
  if (entityType == FileSystemEntityType.notFound) {
    throw const BackupFormatException('Backup file not found.');
  }
  if (entityType != FileSystemEntityType.file) {
    throw const BackupFormatException('Backup path must point to a file.');
  }
  return File(trimmedPath);
}

/// Validates only the selected backup path, without asking for or using a PIN.
///
/// The CLI calls this before prompting so obvious file-selection mistakes do
/// not cause users to enter sensitive data unnecessarily.
void validateBackupInputPath(String backupPath) {
  _validateBackupFile(backupPath);
}

void _validatePin(String pin) {
  if (pin.trim().isEmpty) {
    throw const BackupFormatException('Backup PIN is required.');
  }
}

void _validateOutputDirectory(String outputDirectory) {
  final trimmedPath = outputDirectory.trim();
  if (trimmedPath.isEmpty) {
    throw const BackupFormatException('Output folder is required.');
  }
  final entityType = FileSystemEntity.typeSync(trimmedPath);
  if (entityType == FileSystemEntityType.file) {
    throw const BackupFormatException(
        'Output folder path points to an existing file.');
  }
}

/// Validates the destination path without creating it.
///
/// An empty path can resolve to the current working directory in some APIs,
/// which is too surprising for extracted health data.
void validateRestoreOutputDirectory(String outputDirectory) {
  _validateOutputDirectory(outputDirectory);
}

/// Derives the AES-256 key used by AyuVault backup format v1.
///
/// Format v1 intentionally mirrors the mobile app:
/// PBKDF2-HMAC-SHA256(PIN, 32-byte salt, 200,000 iterations, 32-byte key).
Uint8List deriveBackupKey({required String pin, required Uint8List salt}) {
  final params = Pbkdf2Parameters(
    salt,
    legacyPbkdf2Iterations,
    keyLengthBytes,
  );
  final mac = HMac(SHA256Digest(), 64);
  final generator = PBKDF2KeyDerivator(mac)..init(params);
  return generator.process(Uint8List.fromList(utf8.encode(pin)));
}

Uint8List _derivePbkdf2BackupKey({
  required String pin,
  required Uint8List salt,
  required int iterations,
}) {
  final params = Pbkdf2Parameters(salt, iterations, keyLengthBytes);
  final mac = HMac(SHA256Digest(), 64);
  final generator = PBKDF2KeyDerivator(mac)..init(params);
  return generator.process(Uint8List.fromList(utf8.encode(pin)));
}

Future<Uint8List> _deriveArgon2idBackupKey({
  required String pin,
  required Uint8List salt,
  required int memoryKiB,
  required int iterations,
  required int parallelism,
}) async {
  final algorithm = cryptography.Argon2id(
    memory: memoryKiB,
    iterations: iterations,
    parallelism: parallelism,
    hashLength: keyLengthBytes,
  );
  final key = await algorithm.deriveKeyFromPassword(
    password: pin,
    nonce: salt,
  );
  return Uint8List.fromList(await key.extractBytes());
}

Future<Uint8List> _deriveBackupKey({
  required String pin,
  required BackupHeader header,
}) {
  switch (header.kdfId) {
    case backupKdfArgon2id:
      return _deriveArgon2idBackupKey(
        pin: pin,
        salt: header.salt,
        memoryKiB: header.argon2MemoryKiB ?? argon2MemoryKiB,
        iterations: header.argon2Iterations ?? argon2Iterations,
        parallelism: header.argon2Parallelism ?? argon2Parallelism,
      );
    case backupKdfPbkdf2Sha256:
      return Future.value(
        _derivePbkdf2BackupKey(
          pin: pin,
          salt: header.salt,
          iterations: header.pbkdf2Iterations ?? legacyPbkdf2Iterations,
        ),
      );
    default:
      throw const BackupFormatException(
        'Unsupported backup key derivation method.',
      );
  }
}

String? safeRestorePath({
  required String restoreRootPath,
  required String archiveEntryName,
}) {
  final normalizedName =
      archiveEntryName.replaceAll(String.fromCharCode(92), '/').trim();
  if (normalizedName.isEmpty ||
      normalizedName.startsWith('/') ||
      RegExp(r'^[A-Za-z]:').hasMatch(normalizedName) ||
      normalizedName.contains('\u0000')) {
    return null;
  }

  final segments = p.url.split(normalizedName);
  if (segments.any(
    (segment) => segment == '..' || segment == '.' || segment.contains(':'),
  )) {
    return null;
  }

  final root = p.normalize(Directory(restoreRootPath).absolute.path);
  final destination = p.normalize(p.joinAll([root, ...segments]));
  if (!p.isWithin(root, destination) && root != destination) return null;
  final relative = p.relative(destination, from: root);
  final relativeSegments = p.split(relative);
  if (p.isAbsolute(relative) ||
      relativeSegments.isEmpty ||
      relativeSegments.first == '..') {
    return null;
  }
  return destination;
}

String defaultOutputDirectory(String backupPath) {
  final timestamp =
      DateTime.now().toIso8601String().replaceAll(':', '').replaceAll('.', '-');
  final baseName = p.basenameWithoutExtension(backupPath);
  return p.join(
    p.dirname(backupPath),
    'AyuVault_Restore_${baseName}_$timestamp',
  );
}

String formatBytes(int bytes) {
  const kb = 1024;
  const mb = 1024 * 1024;
  if (bytes >= mb) return '${(bytes / mb).toStringAsFixed(1)} MB';
  if (bytes >= kb) return '${(bytes / kb).toStringAsFixed(1)} KB';
  return '$bytes bytes';
}

Future<BackupHeader> _readBackupHeader(File file) async {
  final input = await file.open();
  try {
    final magic = await input.read(backupFormatMagic.length);
    if (utf8.decode(magic, allowMalformed: true) == backupFormatMagic) {
      return _readV2BackupHeader(file);
    }
  } finally {
    await input.close();
  }

  return _readLegacyBackupHeader(file);
}

Future<BackupHeader> _readLegacyBackupHeader(File file) async {
  final input = await file.open();
  try {
    final legacyHeader = await input.read(saltLengthBytes + ivLengthBytes);
    if (legacyHeader.length != saltLengthBytes + ivLengthBytes) {
      throw const BackupFormatException(
          'Backup file is corrupted or too small.');
    }
    final salt = legacyHeader.sublist(0, saltLengthBytes);
    final iv = legacyHeader.sublist(saltLengthBytes);
    return BackupHeader(
      formatVersion: 1,
      kdfId: backupKdfPbkdf2Sha256,
      salt: Uint8List.fromList(salt),
      iv: Uint8List.fromList(iv),
      encryptedOffset: saltLengthBytes + ivLengthBytes,
      aad: Uint8List(0),
      pbkdf2Iterations: legacyPbkdf2Iterations,
    );
  } finally {
    await input.close();
  }
}

Future<BackupHeader> _readV2BackupHeader(File file) async {
  final input = await file.open();
  try {
    var offset = backupFormatMagic.length;
    await input.setPosition(offset);
    final versionBytes = await input.read(1);
    if (versionBytes.length != 1) {
      throw const BackupFormatException('Backup header is corrupted.');
    }
    offset += 1;
    final version = versionBytes.single;
    if (version > backupFormatVersion) {
      throw const BackupFormatException(
        'This backup was created by a newer version of AyuVault.',
      );
    }
    if (version != backupFormatVersion) {
      throw const BackupFormatException('Unsupported backup format version.');
    }

    final lengthBytes = await input.read(headerLengthBytes);
    if (lengthBytes.length != headerLengthBytes) {
      throw const BackupFormatException('Backup header is corrupted.');
    }
    offset += headerLengthBytes;
    final checksum = await input.read(headerChecksumBytes);
    if (checksum.length != headerChecksumBytes) {
      throw const BackupFormatException('Backup header is corrupted.');
    }
    offset += headerChecksumBytes;

    final headerLength = _readUint32(Uint8List.fromList(lengthBytes));
    if (headerLength <= 0 || headerLength > maxHeaderBytes) {
      throw const BackupFormatException('Backup header is corrupted.');
    }
    final headerBytes = await input.read(headerLength);
    if (headerBytes.length != headerLength) {
      throw const BackupFormatException('Backup header is corrupted.');
    }

    final calculatedChecksum = crypto.sha256.convert(headerBytes).bytes;
    if (!_constantTimeBytesEqual(checksum, calculatedChecksum)) {
      throw const BackupFormatException('Backup header checksum failed.');
    }

    final decoded =
        jsonDecode(utf8.decode(headerBytes)) as Map<String, dynamic>;
    final headerVersion = decoded['version'] as int?;
    final format = decoded['format'] as String?;
    if (format != 'avault' || headerVersion != version) {
      throw const BackupFormatException('Backup header is invalid.');
    }

    final kdf = decoded['kdf'] as Map<String, dynamic>?;
    final cipher = decoded['cipher'] as Map<String, dynamic>?;
    if (kdf == null || cipher == null) {
      throw const BackupFormatException('Backup header is incomplete.');
    }
    if (cipher['id'] != backupCipherAes256Gcm) {
      throw const BackupFormatException('Unsupported backup cipher.');
    }

    final kdfId = kdf['id'] as String?;
    final saltText = kdf['salt'] as String?;
    final nonceText = cipher['nonce'] as String?;
    if (kdfId == null || saltText == null || nonceText == null) {
      throw const BackupFormatException('Backup header is incomplete.');
    }

    late final Uint8List salt;
    late final Uint8List iv;
    try {
      salt = Uint8List.fromList(base64Decode(saltText));
      iv = Uint8List.fromList(base64Decode(nonceText));
    } catch (_) {
      throw const BackupFormatException('Backup header is corrupted.');
    }
    if (salt.length != saltLengthBytes || iv.length != ivLengthBytes) {
      throw const BackupFormatException('Backup header is invalid.');
    }

    final argonMemory = kdf['memory_kib'] as int?;
    final argonIterations = kdf['iterations'] as int?;
    final argonParallelism = kdf['parallelism'] as int?;
    final pbkdf2HeaderIterations = kdf['iterations'] as int?;
    _validateKdfParameters(
      kdfId: kdfId,
      argonMemoryKiB: argonMemory,
      argonIterations: argonIterations,
      argonParallelism: argonParallelism,
      pbkdf2Iterations: pbkdf2HeaderIterations,
    );

    final prefix = Uint8List.fromList([
      ...utf8.encode(backupFormatMagic),
      version,
      ...lengthBytes,
      ...checksum,
      ...headerBytes,
    ]);
    return BackupHeader(
      formatVersion: version,
      kdfId: kdfId,
      salt: salt,
      iv: iv,
      encryptedOffset: prefix.length,
      aad: prefix,
      argon2MemoryKiB: argonMemory,
      argon2Iterations: argonIterations,
      argon2Parallelism: argonParallelism,
      pbkdf2Iterations: pbkdf2HeaderIterations,
    );
  } on FormatException {
    throw const BackupFormatException('Backup header is not valid JSON.');
  } on TypeError {
    throw const BackupFormatException(
        'Backup header has an unsupported format.');
  } finally {
    await input.close();
  }
}

void _validateKdfParameters({
  required String kdfId,
  required int? argonMemoryKiB,
  required int? argonIterations,
  required int? argonParallelism,
  required int? pbkdf2Iterations,
}) {
  switch (kdfId) {
    case backupKdfArgon2id:
      if (argonMemoryKiB == null ||
          argonIterations == null ||
          argonParallelism == null ||
          argonMemoryKiB < 7 * 1024 ||
          argonMemoryKiB > argon2MemoryKiB ||
          argonIterations < 1 ||
          argonIterations > 5 ||
          argonParallelism < 1 ||
          argonParallelism > 4) {
        throw const BackupFormatException(
          'Unsupported backup key parameters.',
        );
      }
    case backupKdfPbkdf2Sha256:
      if (pbkdf2Iterations == null ||
          pbkdf2Iterations < legacyPbkdf2Iterations ||
          pbkdf2Iterations > 2000000) {
        throw const BackupFormatException(
          'Unsupported backup key parameters.',
        );
      }
    default:
      throw const BackupFormatException(
        'Unsupported backup key derivation method.',
      );
  }
}

bool _constantTimeBytesEqual(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var difference = 0;
  for (var i = 0; i < a.length; i++) {
    difference |= a[i] ^ b[i];
  }
  return difference == 0;
}

Uint8List _writeUint32(int value) {
  final data = ByteData(headerLengthBytes)..setUint32(0, value);
  return data.buffer.asUint8List();
}

int _readUint32(Uint8List bytes) {
  if (bytes.length != headerLengthBytes) {
    throw const BackupFormatException('Backup header is corrupted.');
  }
  return ByteData.sublistView(bytes).getUint32(0);
}

Uint8List buildCurrentBackupHeaderBytes({
  required Uint8List salt,
  required Uint8List iv,
}) {
  final header = <String, dynamic>{
    'format': 'avault',
    'version': backupFormatVersion,
    'kdf': <String, dynamic>{
      'id': backupKdfArgon2id,
      'memory_kib': argon2MemoryKiB,
      'iterations': argon2Iterations,
      'parallelism': argon2Parallelism,
      'salt': base64Encode(salt),
      'key_length': keyLengthBytes,
    },
    'cipher': <String, dynamic>{
      'id': backupCipherAes256Gcm,
      'nonce': base64Encode(iv),
      'tag_bits': 128,
    },
    'payload': <String, dynamic>{
      'encoding': 'zip',
    },
  };
  final headerBytes = Uint8List.fromList(utf8.encode(jsonEncode(header)));
  final checksum = crypto.sha256.convert(headerBytes).bytes;
  return Uint8List.fromList([
    ...utf8.encode(backupFormatMagic),
    backupFormatVersion,
    ..._writeUint32(headerBytes.length),
    ...checksum,
    ...headerBytes,
  ]);
}

Future<void> _decryptFileAesGcm({
  required File input,
  required File output,
  required Uint8List key,
  required Uint8List iv,
  required int encryptedOffset,
  required Uint8List aad,
  required int encryptedLength,
  required void Function(double progress) onProgress,
}) async {
  final cipher = GCMBlockCipher(AESEngine())
    ..init(false, AEADParameters(KeyParameter(key), 128, iv, aad));
  final source = await input.open();
  final sink = await output.open(mode: FileMode.write);
  var processed = 0;
  final ciphertextLength = encryptedLength - encryptedOffset;
  try {
    await source.setPosition(encryptedOffset);
    while (true) {
      final chunk = await source.read(ioChunkBytes);
      if (chunk.isEmpty) break;
      processed += chunk.length;
      final out = Uint8List(chunk.length);
      final length = cipher.processBytes(
        Uint8List.fromList(chunk),
        0,
        chunk.length,
        out,
        0,
      );
      if (length > 0) {
        await sink.writeFrom(out, 0, length);
      }
      if (ciphertextLength > 0) {
        onProgress((processed / ciphertextLength).clamp(0, 0.95).toDouble());
      }
    }
    final finalOut = Uint8List(gcmTagBytes);
    final finalLength = cipher.doFinal(finalOut, 0);
    if (finalLength > 0) {
      await sink.writeFrom(finalOut, 0, finalLength);
    }
    onProgress(1);
  } on InvalidCipherTextException {
    throw const WrongPinOrDamagedBackupException();
  } finally {
    await source.close();
    await sink.close();
  }
}

Future<Archive> _decodeArchive(File zipFile) async {
  try {
    final archive = ZipDecoder().decodeBytes(await zipFile.readAsBytes());
    if (archive.isEmpty) {
      throw const BackupFormatException(
          'Backup archive is empty or corrupted.');
    }
    return archive;
  } on ArchiveException catch (error) {
    throw BackupFormatException('Backup archive could not be read: $error');
  }
}

void _validateArchive(Archive archive) {
  var restoredBytes = 0;
  for (final entry in archive.files) {
    if (!entry.isFile) continue;
    _validateRestoreEntry(entryName: entry.name, size: entry.size);
    restoredBytes += entry.size;
    if (restoredBytes > maxBackupPlaintextBytes) {
      throw BackupFormatException(
        'Backup restore is too large. Maximum supported restored size is '
        '${formatBytes(maxBackupPlaintextBytes)}.',
      );
    }
    final restoreName = switch (entry.name) {
      backupArchiveDbFileName ||
      legacyBackupArchiveDbFileName =>
        restoredDbFileName,
      _ => entry.name,
    };
    if (safeRestorePath(restoreRootPath: '.', archiveEntryName: restoreName) ==
        null) {
      throw BackupFormatException('Unsafe backup entry path: ${entry.name}');
    }
  }
}

void _validateRestoreEntry({required String entryName, required int size}) {
  if (size > maxBackupSourceFileBytes) {
    throw BackupFormatException(
      'Backup entry "$entryName" is too large. Maximum supported restore '
      'entry size is ${formatBytes(maxBackupSourceFileBytes)}.',
    );
  }
}

BackupSummary _readSummary(Archive archive) {
  final manifestEntry = archive.findFile('manifest.json');
  if (manifestEntry == null) {
    return const BackupSummary();
  }
  _validateRestoreEntry(
    entryName: manifestEntry.name,
    size: manifestEntry.size,
  );
  try {
    final bytes = manifestEntry.readBytes() ?? const <int>[];
    final manifest = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    return BackupSummary(
      appVersion: manifest['version'] as String?,
      backupDate: DateTime.tryParse(manifest['created_at'] as String? ?? ''),
      timezoneOffset: manifest['created_timezone_offset'] as String?,
      profileCount: manifest['profile_count'] as int?,
      documentCount: manifest['document_count'] as int?,
      profileNames: (manifest['profile_names'] as List<dynamic>?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const [],
      documentIds: (manifest['document_ids'] as List<dynamic>?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const [],
    );
  } on FormatException {
    throw const BackupFormatException('Backup manifest is not valid JSON.');
  } on TypeError {
    throw const BackupFormatException(
        'Backup manifest has an unsupported format.');
  }
}

Future<void> _deleteIfExists(File file) async {
  if (file.existsSync()) {
    await file.delete();
  }
  await _deleteDirectoryIfEmpty(file.parent);
}

Future<void> _deleteDirectoryIfEmpty(Directory directory) async {
  if (!directory.existsSync()) return;
  if (directory.listSync().isEmpty) {
    await directory.delete();
  }
}

class BackupHeader {
  const BackupHeader({
    required this.formatVersion,
    required this.kdfId,
    required this.salt,
    required this.iv,
    required this.encryptedOffset,
    required this.aad,
    this.argon2MemoryKiB,
    this.argon2Iterations,
    this.argon2Parallelism,
    this.pbkdf2Iterations,
  });

  final int formatVersion;
  final String kdfId;
  final Uint8List salt;
  final Uint8List iv;
  final int encryptedOffset;
  final Uint8List aad;
  final int? argon2MemoryKiB;
  final int? argon2Iterations;
  final int? argon2Parallelism;
  final int? pbkdf2Iterations;
}

class RestoreProgress {
  const RestoreProgress(
    this.message,
    this.value, {
    this.currentFile,
    this.completedFiles,
    this.totalFiles,
  });

  final String message;
  final double value;
  final String? currentFile;
  final int? completedFiles;
  final int? totalFiles;
}

class BackupSummary {
  const BackupSummary({
    this.appVersion,
    this.backupDate,
    this.timezoneOffset,
    this.profileCount,
    this.documentCount,
    this.profileNames = const [],
    this.documentIds = const [],
  });

  final String? appVersion;
  final DateTime? backupDate;
  final String? timezoneOffset;
  final int? profileCount;
  final int? documentCount;
  final List<String> profileNames;
  final List<String> documentIds;
}

class ExtractResult {
  const ExtractResult({
    required this.outputDirectory,
    required this.extractedFiles,
    required this.extractedBytes,
    required this.summary,
  });

  final String outputDirectory;
  final int extractedFiles;
  final int extractedBytes;
  final BackupSummary summary;
}

class BackupFormatException implements Exception {
  const BackupFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}

class WrongPinOrDamagedBackupException implements Exception {
  const WrongPinOrDamagedBackupException();

  @override
  String toString() =>
      'The backup could not be decrypted. The PIN may be incorrect, or the '
      'backup file may be damaged.';
}
