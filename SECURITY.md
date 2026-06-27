# Security

## PIN handling

AyuVault Restore does not accept backup PINs as command-line arguments. This is
intentional because command-line arguments can be saved in shell history or
visible to other local processes.

The tool prompts for the PIN only when `verify` or `extract` needs to decrypt a
backup.

## Extraction safety

Archive entries are validated before extraction. The tool rejects absolute paths,
drive-prefixed paths, null bytes, `.` segments, `..` segments, and names that
would write outside the selected output folder.

## Network

The tool is designed to run offline and has no HTTP or telemetry dependency.

## Reporting issues

Please report security issues privately to the AyuVault maintainers before public
disclosure.
