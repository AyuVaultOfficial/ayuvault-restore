# Architecture

AyuVault Restore is intentionally small. Its main design goal is reliable,
offline recovery of user-owned `.avault` backup files.

## Modules

- `bin/ayuvault_restore.dart`
  - Command parsing
  - Interactive menu
  - Localized terminal output
  - Secure PIN prompting

- `lib/src/backup_restore.dart`
  - Backup file validation
  - PBKDF2 key derivation
  - AES-GCM decryption
  - ZIP verification and extraction
  - Safe restore path handling

- `lib/src/branding.dart`
  - Compiled localization strings
  - Supported language selection

## Design principles

- Keep command names stable for scripts.
- Keep all restore behavior offline.
- Validate file paths before prompting for PIN.
- Reject unsafe archive paths before writing files.
- Prefer explicit errors over guessing user intent.
- Keep the executable self-contained by compiling localization strings into the
  binary.
