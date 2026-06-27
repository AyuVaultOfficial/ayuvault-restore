import 'dart:async';
import 'dart:io';

import 'package:args/args.dart';
import 'package:ayuvault_restore/ayuvault_restore.dart';

typedef LineReader = String? Function();
typedef PinReader = String Function();

class _RunContext {
  _RunContext({
    required this.strings,
    required this.asciiOnly,
  });

  AppStrings strings;
  final bool asciiOnly;

  String text(String value) => asciiOnly ? _toAscii(value) : value;
}

class _LanguageParseResult {
  const _LanguageParseResult({
    required this.arguments,
    required this.strings,
    required this.asciiOnly,
  });

  final List<String> arguments;
  final AppStrings strings;
  final bool asciiOnly;
}

Future<void> main(List<String> arguments) async {
  final exitCode = await runAyuVaultRestore(arguments);
  if (exitCode != 0) {
    exit(exitCode);
  }
}

Future<int> runAyuVaultRestore(
  List<String> arguments, {
  LineReader? readLine,
  PinReader? readPin,
  bool exitAfterOneInteractiveAction = false,
}) async {
  final parsedLanguage = _parseLanguage(arguments);
  final context = _RunContext(
    strings: parsedLanguage.strings,
    asciiOnly: parsedLanguage.asciiOnly,
  );
  final args = parsedLanguage.arguments;

  if (_containsSensitiveArgument(args)) {
    _writeError(context, context.strings.sensitiveArgBlocked);
    return 64;
  }

  if (args.isEmpty) {
    return _interactive(
      context: context,
      readLine: readLine ?? stdin.readLineSync,
      readPin: readPin ?? (() => _promptForPin(context)),
      exitAfterOneAction: exitAfterOneInteractiveAction,
    );
  }

  if (args.first == 'help' || args.first == '--help') {
    _writeLine(context, context.strings.about.trimRight());
    _writeLine(context, '');
    _writeLine(context, context.strings.usage.trimRight());
    return 0;
  }

  final command = args.first;
  final rest = args.skip(1).toList(growable: false);

  switch (command) {
    case 'about':
      _writeLine(context, context.strings.about.trimRight());
      return 0;
    case 'privacy':
      _writeLine(context, context.strings.privacy.trimRight());
      return 0;
    case 'terms':
      _writeLine(context, context.strings.terms.trimRight());
      return 0;
    case 'verify':
      return _verify(
        rest,
        context: context,
        readPin: readPin ?? (() => _promptForPin(context)),
      );
    case 'extract':
      return _extract(
        rest,
        context: context,
        readPin: readPin ?? (() => _promptForPin(context)),
      );
    default:
      _writeError(context, 'Unknown command: $command');
      _writeError(context, '');
      _writeError(context, context.strings.usage.trimRight());
      return 64;
  }
}

_LanguageParseResult _parseLanguage(List<String> arguments) {
  final fallback = detectLanguageCode(Platform.environment);
  var selected = fallback;
  var asciiOnly = _envFlagEnabled('AYUVAULT_ASCII');
  final remaining = <String>[];

  for (var i = 0; i < arguments.length; i++) {
    final arg = arguments[i];
    if (arg == '--ascii') {
      asciiOnly = true;
      continue;
    }
    if (arg == '--no-ascii') {
      asciiOnly = false;
      continue;
    }
    if (arg == '--lang' || arg == '--language') {
      if (i + 1 < arguments.length) {
        selected = arguments[++i];
      }
      continue;
    }
    if (arg.startsWith('--lang=') || arg.startsWith('--language=')) {
      selected = arg.substring(arg.indexOf('=') + 1);
      continue;
    }
    remaining.add(arg);
  }

  return _LanguageParseResult(
    arguments: remaining,
    strings: stringsForCode(selected),
    asciiOnly: asciiOnly,
  );
}

bool _envFlagEnabled(String name) {
  final value = Platform.environment[name]?.trim().toLowerCase();
  return value == '1' || value == 'true' || value == 'yes';
}

Future<int> _interactive({
  required _RunContext context,
  required LineReader readLine,
  required PinReader readPin,
  required bool exitAfterOneAction,
}) async {
  while (true) {
    _printInteractiveMenu(context);
    final choice = (readLine() ?? '').trim();
    stdout.writeln('');

    switch (choice) {
      case '1':
        final result = await _interactiveVerify(context, readLine, readPin);
        if (exitAfterOneAction) return result;
        break;
      case '2':
        final result = await _interactiveExtract(context, readLine, readPin);
        if (exitAfterOneAction) return result;
        break;
      case '3':
        _writeLine(context, context.strings.about.trimRight());
        if (exitAfterOneAction) return 0;
        break;
      case '4':
        _writeLine(context, context.strings.privacy.trimRight());
        if (exitAfterOneAction) return 0;
        break;
      case '5':
        _writeLine(context, context.strings.terms.trimRight());
        if (exitAfterOneAction) return 0;
        break;
      case '6':
        _changeLanguage(context, readLine);
        if (exitAfterOneAction) return 0;
        break;
      case '7':
      case 'q':
      case 'Q':
      case 'exit':
        _writeLine(context, context.strings.goodbye);
        return 0;
      default:
        _writeLine(context, context.strings.pleaseChoose);
        if (exitAfterOneAction) return 64;
    }

    stdout.writeln('');
  }
}

void _printInteractiveMenu(_RunContext context) {
  final strings = context.strings;
  _writeLine(context, appName);
  _writeLine(context, strings.privateOfflineRecovery);
  _writeLine(context, '');
  _writeLine(context, strings.localReassurance);
  _writeLine(context, strings.commandsRemainEnglish);
  _writeLine(context, '');
  _writeLine(context, strings.whatWouldYouLike);
  _writeLine(context, '');
  _writeLine(context, '  1. ${strings.menuVerify}');
  _writeLine(context, '  2. ${strings.menuExtract}');
  _writeLine(context, '  3. ${strings.menuAbout}');
  _writeLine(context, '  4. ${strings.menuPrivacy}');
  _writeLine(context, '  5. ${strings.menuTerms}');
  _writeLine(context, '  6. ${strings.menuChangeLanguage}');
  _writeLine(context, '  7. ${strings.menuExit}');
  _writeLine(context, '');
  _write(context, strings.chooseOption);
}

void _changeLanguage(_RunContext context, LineReader readLine) {
  _writeLine(context, context.strings.selectLanguage);
  _write(context, context.strings.chooseOption);
  final choice = (readLine() ?? '').trim().toLowerCase();
  final code = switch (choice) {
    '1' || 'en' || 'english' => 'en',
    '2' || 'fr' || 'french' || 'francais' || 'français' => 'fr',
    '3' || 'es' || 'spanish' || 'espanol' || 'español' => 'es',
    '4' || 'hi' || 'hindi' || 'हिन्दी' || 'हिंदी' => 'hi',
    '5' || 'ta' || 'tamil' || 'தமிழ்' => 'ta',
    '6' || 'bn' || 'bengali' || 'bangla' || 'বাংলা' => 'bn',
    '7' || 'mr' || 'marathi' || 'मराठी' => 'mr',
    '8' || 'gu' || 'gujarati' || 'ગુજરાતી' => 'gu',
    _ => null,
  };
  if (code == null) {
    _writeLine(context, context.strings.unsupportedLanguage(choice));
    return;
  }
  context.strings = stringsForCode(code);
  _writeLine(
    context,
    context.strings.languageChangedTo(context.strings.languageName),
  );
}

Future<int> _interactiveVerify(
  _RunContext context,
  LineReader readLine,
  PinReader readPin,
) async {
  _write(context, context.strings.enterBackupPath);
  final backupPath = (readLine() ?? '').trim();
  if (backupPath.isEmpty) {
    _writeError(context, context.strings.backupPathRequired);
    return 64;
  }
  return _runVerify(
    backupPath: backupPath,
    context: context,
    readPin: readPin,
  );
}

Future<int> _interactiveExtract(
  _RunContext context,
  LineReader readLine,
  PinReader readPin,
) async {
  _write(context, context.strings.enterBackupPath);
  final backupPath = (readLine() ?? '').trim();
  if (backupPath.isEmpty) {
    _writeError(context, context.strings.backupPathRequired);
    return 64;
  }

  _write(context, context.strings.enterOutputFolder);
  final outputInput = (readLine() ?? '').trim();
  final outputDirectory =
      outputInput.isEmpty ? defaultOutputDirectory(backupPath) : outputInput;

  return _runExtract(
    backupPath: backupPath,
    outputDirectory: outputDirectory,
    context: context,
    readPin: readPin,
  );
}

Future<int> _verify(
  List<String> arguments, {
  required _RunContext context,
  required PinReader readPin,
}) async {
  final parser = ArgParser()..addFlag('help', abbr: 'h', negatable: false);
  late final ArgResults results;
  try {
    results = parser.parse(arguments);
  } on FormatException catch (error) {
    _writeError(context, error.message);
    return 64;
  }
  if (results['help'] as bool || results.rest.length != 1) {
    _writeLine(context, context.strings.usageVerify);
    return results.rest.length == 1 ? 0 : 64;
  }

  return _runVerify(
    backupPath: results.rest.single,
    context: context,
    readPin: readPin,
  );
}

Future<int> _runVerify({
  required String backupPath,
  required _RunContext context,
  required PinReader readPin,
}) async {
  _printHeader(context);
  _writeLine(context, '${context.strings.backupFile}: $backupPath');
  try {
    validateBackupInputPath(backupPath);
  } on Exception catch (error) {
    _writeError(context, '');
    _writeError(
      context,
      '${context.strings.result}: ${context.strings.backupCouldNotBeVerified}',
    );
    _writeError(context, _friendlyError(error));
    return 65;
  }
  final pin = readPin();

  try {
    final summary = await const AyuVaultBackupTool().verify(
      backupPath: backupPath,
      pin: pin,
      onProgress: (progress) => _printProgress(progress, context),
    );
    _writeLine(context, '');
    _writeLine(
      context,
      '${context.strings.result}: ${context.strings.backupValid}',
    );
    _writeLine(context, context.strings.noFilesExtracted);
    _printSummary(summary, context);
    return 0;
  } on Exception catch (error) {
    _writeError(context, '');
    _writeError(
      context,
      '${context.strings.result}: ${context.strings.backupCouldNotBeVerified}',
    );
    _writeError(context, _friendlyError(error));
    return 65;
  }
}

Future<int> _extract(
  List<String> arguments, {
  required _RunContext context,
  required PinReader readPin,
}) async {
  final parser = ArgParser()
    ..addOption('out', abbr: 'o', help: 'Output folder for restored files.')
    ..addFlag('help', abbr: 'h', negatable: false);
  late final ArgResults results;
  try {
    results = parser.parse(arguments);
  } on FormatException catch (error) {
    _writeError(context, error.message);
    return 64;
  }
  if (results['help'] as bool || results.rest.length != 1) {
    _writeLine(context, context.strings.usageExtract);
    return results.rest.length == 1 ? 0 : 64;
  }

  final backupPath = results.rest.single;
  final outputDirectory =
      (results['out'] as String?) ?? defaultOutputDirectory(backupPath);

  return _runExtract(
    backupPath: backupPath,
    outputDirectory: outputDirectory,
    context: context,
    readPin: readPin,
  );
}

Future<int> _runExtract({
  required String backupPath,
  required String outputDirectory,
  required _RunContext context,
  required PinReader readPin,
}) async {
  _printHeader(context);
  _writeLine(context, '${context.strings.backupFile}: $backupPath');
  _writeLine(context, '${context.strings.outputFolder}: $outputDirectory');
  try {
    validateBackupInputPath(backupPath);
    validateRestoreOutputDirectory(outputDirectory);
  } on Exception catch (error) {
    _writeError(context, '');
    _writeError(context, context.strings.restoreFailed);
    _writeError(context, _friendlyError(error));
    return 65;
  }
  final pin = readPin();

  try {
    final result = await const AyuVaultBackupTool().extract(
      backupPath: backupPath,
      pin: pin,
      outputDirectory: outputDirectory,
      onProgress: (progress) => _printProgress(progress, context),
    );
    _writeLine(context, '');
    _writeLine(context, context.strings.restoreComplete);
    _writeLine(
      context,
      '${context.strings.outputFolder}: ${result.outputDirectory}',
    );
    _writeLine(
      context,
      '${context.strings.extracted}: ${result.extractedFiles} file(s), '
      '${formatBytes(result.extractedBytes)}',
    );
    _printSummary(result.summary, context);
    return 0;
  } on Exception catch (error) {
    _writeError(context, '');
    _writeError(context, context.strings.restoreFailed);
    _writeError(context, _friendlyError(error));
    return 65;
  }
}

String _promptForPin(_RunContext context) {
  _write(context, context.strings.enterPin);
  final canHideInput = stdin.hasTerminal;
  final previousEchoMode = canHideInput ? stdin.echoMode : true;
  if (canHideInput) {
    stdin.echoMode = false;
  }
  try {
    final pin = stdin.readLineSync() ?? '';
    stdout.writeln('');
    return pin.trim();
  } finally {
    if (canHideInput) {
      stdin.echoMode = previousEchoMode;
    }
  }
}

void _printHeader(_RunContext context) {
  _writeLine(context, appName);
  _writeLine(context, context.strings.privateOfflineRecovery);
  _writeLine(context, '');
}

void _printProgress(RestoreProgress progress, _RunContext context) {
  final message = context.text(
    _localizedProgressMessage(progress, context.strings),
  );
  final percent = (progress.value.clamp(0, 1) * 100).round();
  final fileCounts =
      progress.completedFiles != null && progress.totalFiles != null
          ? ' ${progress.completedFiles}/${progress.totalFiles}'
          : '';
  final bar = _progressBar(progress.value);
  stdout.write('\r$bar $percent%$fileCounts $message');
  if (progress.value >= 1) {
    stdout.writeln('');
  }
}

String _localizedProgressMessage(RestoreProgress progress, AppStrings strings) {
  if (progress.message == 'Reading backup header') {
    return strings.readingBackupHeader;
  }
  if (progress.message == 'Deriving backup key') {
    return strings.derivingBackupKey;
  }
  if (progress.message == 'Decrypting backup') {
    return strings.decryptingBackup;
  }
  if (progress.message == 'Reading archive') {
    return strings.readingArchive;
  }
  if (progress.message == 'Verified') {
    return strings.verified;
  }
  if (progress.message == 'Complete') {
    return strings.restoreComplete;
  }
  if (progress.currentFile != null) {
    return strings.extractingFile(progress.currentFile!);
  }
  return progress.message;
}

String _progressBar(double value) {
  const width = 20;
  final filled = (value.clamp(0, 1) * width).round();
  return '[${'#' * filled}${'-' * (width - filled)}]';
}

void _printSummary(BackupSummary summary, _RunContext context) {
  final strings = context.strings;
  if (summary.appVersion == null &&
      summary.backupDate == null &&
      summary.profileCount == null &&
      summary.documentCount == null) {
    return;
  }
  _writeLine(context, '');
  _writeLine(context, strings.backupInfo);
  if (summary.appVersion != null) {
    _writeLine(context, '  ${strings.version}: ${summary.appVersion}');
  }
  if (summary.backupDate != null) {
    _writeLine(
        context, '  ${strings.created}: ${summary.backupDate!.toLocal()}');
  }
  if (summary.profileCount != null) {
    _writeLine(context, '  ${strings.profiles}: ${summary.profileCount}');
  }
  if (summary.profileNames.isNotEmpty) {
    _writeLine(
      context,
      '  ${strings.profileNames}: ${summary.profileNames.join(', ')}',
    );
  }
  if (summary.documentCount != null) {
    _writeLine(context, '  ${strings.documents}: ${summary.documentCount}');
  }
}

String _friendlyError(Object error) {
  if (error is WrongPinOrDamagedBackupException) {
    return error.toString();
  }
  if (error is BackupFormatException) {
    return error.message;
  }
  return 'Unexpected error: $error';
}

void _write(_RunContext context, String message) {
  stdout.write(context.text(message));
}

void _writeLine(_RunContext context, String message) {
  stdout.writeln(context.text(message));
}

void _writeError(_RunContext context, String message) {
  stderr.writeln(_red(context.text(message)));
}

String _red(String message) {
  if (!_shouldUseColor()) return message;
  return '\x1B[31m$message\x1B[0m';
}

bool _shouldUseColor() {
  final noColor = Platform.environment.containsKey('NO_COLOR');
  final term = Platform.environment['TERM']?.toLowerCase();
  return stderr.hasTerminal && !noColor && term != 'dumb';
}

String _toAscii(String value) {
  const replacements = {
    'À': 'A',
    'Á': 'A',
    'Â': 'A',
    'Ã': 'A',
    'Ä': 'A',
    'Å': 'A',
    'Ç': 'C',
    'È': 'E',
    'É': 'E',
    'Ê': 'E',
    'Ë': 'E',
    'Ì': 'I',
    'Í': 'I',
    'Î': 'I',
    'Ï': 'I',
    'Ñ': 'N',
    'Ò': 'O',
    'Ó': 'O',
    'Ô': 'O',
    'Õ': 'O',
    'Ö': 'O',
    'Ù': 'U',
    'Ú': 'U',
    'Û': 'U',
    'Ü': 'U',
    'Ý': 'Y',
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'å': 'a',
    'ç': 'c',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ñ': 'n',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ý': 'y',
    'ÿ': 'y',
    '’': "'",
    '‘': "'",
    '“': '"',
    '”': '"',
  };
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(replacements[char] ?? char);
  }
  return buffer.toString();
}

bool _containsSensitiveArgument(List<String> arguments) {
  const blocked = {
    '--pin',
    '-p',
    '--password',
    '--pass',
    '--passphrase',
    '--backup-pin',
  };
  for (final arg in arguments) {
    final lower = arg.toLowerCase();
    if (blocked.contains(lower)) return true;
    if (blocked.any((blockedArg) => lower.startsWith('$blockedArg='))) {
      return true;
    }
  }
  return false;
}
