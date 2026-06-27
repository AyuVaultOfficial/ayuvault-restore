<p align="center">
  <a href="https://ayuvault.com">
    <img src="https://ayuvault.com/assets/images/ayuvault-logo-wide-512.png" alt="AyuVault" width="140">
  </a>
</p>

<h1 align="center">
AyuVault Restore
</h1>

<p align="center">
Restore your encrypted AyuVault backups securely on Windows, macOS and Linux.
</p>

<p align="center">

<a href="https://ayuvault.com">
<img src="https://img.shields.io/badge/Website-ayuvault.com-0A84FF?style=for-the-badge">
</a>

<a href="https://github.com/AyuVaultOfficial/ayuvault">
<img src="https://img.shields.io/badge/Main_Project-AyuVault-success?style=for-the-badge">
</a>

<a href="LICENSE">
<img src="https://img.shields.io/github/license/AyuVaultOfficial/ayuvault-restore?style=for-the-badge">
</a>

<a href="https://github.com/AyuVaultOfficial/ayuvault-restore/releases">
<img src="https://img.shields.io/github/v/release/AyuVaultOfficial/ayuvault-restore?style=for-the-badge">
</a>

</p>

<p align="center">
<a href="https://ayuvault.com">🌐 Website</a> •
<a href="https://github.com/AyuVaultOfficial/ayuvault-restore/releases">⬇ Download</a> •
<a href="https://github.com/AyuVaultOfficial/ayuvault-restore/issues">🐞 Report Issue</a>
</p>

## Why AyuVault Restore?

AyuVault Restore is an open-source desktop application that helps users securely restore encrypted AyuVault backups on Windows, macOS and Linux.

Your health records belong to you—not to any cloud provider.

By open-sourcing the restore application, anyone can verify how backups are restored, ensuring long-term access to their personal medical records even decades into the future.

## What it does

- Verifies that an `.avault` backup can be opened with your backup PIN.
- Extracts the decrypted backup ZIP contents to a folder on your computer.
- Shows progress while decrypting and extracting.
- Keeps the backup PIN out of command-line arguments and shell history.
- Runs locally with no network calls, telemetry, or account requirement.

## ❤️ Our Promise

Your family's health records should never become inaccessible because a company shuts down.

That's why AyuVault Restore is completely open source.

Even if AyuVault no longer exists in the future, your encrypted backups can always be restored.

Your data stays yours.
Forever.

## Usage

```bash
ayuvault-restore
ayuvault-restore extract path/to/backup.avault
ayuvault-restore extract path/to/backup.avault --out ./restored
ayuvault-restore verify path/to/backup.avault
ayuvault-restore about
ayuvault-restore privacy
ayuvault-restore terms
```

The app will prompt for the backup PIN when it needs to decrypt a backup.

For safety, AyuVault Restore does not accept PINs, passwords, or passphrases as
command-line arguments.

## Language

AyuVault Restore includes built-in text for English, French, Spanish, Hindi,
Tamil, Bengali, Marathi, and Gujarati.

Use `--lang` to choose a language:

```bash
ayuvault-restore --lang en
ayuvault-restore --lang fr
ayuvault-restore --lang es
ayuvault-restore --lang hi
ayuvault-restore --lang ta
ayuvault-restore --lang bn
ayuvault-restore --lang mr
ayuvault-restore --lang gu
ayuvault-restore verify backup.avault --lang es
```

When launched without arguments, choose **Change language** from the menu.

Native UTF-8 text is used by default. If an older terminal cannot display
accents correctly, add `--ascii`:

```bash
ayuvault-restore --lang fr --ascii
```

Command names such as `verify`, `extract`, `about`, `privacy`, and `terms`
remain in English for script compatibility.

## Backup format supported

This tool supports current AyuVault `.avault` backup format v2:

- Prefix: `AVAULT` magic bytes.
- Header: version byte, JSON header length, SHA-256 header checksum, then JSON
  header.
- Header metadata: KDF, KDF parameters, cipher, nonce, salt, and payload
  encoding.
- Key: Argon2id using the backup PIN, 47,104 KiB memory, 1 iteration,
  parallelism 1, 32 byte key.
- Payload: AES-256-GCM ciphertext containing a ZIP archive.
- The v2 header is authenticated as AES-GCM additional authenticated data.

Legacy AyuVault `.avault` backup format v1 is also readable:

- Header: 32 byte salt, then 12 byte AES-GCM IV.
- Key: PBKDF2-HMAC-SHA256 using the backup PIN, 200,000 iterations, 32 byte key.
- Payload: AES-256-GCM ciphertext containing a ZIP archive.
- Archive entries include `manifest.json`, `app.db`, `documents/`, and
  `medications/` when present.

During extraction, `app.db` is restored as `ayuvault.db` for easier inspection and
compatibility with the AyuVault app's database filename.

## Build from source

Install the Dart SDK, then run:

```bash
dart pub get
dart test
dart compile exe bin/ayuvault_restore.dart -o build/ayuvault-restore
```

On Windows, you may prefer:

```bash
dart compile exe bin/ayuvault_restore.dart -o build/ayuvault-restore.exe
```

## Trust notes

This project intentionally avoids network libraries. Verification and extraction
operate only on files you provide and the output folder you choose.

Extracted files may contain private health and personal data. Store them in a
safe location and delete them securely when you no longer need them.

See also:

- `SECURITY.md` for security reporting and extraction safety notes.
- `SECURITY_REVIEW.md` for the current cryptography assessment.
- `ARCHITECTURE.md` for the package layout and design principles.
- `CONTRIBUTING.md` for contribution and review expectations.

## License

AyuVault Restore is open source under the Apache License 2.0. See `LICENSE` and
`NOTICE`.
