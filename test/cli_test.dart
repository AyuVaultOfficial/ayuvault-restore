import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:ayuvault_restore/ayuvault_restore.dart';
import 'package:pointycastle/export.dart';
import 'package:test/test.dart';

import '../bin/ayuvault_restore.dart';

void main() {
  test('rejects backup PINs passed as command-line arguments', () async {
    expect(
      await runAyuVaultRestore(['verify', 'backup.avault', '--pin', '123456']),
      64,
    );
    expect(
      await runAyuVaultRestore(
          ['extract', 'backup.avault', '--password=123456']),
      64,
    );
  });

  test('prints informational commands without prompting', () async {
    expect(await runAyuVaultRestore(['about']), 0);
    expect(await runAyuVaultRestore(['privacy']), 0);
    expect(await runAyuVaultRestore(['terms']), 0);
    expect(await runAyuVaultRestore(['--lang', 'es', 'about']), 0);
    expect(await runAyuVaultRestore(['about', '--lang=fr']), 0);
    expect(await runAyuVaultRestore(['--lang=fr', '--ascii', 'about']), 0);
    expect(await runAyuVaultRestore(['--lang=bn', 'about']), 0);
    expect(await runAyuVaultRestore(['--lang=mr', 'privacy']), 0);
    expect(await runAyuVaultRestore(['--lang=gu', 'terms']), 0);
  });

  test('no arguments starts interactive menu', () async {
    final input = _FakeInput(['3']);

    expect(
      await runAyuVaultRestore(
        const [],
        readLine: input.readLine,
        readPin: () => fail('about should not ask for a PIN'),
        exitAfterOneInteractiveAction: true,
      ),
      0,
    );
  });

  test('interactive language menu can change language', () async {
    final input = _FakeInput(['6', '3']);

    expect(
      await runAyuVaultRestore(
        const [],
        readLine: input.readLine,
        readPin: () => fail('language change should not ask for a PIN'),
        exitAfterOneInteractiveAction: true,
      ),
      0,
    );
  });

  test('invalid command file selection fails before PIN prompt', () async {
    final temp = await Directory.systemTemp.createTemp('ayuvault_cli_test_');
    addTearDown(() async {
      if (temp.existsSync()) {
        await temp.delete(recursive: true);
      }
    });

    final invalidFile = File('${temp.path}/sample.txt')
      ..writeAsStringSync('not a backup');

    expect(
      await runAyuVaultRestore(
        ['verify', invalidFile.path],
        readPin: () => fail('invalid backup should fail before PIN prompt'),
      ),
      65,
    );
    expect(
      await runAyuVaultRestore(
        ['extract', invalidFile.path, '--out', '${temp.path}/restore'],
        readPin: () => fail('invalid backup should fail before PIN prompt'),
      ),
      65,
    );
  });

  test('interactive verify accepts prompted values', () async {
    final temp = await Directory.systemTemp.createTemp('ayuvault_cli_test_');
    addTearDown(() async {
      if (temp.existsSync()) {
        await temp.delete(recursive: true);
      }
    });

    final backup = File('${temp.path}/sample.avault');
    await _writeEncryptedBackup(backup, pin: '123456');
    final input = _FakeInput(['1', backup.path]);

    expect(
      await runAyuVaultRestore(
        const [],
        readLine: input.readLine,
        readPin: () => '123456',
        exitAfterOneInteractiveAction: true,
      ),
      0,
    );
  });

  test('interactive extract uses default output when folder is empty',
      () async {
    final temp = await Directory.systemTemp.createTemp('ayuvault_cli_test_');
    addTearDown(() async {
      if (temp.existsSync()) {
        await temp.delete(recursive: true);
      }
    });

    final backup = File('${temp.path}/sample.avault');
    await _writeEncryptedBackup(backup, pin: '123456');
    final input = _FakeInput(['2', backup.path, '']);

    expect(
      await runAyuVaultRestore(
        const [],
        readLine: input.readLine,
        readPin: () => '123456',
        exitAfterOneInteractiveAction: true,
      ),
      0,
    );
    expect(
      Directory(temp.path)
          .listSync()
          .whereType<Directory>()
          .any((dir) => dir.path.contains('AyuVault_Restore_sample_')),
      isTrue,
    );
  });
}

class _FakeInput {
  _FakeInput(this._lines);

  final List<String> _lines;
  var _index = 0;

  String? readLine() => _index < _lines.length ? _lines[_index++] : null;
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
