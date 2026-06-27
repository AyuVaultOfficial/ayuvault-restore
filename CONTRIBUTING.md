# Contributing

Thank you for helping make AyuVault Restore more trustworthy.

## Development

```bash
dart pub get
dart format bin lib test
dart analyze
dart test
```

Build:

```bash
dart compile exe bin/ayuvault_restore.dart -o build/ayuvault-restore
```

## Code style

- Keep public names descriptive and domain-specific.
- Prefer small functions with one responsibility.
- Keep comments focused on security decisions, file format details, and
  non-obvious behavior.
- Do not add network calls, telemetry, or background services.
- Do not accept PINs or passwords through command-line arguments.
- Add tests for validation and error paths, not only successful restores.

## Security-sensitive changes

Changes to cryptography, archive extraction, PIN handling, file validation, or
the `.avault` format should include:

- A test fixture.
- A compatibility note.
- A security note in `SECURITY_REVIEW.md` when behavior changes.
