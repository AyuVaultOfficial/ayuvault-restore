# Security Review

This review documents the backup format implemented by AyuVault Restore and the
main security decisions behind it. It is intended for users, maintainers, and
auditors.

## Current backup format

AyuVault `.avault` format v2 is:

```text
magic "AVAULT" || version(1) || headerLength(4) || headerSha256(32)
|| headerJson || AES-256-GCM ciphertext
```

The decrypted payload is a ZIP archive containing `manifest.json`, the encrypted
application database, and restored document folders.

Key derivation:

```text
Argon2id(PIN, salt, memory=47,104 KiB, iterations=1, parallelism=1,
32-byte key)
```

Encryption:

```text
AES-256-GCM with a 128-bit authentication tag.
The v2 header is passed as AES-GCM additional authenticated data.
```

Legacy v1 development backups remain readable:

```text
salt (32 bytes) || iv (12 bytes) || AES-GCM ciphertext
PBKDF2-HMAC-SHA256(PIN, salt, 200,000 iterations, 32-byte key)
```

## Positive findings

- Uses AES with a 256-bit key.
- Uses AES-GCM, an authenticated encryption mode.
- Uses Argon2id for current backups.
- Uses a versioned header with KDF and cipher metadata.
- Authenticates the v2 header as AES-GCM AAD.
- Uses a per-backup salt for key derivation.
- Uses a per-backup IV/nonce for AES-GCM.
- Does not accept PINs on the command line.
- Verifies/decrypts before extraction.
- Validates archive paths to prevent path traversal.
- Applies size limits before and during restore.
- Does not make network requests.

## Risks and recommendations

### Legacy compatibility

The tool still supports v1 development backups that used PBKDF2-HMAC-SHA256
with 200,000 iterations. This is retained only for restore compatibility.

Recommendation:

- Keep creating v2 backups by default.
- Do not create new v1 backups.
- Keep v1 read support until users have had a reasonable migration window.

### Optional PBKDF2 fallback

The v2 header parser accepts PBKDF2-HMAC-SHA256 only when the header declares at
least the legacy floor and no more than a defensive upper bound. If a future
FIPS-oriented build creates PBKDF2 v2 backups, prefer at least 600,000
PBKDF2-HMAC-SHA256 iterations, matching OWASP guidance.

### PIN strength

Backup security depends heavily on the backup PIN. A six-digit PIN is easy to
remember, but offline attackers can try guesses if they obtain the `.avault`
file.

Recommendation:

- Consider allowing longer backup passphrases for manual backups.
- Keep six-digit app unlock PINs separate from optional stronger backup
  passphrases.
- Rate limiting helps in the app UI, but cannot fully protect a copied backup
  file from offline guessing.

### Memory handling

Dart does not guarantee secure zeroization of strings or byte arrays. The tool
avoids writing PINs or derived keys to disk, but process memory should still be
treated as sensitive while running.

Recommendation:

- Keep PIN lifetime short.
- Avoid crash logs containing command arguments or sensitive paths.
- Continue rejecting PINs as command-line arguments.

## References

- OWASP Cryptographic Storage Cheat Sheet:
  https://cheatsheetseries.owasp.org/cheatsheets/Cryptographic_Storage_Cheat_Sheet.html
- OWASP Password Storage Cheat Sheet:
  https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html
- NIST SP 800-132:
  https://csrc.nist.gov/pubs/sp/800/132/final
