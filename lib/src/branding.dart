const appName = 'AyuVault Restore';
const appVersion = '1.0.0';
const supportedBackupFormat = '.avault v2; legacy v1 readable';

const supportedLanguageCodes = ['en', 'fr', 'es', 'hi', 'ta', 'bn', 'mr', 'gu'];

class AppStrings {
  const AppStrings(this.code, this._values);

  final String code;
  final Map<String, String> _values;

  String get about => _values['about']!;
  String get backupCouldNotBeVerified => _values['backupCouldNotBeVerified']!;
  String get backupFile => _values['backupFile']!;
  String get backupFormatsSupported => _values['backupFormatsSupported']!;
  String get backupInfo => _values['backupInfo']!;
  String get backupPathRequired => _values['backupPathRequired']!;
  String get backupValid => _values['backupValid']!;
  String get chooseOption => _values['chooseOption']!;
  String get commandsRemainEnglish => _values['commandsRemainEnglish']!;
  String get created => _values['created']!;
  String get decryptingBackup => _values['decryptingBackup']!;
  String get derivingBackupKey => _values['derivingBackupKey']!;
  String get documents => _values['documents']!;
  String get enterBackupPath => _values['enterBackupPath']!;
  String get enterOutputFolder => _values['enterOutputFolder']!;
  String get enterPin => _values['enterPin']!;
  String get extracted => _values['extracted']!;
  String get extracting => _values['extracting']!;
  String get goodbye => _values['goodbye']!;
  String get invalidLanguage => _values['invalidLanguage']!;
  String get languageChanged => _values['languageChanged']!;
  String get languageName => _values['languageName']!;
  String get localReassurance => _values['localReassurance']!;
  String get menuAbout => _values['menuAbout']!;
  String get menuChangeLanguage => _values['menuChangeLanguage']!;
  String get menuExit => _values['menuExit']!;
  String get menuExtract => _values['menuExtract']!;
  String get menuPrivacy => _values['menuPrivacy']!;
  String get menuTerms => _values['menuTerms']!;
  String get menuVerify => _values['menuVerify']!;
  String get mode => _values['mode']!;
  String get networkAccess => _values['networkAccess']!;
  String get noFilesExtracted => _values['noFilesExtracted']!;
  String get offlineMode => _values['offlineMode']!;
  String get outputFolder => _values['outputFolder']!;
  String get pleaseChoose => _values['pleaseChoose']!;
  String get privacy => _values['privacy']!;
  String get privateOfflineRecovery => _values['privateOfflineRecovery']!;
  String get profileNames => _values['profileNames']!;
  String get profiles => _values['profiles']!;
  String get readingArchive => _values['readingArchive']!;
  String get readingBackupHeader => _values['readingBackupHeader']!;
  String get restoreComplete => _values['restoreComplete']!;
  String get restoreFailed => _values['restoreFailed']!;
  String get result => _values['result']!;
  String get selectLanguage => _values['selectLanguage']!;
  String get sensitiveArgBlocked => _values['sensitiveArgBlocked']!;
  String get terms => _values['terms']!;
  String get usage => _values['usage']!;
  String get usageExtract => _values['usageExtract']!;
  String get usageVerify => _values['usageVerify']!;
  String get version => _values['version']!;
  String get verified => _values['verified']!;
  String get whatWouldYouLike => _values['whatWouldYouLike']!;

  String unsupportedLanguage(String value) =>
      invalidLanguage.replaceAll('{value}', value);

  String languageChangedTo(String value) =>
      languageChanged.replaceAll('{value}', value);

  String extractingFile(String value) => extracting.replaceAll('{file}', value);
}

AppStrings stringsForCode(String? code) {
  final normalized = normalizeLanguageCode(code);
  return AppStrings(normalized, _localizedValues[normalized]!);
}

String normalizeLanguageCode(String? code) {
  final value = code?.trim().toLowerCase();
  if (value == null || value.isEmpty) return 'en';
  final short = value.split(RegExp('[-_.]')).first;
  return _localizedValues.containsKey(short) ? short : 'en';
}

String? detectLanguageCode(Map<String, String> environment) {
  for (final key in ['LC_ALL', 'LC_MESSAGES', 'LANG']) {
    final value = environment[key];
    if (value != null && value.trim().isNotEmpty) {
      return normalizeLanguageCode(value);
    }
  }
  return 'en';
}

const _localizedValues = {
  'en': {
    'languageName': 'English',
    'privateOfflineRecovery': 'Private offline backup recovery',
    'localReassurance':
        'This tool runs locally. It does not upload your backup or PIN.',
    'whatWouldYouLike': 'What would you like to do?',
    'menuVerify': 'Verify a backup',
    'menuExtract': 'Extract a backup',
    'menuAbout': 'About AyuVault Restore',
    'menuPrivacy': 'Privacy',
    'menuTerms': 'Terms',
    'menuExit': 'Exit',
    'menuChangeLanguage': 'Change language',
    'chooseOption': 'Choose an option: ',
    'pleaseChoose': 'Please choose a number from 1 to 7.',
    'goodbye': 'Goodbye.',
    'enterBackupPath': 'Enter path to .avault backup: ',
    'enterOutputFolder': 'Enter output folder, or press Enter to use default: ',
    'enterPin': 'Enter backup PIN: ',
    'backupPathRequired': 'Backup path is required.',
    'backupFile': 'Backup file',
    'outputFolder': 'Output folder',
    'result': 'Result',
    'backupValid': 'Backup is valid and can be restored.',
    'noFilesExtracted': 'No files were extracted.',
    'backupCouldNotBeVerified': 'Backup could not be verified.',
    'restoreComplete': 'Restore complete.',
    'restoreFailed': 'Restore failed.',
    'extracted': 'Extracted',
    'backupInfo': 'Backup information:',
    'version': 'Version',
    'backupFormatsSupported': 'Backup formats supported',
    'mode': 'Mode',
    'offlineMode': 'Offline',
    'networkAccess': 'Network access',
    'created': 'Created',
    'profiles': 'Profiles',
    'profileNames': 'Profile names',
    'documents': 'Documents',
    'readingBackupHeader': 'Reading backup header',
    'derivingBackupKey': 'Deriving backup key',
    'decryptingBackup': 'Decrypting backup',
    'readingArchive': 'Reading archive',
    'verified': 'Verified',
    'extracting': 'Extracting {file}',
    'selectLanguage':
        'Choose language: 1 English, 2 Français, 3 Español, 4 हिन्दी, 5 தமிழ், 6 বাংলা, 7 मराठी, 8 ગુજરાતી',
    'languageChanged': 'Language changed to {value}.',
    'invalidLanguage':
        'Unsupported language "{value}". Supported: en, fr, es, hi, ta, bn, mr, gu.',
    'commandsRemainEnglish':
        'Commands remain English for script compatibility.',
    'sensitiveArgBlocked':
        'For your safety, AyuVault Restore does not accept PINs or passwords as command-line arguments.\nYou will be prompted securely when a backup needs to open.',
    'usageVerify': 'Usage: ayuvault-restore verify <backup.avault>',
    'usageExtract':
        'Usage: ayuvault-restore extract <backup.avault> [--out <folder>]',
    'usage': '''
Usage:
  ayuvault-restore [--lang en|fr|es|hi|ta|bn|mr|gu] [--ascii]
  ayuvault-restore extract <backup.avault> [--out <folder>] [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore verify <backup.avault> [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore about [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore privacy [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore terms [--lang en|fr|es|hi|ta|bn|mr|gu]

For your safety, AyuVault Restore never accepts PINs or passwords as command-line
arguments. You will be prompted securely when a backup needs to be opened.
''',
    'about': '''
AyuVault Restore
Private offline backup recovery for AyuVault

Restore your manual AyuVault backup on Windows, macOS, or Linux.
This tool runs locally on your computer and does not upload your data.

It helps you:
  - Verify that a .avault backup is readable
  - Extract your backup using your backup PIN
  - Recover your data without cloud services or an account

Version: $appVersion
Backup formats supported: $supportedBackupFormat
Mode: Offline
Network access: None
''',
    'privacy': '''
Privacy

AyuVault Restore runs locally on your computer.

This tool does not:
  - Upload your backup
  - Send your PIN anywhere
  - Use analytics or tracking
  - Contact AyuVault servers
  - Require an AyuVault account

Your backup file, backup PIN, decrypted archive, and extracted files remain on
your device. You are responsible for choosing a safe output folder and protecting
the extracted files.
''',
    'terms': '''
Terms Of Use

AyuVault Restore is provided to help users access their own AyuVault manual
backup files.

By using this tool, you understand that:
  - You should only verify or extract backups that belong to you
  - Extracted files may contain private health or personal information
  - You are responsible for storing extracted data securely
  - The tool is provided without warranty, except where required by law
  - AyuVault is not responsible for loss caused by incorrect use, damaged
    backups, forgotten PINs, or insecure storage after extraction

If you do not agree with these terms, do not use the tool.
''',
  },
  'hi': {
    'languageName': 'हिन्दी',
    'privateOfflineRecovery': 'निजी ऑफलाइन बैकअप रिकवरी',
    'localReassurance':
        'यह टूल स्थानीय रूप से चलता है। यह आपका बैकअप या PIN अपलोड नहीं करता।',
    'whatWouldYouLike': 'आप क्या करना चाहेंगे?',
    'menuVerify': 'बैकअप सत्यापित करें',
    'menuExtract': 'बैकअप निकालें',
    'menuAbout': 'AyuVault Restore के बारे में',
    'menuPrivacy': 'गोपनीयता',
    'menuTerms': 'शर्तें',
    'menuExit': 'बाहर निकलें',
    'menuChangeLanguage': 'भाषा बदलें',
    'chooseOption': 'विकल्प चुनें: ',
    'pleaseChoose': 'कृपया 1 से 7 तक कोई संख्या चुनें।',
    'goodbye': 'अलविदा।',
    'enterBackupPath': '.avault बैकअप का पथ दर्ज करें: ',
    'enterOutputFolder':
        'आउटपुट फ़ोल्डर दर्ज करें, या डिफ़ॉल्ट के लिए Enter दबाएँ: ',
    'enterPin': 'बैकअप PIN दर्ज करें: ',
    'backupPathRequired': 'बैकअप पथ आवश्यक है।',
    'backupFile': 'बैकअप फ़ाइल',
    'outputFolder': 'आउटपुट फ़ोल्डर',
    'result': 'परिणाम',
    'backupValid': 'बैकअप मान्य है और पुनर्स्थापित किया जा सकता है।',
    'noFilesExtracted': 'कोई फ़ाइल नहीं निकाली गई।',
    'backupCouldNotBeVerified': 'बैकअप सत्यापित नहीं किया जा सका।',
    'restoreComplete': 'पुनर्स्थापना पूर्ण।',
    'restoreFailed': 'पुनर्स्थापना विफल।',
    'extracted': 'निकाला गया',
    'backupInfo': 'बैकअप जानकारी:',
    'version': 'संस्करण',
    'backupFormatsSupported': 'समर्थित बैकअप फ़ॉर्मेट',
    'mode': 'मोड',
    'offlineMode': 'ऑफलाइन',
    'networkAccess': 'नेटवर्क एक्सेस',
    'created': 'बनाया गया',
    'profiles': 'प्रोफ़ाइल',
    'profileNames': 'प्रोफ़ाइल नाम',
    'documents': 'दस्तावेज़',
    'readingBackupHeader': 'बैकअप हेडर पढ़ा जा रहा है',
    'derivingBackupKey': 'बैकअप कुंजी बनाई जा रही है',
    'decryptingBackup': 'बैकअप डिक्रिप्ट हो रहा है',
    'readingArchive': 'आर्काइव पढ़ा जा रहा है',
    'verified': 'सत्यापित',
    'extracting': '{file} निकाला जा रहा है',
    'selectLanguage':
        'भाषा चुनें: 1 English, 2 Français, 3 Español, 4 हिन्दी, 5 தமிழ், 6 বাংলা, 7 मराठी, 8 ગુજરાતી',
    'languageChanged': 'भाषा {value} में बदल दी गई।',
    'invalidLanguage':
        'असमर्थित भाषा "{value}"। समर्थित: en, fr, es, hi, ta, bn, mr, gu.',
    'commandsRemainEnglish':
        'स्क्रिप्ट संगतता के लिए कमांड अंग्रेज़ी में ही रहते हैं।',
    'sensitiveArgBlocked':
        'आपकी सुरक्षा के लिए, AyuVault Restore कमांड-लाइन आर्ग्युमेंट में PIN या पासवर्ड स्वीकार नहीं करता।\nबैकअप खोलने पर आपसे सुरक्षित रूप से पूछा जाएगा।',
    'usageVerify': 'उपयोग: ayuvault-restore verify <backup.avault>',
    'usageExtract':
        'उपयोग: ayuvault-restore extract <backup.avault> [--out <folder>]',
    'usage': '''
उपयोग:
  ayuvault-restore [--lang en|fr|es|hi|ta|bn|mr|gu] [--ascii]
  ayuvault-restore extract <backup.avault> [--out <folder>] [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore verify <backup.avault> [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore about [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore privacy [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore terms [--lang en|fr|es|hi|ta|bn|mr|gu]

आपकी सुरक्षा के लिए, AyuVault Restore कमांड-लाइन में PIN या पासवर्ड स्वीकार नहीं करता।
बैकअप खोलने पर आपसे सुरक्षित रूप से पूछा जाएगा।
''',
    'about': '''
AyuVault Restore
AyuVault के लिए निजी ऑफलाइन बैकअप रिकवरी

Windows, macOS या Linux पर अपना मैनुअल AyuVault बैकअप पुनर्स्थापित करें।
यह टूल आपके कंप्यूटर पर स्थानीय रूप से चलता है और आपका डेटा अपलोड नहीं करता।

यह आपकी मदद करता है:
  - जाँचना कि .avault बैकअप पढ़ा जा सकता है
  - अपने बैकअप PIN से बैकअप निकालना
  - क्लाउड सेवा या खाते के बिना डेटा रिकवर करना

संस्करण: $appVersion
समर्थित बैकअप फ़ॉर्मेट: $supportedBackupFormat
मोड: ऑफलाइन
नेटवर्क एक्सेस: नहीं
''',
    'privacy': '''
गोपनीयता

AyuVault Restore आपके कंप्यूटर पर स्थानीय रूप से चलता है।

यह टूल यह नहीं करता:
  - आपका बैकअप अपलोड करना
  - आपका PIN कहीं भेजना
  - एनालिटिक्स या ट्रैकिंग का उपयोग करना
  - AyuVault सर्वर से संपर्क करना
  - AyuVault खाते की आवश्यकता रखना

आपकी बैकअप फ़ाइल, PIN, डिक्रिप्टेड आर्काइव और निकाली गई फ़ाइलें आपके डिवाइस पर रहती हैं।
सुरक्षित आउटपुट फ़ोल्डर चुनना और निकाली गई फ़ाइलों की सुरक्षा आपकी ज़िम्मेदारी है।
''',
    'terms': '''
उपयोग की शर्तें

AyuVault Restore उपयोगकर्ताओं को उनकी अपनी AyuVault मैनुअल बैकअप फ़ाइलों तक पहुँचने में मदद करने के लिए दिया गया है।

इस टूल का उपयोग करके, आप समझते हैं कि:
  - आपको केवल अपने बैकअप सत्यापित या निकालने चाहिए
  - निकाली गई फ़ाइलों में निजी स्वास्थ्य या व्यक्तिगत जानकारी हो सकती है
  - निकाले गए डेटा को सुरक्षित रखना आपकी ज़िम्मेदारी है
  - कानून द्वारा आवश्यक होने के अलावा, यह टूल बिना वारंटी दिया गया है
  - गलत उपयोग, क्षतिग्रस्त बैकअप, भूले हुए PIN, या असुरक्षित संग्रहण से हुए नुकसान के लिए AyuVault ज़िम्मेदार नहीं है

यदि आप इन शर्तों से सहमत नहीं हैं, तो इस टूल का उपयोग न करें।
''',
  },
  'ta': {
    'languageName': 'தமிழ்',
    'privateOfflineRecovery': 'தனிப்பட்ட ஆஃப்லைன் காப்பு மீட்பு',
    'localReassurance':
        'இந்த கருவி உங்கள் கணினியிலேயே இயங்கும். உங்கள் காப்பு அல்லது PIN பதிவேற்றப்படாது.',
    'whatWouldYouLike': 'நீங்கள் என்ன செய்ய விரும்புகிறீர்கள்?',
    'menuVerify': 'காப்பை சரிபார்க்கவும்',
    'menuExtract': 'காப்பை பிரித்தெடுக்கவும்',
    'menuAbout': 'AyuVault Restore பற்றி',
    'menuPrivacy': 'தனியுரிமை',
    'menuTerms': 'விதிமுறைகள்',
    'menuExit': 'வெளியேறு',
    'menuChangeLanguage': 'மொழியை மாற்று',
    'chooseOption': 'ஒரு விருப்பத்தைத் தேர்ந்தெடுக்கவும்: ',
    'pleaseChoose': 'தயவுசெய்து 1 முதல் 7 வரை ஒரு எண்ணைத் தேர்ந்தெடுக்கவும்.',
    'goodbye': 'பிரியாவிடை.',
    'enterBackupPath': '.avault காப்பு பாதையை உள்ளிடவும்: ',
    'enterOutputFolder':
        'வெளியீட்டு கோப்புறையை உள்ளிடவும், அல்லது இயல்பிற்கு Enter அழுத்தவும்: ',
    'enterPin': 'காப்பு PIN உள்ளிடவும்: ',
    'backupPathRequired': 'காப்பு பாதை அவசியம்.',
    'backupFile': 'காப்பு கோப்பு',
    'outputFolder': 'வெளியீட்டு கோப்புறை',
    'result': 'முடிவு',
    'backupValid': 'காப்பு செல்லுபடியாக உள்ளது, மீட்டெடுக்க முடியும்.',
    'noFilesExtracted': 'எந்த கோப்புகளும் பிரித்தெடுக்கப்படவில்லை.',
    'backupCouldNotBeVerified': 'காப்பை சரிபார்க்க முடியவில்லை.',
    'restoreComplete': 'மீட்பு முடிந்தது.',
    'restoreFailed': 'மீட்பு தோல்வியடைந்தது.',
    'extracted': 'பிரித்தெடுக்கப்பட்டது',
    'backupInfo': 'காப்பு தகவல்:',
    'version': 'பதிப்பு',
    'backupFormatsSupported': 'ஆதரிக்கப்படும் காப்பு வடிவங்கள்',
    'mode': 'முறை',
    'offlineMode': 'ஆஃப்லைன்',
    'networkAccess': 'நெட்வொர்க் அணுகல்',
    'created': 'உருவாக்கப்பட்டது',
    'profiles': 'சுயவிவரங்கள்',
    'profileNames': 'சுயவிவர பெயர்கள்',
    'documents': 'ஆவணங்கள்',
    'readingBackupHeader': 'காப்பு தலைப்பு படிக்கப்படுகிறது',
    'derivingBackupKey': 'காப்பு விசை உருவாக்கப்படுகிறது',
    'decryptingBackup': 'காப்பு டிக்ரிப்ட் செய்யப்படுகிறது',
    'readingArchive': 'ஆர்கைவ் படிக்கப்படுகிறது',
    'verified': 'சரிபார்க்கப்பட்டது',
    'extracting': '{file} பிரித்தெடுக்கப்படுகிறது',
    'selectLanguage':
        'மொழியைத் தேர்ந்தெடுக்கவும்: 1 English, 2 Français, 3 Español, 4 हिन्दी, 5 தமிழ், 6 বাংলা, 7 मराठी, 8 ગુજરાતી',
    'languageChanged': 'மொழி {value} ஆக மாற்றப்பட்டது.',
    'invalidLanguage':
        'ஆதரிக்கப்படாத மொழி "{value}". ஆதரவு: en, fr, es, hi, ta, bn, mr, gu.',
    'commandsRemainEnglish':
        'ஸ்கிரிப்ட் இணக்கத்திற்காக கட்டளைகள் ஆங்கிலத்திலேயே இருக்கும்.',
    'sensitiveArgBlocked':
        'உங்கள் பாதுகாப்பிற்காக, AyuVault Restore கட்டளை வரி வழியாக PIN அல்லது கடவுச்சொல்லை ஏற்காது.\nகாப்பைத் திறக்கும் போது பாதுகாப்பாக கேட்கப்படும்.',
    'usageVerify': 'பயன்பாடு: ayuvault-restore verify <backup.avault>',
    'usageExtract':
        'பயன்பாடு: ayuvault-restore extract <backup.avault> [--out <folder>]',
    'usage': '''
பயன்பாடு:
  ayuvault-restore [--lang en|fr|es|hi|ta|bn|mr|gu] [--ascii]
  ayuvault-restore extract <backup.avault> [--out <folder>] [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore verify <backup.avault> [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore about [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore privacy [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore terms [--lang en|fr|es|hi|ta|bn|mr|gu]

உங்கள் பாதுகாப்பிற்காக, AyuVault Restore கட்டளை வரியில் PIN அல்லது கடவுச்சொற்களை ஏற்காது.
காப்பைத் திறக்கும்போது உங்களிடம் பாதுகாப்பாக கேட்கப்படும்.
''',
    'about': '''
AyuVault Restore
AyuVault க்கான தனிப்பட்ட ஆஃப்லைன் காப்பு மீட்பு

Windows, macOS அல்லது Linux இல் உங்கள் கைமுறை AyuVault காப்பை மீட்டெடுக்கவும்.
இந்த கருவி உங்கள் கணினியில் உள்ளூராக இயங்கும்; உங்கள் தரவை பதிவேற்றாது.

இது உதவும்:
  - .avault காப்பு படிக்கக்கூடியதா என்பதை சரிபார்க்க
  - உங்கள் காப்பு PIN மூலம் காப்பை பிரித்தெடுக்க
  - கிளவுட் சேவை அல்லது கணக்கு இல்லாமல் தரவை மீட்க

பதிப்பு: $appVersion
ஆதரிக்கப்படும் காப்பு வடிவங்கள்: $supportedBackupFormat
முறை: ஆஃப்லைன்
நெட்வொர்க் அணுகல்: இல்லை
''',
    'privacy': '''
தனியுரிமை

AyuVault Restore உங்கள் கணினியில் உள்ளூராக இயங்கும்.

இந்த கருவி செய்யாதவை:
  - உங்கள் காப்பை பதிவேற்றாது
  - உங்கள் PIN எங்கும் அனுப்பாது
  - அனலிட்டிக்ஸ் அல்லது டிராக்கிங் பயன்படுத்தாது
  - AyuVault சேவையகங்களை தொடர்புகொள்ளாது
  - AyuVault கணக்கு தேவையில்லை

உங்கள் காப்பு கோப்பு, PIN, டிக்ரிப்ட் செய்யப்பட்ட ஆர்கைவ், பிரித்தெடுக்கப்பட்ட கோப்புகள் உங்கள் சாதனத்திலேயே இருக்கும்.
பாதுகாப்பான வெளியீட்டு கோப்புறையைத் தேர்வு செய்வதும் கோப்புகளை பாதுகாப்பதும் உங்கள் பொறுப்பு.
''',
    'terms': '''
பயன்பாட்டு விதிமுறைகள்

AyuVault Restore பயனர்கள் தங்களுடைய AyuVault கைமுறை காப்பு கோப்புகளை அணுக உதவ வழங்கப்படுகிறது.

இந்த கருவியைப் பயன்படுத்துவதன் மூலம், நீங்கள் புரிந்துகொள்கிறீர்கள்:
  - உங்களுக்குச் சொந்தமான காப்புகளை மட்டுமே சரிபார்க்க அல்லது பிரித்தெடுக்க வேண்டும்
  - பிரித்தெடுக்கப்பட்ட கோப்புகளில் தனிப்பட்ட சுகாதார அல்லது தனிப்பட்ட தகவல் இருக்கலாம்
  - பிரித்தெடுக்கப்பட்ட தரவை பாதுகாப்பாக வைத்திருப்பது உங்கள் பொறுப்பு
  - சட்டம் தேவைப்படுவது தவிர, இந்த கருவி உத்தரவாதமின்றி வழங்கப்படுகிறது
  - தவறான பயன்பாடு, சேதமான காப்புகள், மறந்த PIN, அல்லது பாதுகாப்பற்ற சேமிப்பால் ஏற்படும் இழப்புகளுக்கு AyuVault பொறுப்பல்ல

இந்த விதிமுறைகளுக்கு சம்மதமில்லையெனில், இந்த கருவியைப் பயன்படுத்த வேண்டாம்.
''',
  },
  'es': {
    'languageName': 'Español',
    'privateOfflineRecovery': 'Recuperación privada de copias sin conexión',
    'localReassurance':
        'Esta herramienta se ejecuta localmente. No sube tu copia ni tu PIN.',
    'whatWouldYouLike': 'Que quieres hacer?',
    'menuVerify': 'Verificar una copia',
    'menuExtract': 'Extraer una copia',
    'menuAbout': 'Acerca de AyuVault Restore',
    'menuPrivacy': 'Privacidad',
    'menuTerms': 'Terminos',
    'menuExit': 'Salir',
    'menuChangeLanguage': 'Cambiar idioma',
    'chooseOption': 'Elige una opcion: ',
    'pleaseChoose': 'Elige un numero del 1 al 7.',
    'goodbye': 'Adios.',
    'enterBackupPath': 'Ingresa la ruta de la copia .avault: ',
    'enterOutputFolder':
        'Ingresa la carpeta de salida, o pulsa Enter para usar la predeterminada: ',
    'enterPin': 'Ingresa el PIN de la copia: ',
    'backupPathRequired': 'La ruta de la copia es obligatoria.',
    'backupFile': 'Archivo de copia',
    'outputFolder': 'Carpeta de salida',
    'result': 'Resultado',
    'backupValid': 'La copia es valida y se puede restaurar.',
    'noFilesExtracted': 'No se extrajo ningun archivo.',
    'backupCouldNotBeVerified': 'No se pudo verificar la copia.',
    'restoreComplete': 'Restauracion completa.',
    'restoreFailed': 'La restauracion fallo.',
    'extracted': 'Extraido',
    'backupInfo': 'Informacion de la copia:',
    'version': 'Version',
    'backupFormatsSupported': 'Formatos de copia compatibles',
    'mode': 'Modo',
    'offlineMode': 'Sin conexión',
    'networkAccess': 'Acceso a red',
    'created': 'Creada',
    'profiles': 'Perfiles',
    'profileNames': 'Nombres de perfil',
    'documents': 'Documentos',
    'readingBackupHeader': 'Leyendo encabezado de la copia',
    'derivingBackupKey': 'Derivando clave de la copia',
    'decryptingBackup': 'Descifrando copia',
    'readingArchive': 'Leyendo archivo',
    'verified': 'Verificada',
    'extracting': 'Extrayendo {file}',
    'selectLanguage':
        'Elige idioma: 1 English, 2 Français, 3 Español, 4 हिन्दी, 5 தமிழ், 6 বাংলা, 7 मराठी, 8 ગુજરાતી',
    'languageChanged': 'Idioma cambiado a {value}.',
    'invalidLanguage':
        'Idioma no compatible "{value}". Compatibles: en, fr, es, hi, ta, bn, mr, gu.',
    'commandsRemainEnglish':
        'Los comandos permanecen en ingles para compatibilidad con scripts.',
    'sensitiveArgBlocked':
        'Por seguridad, AyuVault Restore no acepta PINs ni contraseñas como argumentos de línea de comandos.\nSe te pedirá de forma segura cuando sea necesario abrir una copia.',
    'usageVerify': 'Uso: ayuvault-restore verify <backup.avault>',
    'usageExtract':
        'Uso: ayuvault-restore extract <backup.avault> [--out <folder>]',
    'usage': '''
Uso:
  ayuvault-restore [--lang en|fr|es|hi|ta|bn|mr|gu] [--ascii]
  ayuvault-restore extract <backup.avault> [--out <folder>] [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore verify <backup.avault> [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore about [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore privacy [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore terms [--lang en|fr|es|hi|ta|bn|mr|gu]

Por seguridad, AyuVault Restore nunca acepta PINs ni contraseñas como argumentos
de línea de comandos. Se te pedirá de forma segura cuando haya que abrir una copia.
''',
    'about': '''
AyuVault Restore
Recuperación privada sin conexión para AyuVault

Restaura tu copia manual de AyuVault en Windows, macOS o Linux.
Esta herramienta se ejecuta localmente en tu computadora y no sube tus datos.

Te ayuda a:
  - Verificar que una copia .avault se puede leer
  - Extraer tu copia usando tu PIN de copia
  - Recuperar tus datos sin servicios en la nube ni una cuenta

Version: $appVersion
Formatos de copia compatibles: $supportedBackupFormat
Modo: Sin conexión
Acceso a red: Ninguno
''',
    'privacy': '''
Privacidad

AyuVault Restore se ejecuta localmente en tu computadora.

Esta herramienta no:
  - Sube tu copia
  - Envía tu PIN a ningún lugar
  - Usa analiticas ni seguimiento
  - Contacta servidores de AyuVault
  - Requiere una cuenta de AyuVault

Tu archivo de copia, PIN, archivo descifrado y archivos extraidos permanecen en
tu dispositivo. Eres responsable de elegir una carpeta segura y proteger los archivos extraidos.
''',
    'terms': '''
Terminos de uso

AyuVault Restore se proporciona para ayudar a los usuarios a acceder a sus propios archivos de copia manual de AyuVault.

Al usar esta herramienta, entiendes que:
  - Solo debes verificar o extraer copias que te pertenezcan
  - Los archivos extraidos pueden contener informacion personal o de salud privada
  - Eres responsable de almacenar los datos extraidos de forma segura
  - La herramienta se proporciona sin garantia, salvo donde la ley lo exija
  - AyuVault no es responsable por perdidas causadas por uso incorrecto, copias danadas, PINs olvidados o almacenamiento inseguro despues de la extraccion

Si no aceptas estos terminos, no uses la herramienta.
''',
  },
  'fr': {
    'languageName': 'Français',
    'privateOfflineRecovery': 'Récupération privée hors ligne des sauvegardes',
    'localReassurance':
        'Cet outil fonctionne localement. Il ne téléverse pas votre sauvegarde ni votre PIN.',
    'whatWouldYouLike': 'Que voulez-vous faire ?',
    'menuVerify': 'Vérifier une sauvegarde',
    'menuExtract': 'Extraire une sauvegarde',
    'menuAbout': 'À propos de AyuVault Restore',
    'menuPrivacy': 'Confidentialite',
    'menuTerms': 'Conditions',
    'menuExit': 'Quitter',
    'menuChangeLanguage': 'Changer de langue',
    'chooseOption': 'Choisissez une option : ',
    'pleaseChoose': 'Veuillez choisir un nombre de 1 à 7.',
    'goodbye': 'Au revoir.',
    'enterBackupPath': 'Entrez le chemin de la sauvegarde .avault : ',
    'enterOutputFolder':
        'Entrez le dossier de sortie, ou appuyez sur Entree pour utiliser la valeur par defaut : ',
    'enterPin': 'Entrez le PIN de sauvegarde : ',
    'backupPathRequired': 'Le chemin de sauvegarde est obligatoire.',
    'backupFile': 'Fichier de sauvegarde',
    'outputFolder': 'Dossier de sortie',
    'result': 'Resultat',
    'backupValid': 'La sauvegarde est valide et peut etre restauree.',
    'noFilesExtracted': 'Aucun fichier n’a été extrait.',
    'backupCouldNotBeVerified': 'La sauvegarde n’a pas pu être vérifiée.',
    'restoreComplete': 'Restauration terminee.',
    'restoreFailed': 'La restauration a échoué.',
    'extracted': 'Extrait',
    'backupInfo': 'Informations de sauvegarde :',
    'version': 'Version',
    'backupFormatsSupported': 'Formats de sauvegarde pris en charge',
    'mode': 'Mode',
    'offlineMode': 'Hors ligne',
    'networkAccess': 'Accès réseau',
    'created': 'Creee',
    'profiles': 'Profils',
    'profileNames': 'Noms des profils',
    'documents': 'Documents',
    'readingBackupHeader': 'Lecture de l en-tete de sauvegarde',
    'derivingBackupKey': 'Derivation de la cle de sauvegarde',
    'decryptingBackup': 'Dechiffrement de la sauvegarde',
    'readingArchive': 'Lecture de l archive',
    'verified': 'Verifiee',
    'extracting': 'Extraction de {file}',
    'selectLanguage':
        'Choisissez la langue : 1 English, 2 Français, 3 Español, 4 हिन्दी, 5 தமிழ், 6 বাংলা, 7 मराठी, 8 ગુજરાતી',
    'languageChanged': 'Langue changée en {value}.',
    'invalidLanguage':
        'Langue non prise en charge "{value}". Prises en charge : en, fr, es, hi, ta, bn, mr, gu.',
    'commandsRemainEnglish':
        'Les commandes restent en anglais pour la compatibilite avec les scripts.',
    'sensitiveArgBlocked':
        'Pour votre sécurité, AyuVault Restore n’accepte pas les PIN ni les mots de passe comme arguments de ligne de commande.\nVous serez invité de façon sécurisée quand une sauvegarde doit être ouverte.',
    'usageVerify': 'Utilisation : ayuvault-restore verify <backup.avault>',
    'usageExtract':
        'Utilisation : ayuvault-restore extract <backup.avault> [--out <folder>]',
    'usage': '''
Utilisation :
  ayuvault-restore [--lang en|fr|es|hi|ta|bn|mr|gu] [--ascii]
  ayuvault-restore extract <backup.avault> [--out <folder>] [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore verify <backup.avault> [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore about [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore privacy [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore terms [--lang en|fr|es|hi|ta|bn|mr|gu]

Pour votre sécurité, AyuVault Restore n’accepte jamais les PIN ni les mots de passe
comme arguments de ligne de commande. Vous serez invité de façon sécurisée.
''',
    'about': '''
AyuVault Restore
Récupération privée hors ligne pour AyuVault

Restaurez votre sauvegarde manuelle AyuVault sous Windows, macOS ou Linux.
Cet outil fonctionne localement sur votre ordinateur et ne téléverse pas vos données.

Il vous aide à :
  - Vérifier qu’une sauvegarde .avault est lisible
  - Extraire votre sauvegarde avec votre PIN de sauvegarde
  - Récupérer vos données sans service cloud ni compte

Version : $appVersion
Formats de sauvegarde pris en charge : $supportedBackupFormat
Mode : Hors ligne
Accès réseau : Aucun
''',
    'privacy': '''
Confidentialite

AyuVault Restore fonctionne localement sur votre ordinateur.

Cet outil ne :
  - Téléverse pas votre sauvegarde
  - Envoie pas votre PIN
  - Utilise pas d analyse ni de suivi
  - Contacte pas les serveurs AyuVault
  - Necessite pas de compte AyuVault

Votre fichier de sauvegarde, votre PIN, l archive dechiffree et les fichiers extraits restent sur votre appareil.
Vous êtes responsable du choix d’un dossier de sortie sûr et de la protection des fichiers extraits.
''',
    'terms': '''
Conditions d utilisation

AyuVault Restore est fourni pour aider les utilisateurs à accéder à leurs propres fichiers de sauvegarde manuelle AyuVault.

En utilisant cet outil, vous comprenez que :
  - Vous ne devez vérifier ou extraire que les sauvegardes qui vous appartiennent
  - Les fichiers extraits peuvent contenir des informations personnelles ou de sante privees
  - Vous êtes responsable du stockage sécurisé des données extraites
  - L outil est fourni sans garantie, sauf lorsque la loi l exige
  - AyuVault n’est pas responsable des pertes dues à une mauvaise utilisation, des sauvegardes endommagées, des PIN oubliés ou un stockage non sécurisé après extraction

Si vous n’acceptez pas ces conditions, n’utilisez pas l’outil.
''',
  },
  'bn': {
    'languageName': 'বাংলা',
    'privateOfflineRecovery': 'ব্যক্তিগত অফলাইন ব্যাকআপ পুনরুদ্ধার',
    'localReassurance':
        'এই টুলটি আপনার কম্পিউটারেই চলে। এটি আপনার ব্যাকআপ বা PIN আপলোড করে না।',
    'whatWouldYouLike': 'আপনি কী করতে চান?',
    'menuVerify': 'ব্যাকআপ যাচাই করুন',
    'menuExtract': 'ব্যাকআপ বের করুন',
    'menuAbout': 'AyuVault Restore সম্পর্কে',
    'menuPrivacy': 'গোপনীয়তা',
    'menuTerms': 'শর্তাবলি',
    'menuExit': 'বেরিয়ে যান',
    'menuChangeLanguage': 'ভাষা পরিবর্তন করুন',
    'chooseOption': 'একটি বিকল্প বেছে নিন: ',
    'pleaseChoose': 'অনুগ্রহ করে ১ থেকে ৭-এর মধ্যে একটি সংখ্যা বেছে নিন।',
    'goodbye': 'ধন্যবাদ।',
    'enterBackupPath': '.avault ব্যাকআপের পথ লিখুন: ',
    'enterOutputFolder':
        'আউটপুট ফোল্ডার লিখুন, অথবা ডিফল্ট ব্যবহার করতে Enter চাপুন: ',
    'enterPin': 'ব্যাকআপ PIN লিখুন: ',
    'backupPathRequired': 'ব্যাকআপ ফাইলের পথ প্রয়োজন।',
    'backupFile': 'ব্যাকআপ ফাইল',
    'outputFolder': 'আউটপুট ফোল্ডার',
    'result': 'ফলাফল',
    'backupValid': 'ব্যাকআপটি বৈধ এবং পুনরুদ্ধার করা যাবে।',
    'noFilesExtracted': 'কোনো ফাইল বের করা হয়নি।',
    'backupCouldNotBeVerified': 'ব্যাকআপ যাচাই করা যায়নি।',
    'restoreComplete': 'পুনরুদ্ধার সম্পূর্ণ হয়েছে।',
    'restoreFailed': 'পুনরুদ্ধার ব্যর্থ হয়েছে।',
    'extracted': 'বের করা হয়েছে',
    'backupInfo': 'ব্যাকআপের তথ্য:',
    'version': 'সংস্করণ',
    'backupFormatsSupported': 'সমর্থিত ব্যাকআপ ফরম্যাট',
    'mode': 'মোড',
    'offlineMode': 'অফলাইন',
    'networkAccess': 'নেটওয়ার্ক অ্যাক্সেস',
    'created': 'তৈরির সময়',
    'profiles': 'প্রোফাইল',
    'profileNames': 'প্রোফাইলের নাম',
    'documents': 'নথি',
    'readingBackupHeader': 'ব্যাকআপ হেডার পড়া হচ্ছে',
    'derivingBackupKey': 'ব্যাকআপ কী তৈরি হচ্ছে',
    'decryptingBackup': 'ব্যাকআপ ডিক্রিপ্ট করা হচ্ছে',
    'readingArchive': 'আর্কাইভ পড়া হচ্ছে',
    'verified': 'যাচাই সম্পন্ন',
    'extracting': '{file} বের করা হচ্ছে',
    'selectLanguage':
        'ভাষা বেছে নিন: 1 English, 2 Français, 3 Español, 4 हिन्दी, 5 தமிழ், 6 বাংলা, 7 मराठी, 8 ગુજરાતી',
    'languageChanged': 'ভাষা {value} করা হয়েছে।',
    'invalidLanguage':
        'অসমর্থিত ভাষা "{value}"। সমর্থিত: en, fr, es, hi, ta, bn, mr, gu.',
    'commandsRemainEnglish':
        'স্ক্রিপ্টের সামঞ্জস্য রাখার জন্য কমান্ডগুলো ইংরেজিতেই থাকে।',
    'sensitiveArgBlocked':
        'আপনার নিরাপত্তার জন্য, AyuVault Restore কমান্ড লাইনে PIN বা পাসওয়ার্ড নেয় না।\nব্যাকআপ খোলার সময় আপনাকে নিরাপদভাবে PIN দিতে বলা হবে।',
    'usageVerify': 'ব্যবহার: ayuvault-restore verify <backup.avault>',
    'usageExtract':
        'ব্যবহার: ayuvault-restore extract <backup.avault> [--out <folder>]',
    'usage': '''
ব্যবহার:
  ayuvault-restore [--lang en|fr|es|hi|ta|bn|mr|gu] [--ascii]
  ayuvault-restore extract <backup.avault> [--out <folder>] [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore verify <backup.avault> [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore about [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore privacy [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore terms [--lang en|fr|es|hi|ta|bn|mr|gu]

আপনার নিরাপত্তার জন্য, AyuVault Restore কমান্ড লাইনে PIN বা পাসওয়ার্ড নেয় না।
ব্যাকআপ খোলার সময় আপনাকে নিরাপদভাবে PIN দিতে বলা হবে।
''',
    'about': '''
AyuVault Restore
AyuVault-এর জন্য ব্যক্তিগত অফলাইন ব্যাকআপ পুনরুদ্ধার

Windows, macOS বা Linux-এ আপনার AyuVault ম্যানুয়াল ব্যাকআপ পুনরুদ্ধার করুন।
এই টুলটি আপনার কম্পিউটারেই চলে এবং আপনার ডেটা আপলোড করে না।

এটি সাহায্য করে:
  - .avault ব্যাকআপ পড়া যায় কি না যাচাই করতে
  - আপনার ব্যাকআপ PIN দিয়ে ব্যাকআপ বের করতে
  - ক্লাউড পরিষেবা বা অ্যাকাউন্ট ছাড়াই ডেটা পুনরুদ্ধার করতে

সংস্করণ: $appVersion
সমর্থিত ব্যাকআপ ফরম্যাট: $supportedBackupFormat
মোড: অফলাইন
নেটওয়ার্ক অ্যাক্সেস: নেই
''',
    'privacy': '''
গোপনীয়তা

AyuVault Restore আপনার কম্পিউটারেই চলে।

এই টুলটি করে না:
  - আপনার ব্যাকআপ আপলোড করা
  - আপনার PIN কোথাও পাঠানো
  - অ্যানালিটিক্স বা ট্র্যাকিং ব্যবহার করা
  - AyuVault সার্ভারের সঙ্গে যোগাযোগ করা
  - AyuVault অ্যাকাউন্ট চাওয়া

আপনার ব্যাকআপ ফাইল, PIN, ডিক্রিপ্ট করা আর্কাইভ এবং বের করা ফাইল আপনার ডিভাইসেই থাকে।
নিরাপদ আউটপুট ফোল্ডার বেছে নেওয়া এবং বের করা ফাইল সুরক্ষিত রাখা আপনার দায়িত্ব।
''',
    'terms': '''
ব্যবহারের শর্তাবলি

AyuVault Restore ব্যবহারকারীদের নিজেদের AyuVault ম্যানুয়াল ব্যাকআপ ফাইল খুলতে সাহায্য করার জন্য দেওয়া হয়েছে।

এই টুল ব্যবহার করলে আপনি বুঝে নিচ্ছেন যে:
  - শুধু নিজের ব্যাকআপই যাচাই বা বের করা উচিত
  - বের করা ফাইলে ব্যক্তিগত স্বাস্থ্য বা ব্যক্তিগত তথ্য থাকতে পারে
  - বের করা ডেটা নিরাপদে রাখা আপনার দায়িত্ব
  - আইন যেখানে বাধ্যতামূলক করে, তা ছাড়া এই টুল কোনো ওয়ারেন্টি ছাড়া দেওয়া হয়েছে
  - ভুল ব্যবহার, ক্ষতিগ্রস্ত ব্যাকআপ, ভুলে যাওয়া PIN, বা বের করার পর অনিরাপদ সংরক্ষণের কারণে ক্ষতির জন্য AyuVault দায়ী নয়

এই শর্তাবলিতে সম্মত না হলে এই টুল ব্যবহার করবেন না।
''',
  },
  'mr': {
    'languageName': 'मराठी',
    'privateOfflineRecovery': 'खाजगी ऑफलाइन बॅकअप पुनर्संचयित करणे',
    'localReassurance':
        'हे टूल तुमच्या संगणकावरच चालते. ते तुमचा बॅकअप किंवा PIN अपलोड करत नाही.',
    'whatWouldYouLike': 'तुम्हाला काय करायचे आहे?',
    'menuVerify': 'बॅकअप तपासा',
    'menuExtract': 'बॅकअप काढा',
    'menuAbout': 'AyuVault Restore बद्दल',
    'menuPrivacy': 'गोपनीयता',
    'menuTerms': 'अटी',
    'menuExit': 'बाहेर पडा',
    'menuChangeLanguage': 'भाषा बदला',
    'chooseOption': 'पर्याय निवडा: ',
    'pleaseChoose': 'कृपया १ ते ७ मधील क्रमांक निवडा.',
    'goodbye': 'धन्यवाद.',
    'enterBackupPath': '.avault बॅकअपचा पथ लिहा: ',
    'enterOutputFolder':
        'आउटपुट फोल्डर लिहा, किंवा डीफॉल्ट वापरण्यासाठी Enter दाबा: ',
    'enterPin': 'बॅकअप PIN लिहा: ',
    'backupPathRequired': 'बॅकअप फाइलचा पथ आवश्यक आहे.',
    'backupFile': 'बॅकअप फाइल',
    'outputFolder': 'आउटपुट फोल्डर',
    'result': 'निकाल',
    'backupValid': 'बॅकअप वैध आहे आणि पुनर्संचयित करता येईल.',
    'noFilesExtracted': 'कोणतीही फाइल काढलेली नाही.',
    'backupCouldNotBeVerified': 'बॅकअप तपासता आला नाही.',
    'restoreComplete': 'पुनर्संचयित करणे पूर्ण झाले.',
    'restoreFailed': 'पुनर्संचयित करणे अयशस्वी झाले.',
    'extracted': 'काढले',
    'backupInfo': 'बॅकअप माहिती:',
    'version': 'आवृत्ती',
    'backupFormatsSupported': 'समर्थित बॅकअप फॉरमॅट',
    'mode': 'मोड',
    'offlineMode': 'ऑफलाइन',
    'networkAccess': 'नेटवर्क प्रवेश',
    'created': 'तयार केले',
    'profiles': 'प्रोफाइल',
    'profileNames': 'प्रोफाइल नावे',
    'documents': 'दस्तऐवज',
    'readingBackupHeader': 'बॅकअप हेडर वाचत आहे',
    'derivingBackupKey': 'बॅकअप की तयार करत आहे',
    'decryptingBackup': 'बॅकअप डिक्रिप्ट करत आहे',
    'readingArchive': 'आर्काइव्ह वाचत आहे',
    'verified': 'तपासणी पूर्ण',
    'extracting': '{file} काढत आहे',
    'selectLanguage':
        'भाषा निवडा: 1 English, 2 Français, 3 Español, 4 हिन्दी, 5 தமிழ், 6 বাংলা, 7 मराठी, 8 ગુજરાતી',
    'languageChanged': 'भाषा {value} केली.',
    'invalidLanguage':
        'असमर्थित भाषा "{value}". समर्थित: en, fr, es, hi, ta, bn, mr, gu.',
    'commandsRemainEnglish': 'स्क्रिप्ट सुसंगततेसाठी कमांड इंग्रजीतच राहतात.',
    'sensitiveArgBlocked':
        'तुमच्या सुरक्षिततेसाठी, AyuVault Restore कमांड लाइनमध्ये PIN किंवा पासवर्ड स्वीकारत नाही.\nबॅकअप उघडताना तुम्हाला सुरक्षितपणे PIN विचारला जाईल.',
    'usageVerify': 'वापर: ayuvault-restore verify <backup.avault>',
    'usageExtract':
        'वापर: ayuvault-restore extract <backup.avault> [--out <folder>]',
    'usage': '''
वापर:
  ayuvault-restore [--lang en|fr|es|hi|ta|bn|mr|gu] [--ascii]
  ayuvault-restore extract <backup.avault> [--out <folder>] [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore verify <backup.avault> [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore about [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore privacy [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore terms [--lang en|fr|es|hi|ta|bn|mr|gu]

तुमच्या सुरक्षिततेसाठी, AyuVault Restore कमांड लाइनमध्ये PIN किंवा पासवर्ड स्वीकारत नाही.
बॅकअप उघडताना तुम्हाला सुरक्षितपणे PIN विचारला जाईल.
''',
    'about': '''
AyuVault Restore
AyuVault साठी खाजगी ऑफलाइन बॅकअप पुनर्संचयित करणे

Windows, macOS किंवा Linux वर तुमचा AyuVault मॅन्युअल बॅकअप पुनर्संचयित करा.
हे टूल तुमच्या संगणकावरच चालते आणि तुमचा डेटा अपलोड करत नाही.

हे मदत करते:
  - .avault बॅकअप वाचता येतो का ते तपासणे
  - तुमच्या बॅकअप PIN ने बॅकअप काढणे
  - क्लाउड सेवा किंवा खाते न वापरता डेटा परत मिळवणे

आवृत्ती: $appVersion
समर्थित बॅकअप फॉरमॅट: $supportedBackupFormat
मोड: ऑफलाइन
नेटवर्क प्रवेश: नाही
''',
    'privacy': '''
गोपनीयता

AyuVault Restore तुमच्या संगणकावरच चालते.

हे टूल करत नाही:
  - तुमचा बॅकअप अपलोड करणे
  - तुमचा PIN कुठेही पाठवणे
  - अॅनालिटिक्स किंवा ट्रॅकिंग वापरणे
  - AyuVault सर्व्हरशी संपर्क करणे
  - AyuVault खाते मागणे

तुमची बॅकअप फाइल, PIN, डिक्रिप्ट केलेले आर्काइव्ह आणि काढलेल्या फाइल्स तुमच्या डिव्हाइसवरच राहतात.
सुरक्षित आउटपुट फोल्डर निवडणे आणि काढलेल्या फाइल्स सुरक्षित ठेवणे तुमची जबाबदारी आहे.
''',
    'terms': '''
वापराच्या अटी

AyuVault Restore वापरकर्त्यांना त्यांच्या स्वतःच्या AyuVault मॅन्युअल बॅकअप फाइल्स उघडण्यासाठी मदत म्हणून दिले आहे.

हे टूल वापरताना तुम्ही समजता की:
  - तुम्ही फक्त तुमचे स्वतःचे बॅकअप तपासावे किंवा काढावे
  - काढलेल्या फाइल्समध्ये खाजगी आरोग्य किंवा वैयक्तिक माहिती असू शकते
  - काढलेला डेटा सुरक्षित ठेवणे तुमची जबाबदारी आहे
  - कायद्याने आवश्यक असल्याशिवाय हे टूल कोणत्याही हमीशिवाय दिले आहे
  - चुकीचा वापर, खराब बॅकअप, विसरलेला PIN, किंवा काढल्यानंतर असुरक्षित साठवण यामुळे झालेल्या नुकसानीसाठी AyuVault जबाबदार नाही

या अटी मान्य नसतील तर हे टूल वापरू नका.
''',
  },
  'gu': {
    'languageName': 'ગુજરાતી',
    'privateOfflineRecovery': 'ખાનગી ઑફલાઇન બેકઅપ પુનઃપ્રાપ્તિ',
    'localReassurance':
        'આ ટૂલ તમારા કમ્પ્યુટર પર જ ચાલે છે. તે તમારો બેકઅપ અથવા PIN અપલોડ કરતું નથી.',
    'whatWouldYouLike': 'તમે શું કરવા માંગો છો?',
    'menuVerify': 'બેકઅપ ચકાસો',
    'menuExtract': 'બેકઅપ બહાર કાઢો',
    'menuAbout': 'AyuVault Restore વિશે',
    'menuPrivacy': 'ગોપનીયતા',
    'menuTerms': 'શરતો',
    'menuExit': 'બહાર નીકળો',
    'menuChangeLanguage': 'ભાષા બદલો',
    'chooseOption': 'વિકલ્પ પસંદ કરો: ',
    'pleaseChoose': 'કૃપા કરીને ૧ થી ૭ વચ્ચેનો નંબર પસંદ કરો.',
    'goodbye': 'આભાર.',
    'enterBackupPath': '.avault બેકઅપનો પાથ લખો: ',
    'enterOutputFolder': 'આઉટપુટ ફોલ્ડર લખો, અથવા ડિફોલ્ટ માટે Enter દબાવો: ',
    'enterPin': 'બેકઅપ PIN લખો: ',
    'backupPathRequired': 'બેકઅપ ફાઇલનો પાથ જરૂરી છે.',
    'backupFile': 'બેકઅપ ફાઇલ',
    'outputFolder': 'આઉટપુટ ફોલ્ડર',
    'result': 'પરિણામ',
    'backupValid': 'બેકઅપ માન્ય છે અને પુનઃસ્થાપિત કરી શકાય છે.',
    'noFilesExtracted': 'કોઈ ફાઇલ બહાર કાઢવામાં આવી નથી.',
    'backupCouldNotBeVerified': 'બેકઅપ ચકાસી શકાયો નથી.',
    'restoreComplete': 'પુનઃસ્થાપન પૂર્ણ થયું.',
    'restoreFailed': 'પુનઃસ્થાપન નિષ્ફળ ગયું.',
    'extracted': 'બહાર કાઢ્યું',
    'backupInfo': 'બેકઅપ માહિતી:',
    'version': 'આવૃત્તિ',
    'backupFormatsSupported': 'સમર્થિત બેકઅપ ફોર્મેટ',
    'mode': 'મોડ',
    'offlineMode': 'ઑફલાઇન',
    'networkAccess': 'નેટવર્ક ઍક્સેસ',
    'created': 'બનાવ્યું',
    'profiles': 'પ્રોફાઇલ',
    'profileNames': 'પ્રોફાઇલ નામ',
    'documents': 'દસ્તાવેજો',
    'readingBackupHeader': 'બેકઅપ હેડર વાંચી રહ્યું છે',
    'derivingBackupKey': 'બેકઅપ કી બનાવી રહ્યું છે',
    'decryptingBackup': 'બેકઅપ ડિક્રિપ્ટ કરી રહ્યું છે',
    'readingArchive': 'આર્કાઇવ વાંચી રહ્યું છે',
    'verified': 'ચકાસણી પૂર્ણ',
    'extracting': '{file} બહાર કાઢી રહ્યું છે',
    'selectLanguage':
        'ભાષા પસંદ કરો: 1 English, 2 Français, 3 Español, 4 हिन्दी, 5 தமிழ், 6 বাংলা, 7 मराठी, 8 ગુજરાતી',
    'languageChanged': 'ભાષા {value} કરી.',
    'invalidLanguage':
        'અસમર્થિત ભાષા "{value}". સમર્થિત: en, fr, es, hi, ta, bn, mr, gu.',
    'commandsRemainEnglish':
        'સ્ક્રિપ્ટ સુસંગતતા માટે કમાન્ડ અંગ્રેજીમાં જ રહેશે.',
    'sensitiveArgBlocked':
        'તમારી સુરક્ષા માટે, AyuVault Restore કમાન્ડ લાઇનમાં PIN અથવા પાસવર્ડ સ્વીકારતું નથી.\nબેકઅપ ખોલતી વખતે તમને સુરક્ષિત રીતે PIN પૂછવામાં આવશે.',
    'usageVerify': 'ઉપયોગ: ayuvault-restore verify <backup.avault>',
    'usageExtract':
        'ઉપયોગ: ayuvault-restore extract <backup.avault> [--out <folder>]',
    'usage': '''
ઉપયોગ:
  ayuvault-restore [--lang en|fr|es|hi|ta|bn|mr|gu] [--ascii]
  ayuvault-restore extract <backup.avault> [--out <folder>] [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore verify <backup.avault> [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore about [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore privacy [--lang en|fr|es|hi|ta|bn|mr|gu]
  ayuvault-restore terms [--lang en|fr|es|hi|ta|bn|mr|gu]

તમારી સુરક્ષા માટે, AyuVault Restore કમાન્ડ લાઇનમાં PIN અથવા પાસવર્ડ સ્વીકારતું નથી.
બેકઅપ ખોલતી વખતે તમને સુરક્ષિત રીતે PIN પૂછવામાં આવશે.
''',
    'about': '''
AyuVault Restore
AyuVault માટે ખાનગી ઑફલાઇન બેકઅપ પુનઃપ્રાપ્તિ

Windows, macOS અથવા Linux પર તમારો AyuVault મેન્યુઅલ બેકઅપ પુનઃસ્થાપિત કરો.
આ ટૂલ તમારા કમ્પ્યુટર પર જ ચાલે છે અને તમારો ડેટા અપલોડ કરતું નથી.

તે મદદ કરે છે:
  - .avault બેકઅપ વાંચી શકાય છે કે નહીં તે ચકાસવામાં
  - તમારા બેકઅપ PINથી બેકઅપ બહાર કાઢવામાં
  - ક્લાઉડ સેવા અથવા એકાઉન્ટ વગર ડેટા પાછો મેળવવામાં

આવૃત્તિ: $appVersion
સમર્થિત બેકઅપ ફોર્મેટ: $supportedBackupFormat
મોડ: ઑફલાઇન
નેટવર્ક ઍક્સેસ: નથી
''',
    'privacy': '''
ગોપનીયતા

AyuVault Restore તમારા કમ્પ્યુટર પર જ ચાલે છે.

આ ટૂલ કરતું નથી:
  - તમારો બેકઅપ અપલોડ કરવો
  - તમારો PIN ક્યાંય મોકલવો
  - એનાલિટિક્સ અથવા ટ્રેકિંગ વાપરવું
  - AyuVault સર્વરનો સંપર્ક કરવો
  - AyuVault એકાઉન્ટ માંગવું

તમારી બેકઅપ ફાઇલ, PIN, ડિક્રિપ્ટ કરેલું આર્કાઇવ અને બહાર કાઢેલી ફાઇલો તમારા ડિવાઇસ પર જ રહે છે.
સુરક્ષિત આઉટપુટ ફોલ્ડર પસંદ કરવું અને બહાર કાઢેલી ફાઇલો સુરક્ષિત રાખવી તમારી જવાબદારી છે.
''',
    'terms': '''
ઉપયોગની શરતો

AyuVault Restore વપરાશકર્તાઓને તેમની પોતાની AyuVault મેન્યુઅલ બેકઅપ ફાઇલો ખોલવામાં મદદ કરવા માટે આપવામાં આવ્યું છે.

આ ટૂલ વાપરતાં તમે સમજો છો કે:
  - તમારે ફક્ત તમારા પોતાના બેકઅપ ચકાસવા અથવા બહાર કાઢવા જોઈએ
  - બહાર કાઢેલી ફાઇલોમાં ખાનગી આરોગ્ય અથવા વ્યક્તિગત માહિતી હોઈ શકે છે
  - બહાર કાઢેલો ડેટા સુરક્ષિત રાખવો તમારી જવાબદારી છે
  - કાયદો ફરજિયાત કરે ત્યાં સિવાય આ ટૂલ કોઈ વોરંટી વગર આપવામાં આવ્યું છે
  - ખોટો ઉપયોગ, ખરાબ બેકઅપ, ભૂલાયેલો PIN, અથવા બહાર કાઢ્યા પછી અસુરક્ષિત સંગ્રહને કારણે થયેલા નુકસાન માટે AyuVault જવાબદાર નથી

જો તમે આ શરતો સ્વીકારતા નથી, તો આ ટૂલ વાપરશો નહીં.
''',
  },
};
