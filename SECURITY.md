# Reporting a security issue

[Русский](SECURITY.ru.md)

Use [private vulnerability reporting on GitHub](https://github.com/kennardy/xmdial/security/advisories/new) if available. If you cannot open a private report, request a private contact channel in an issue. Keep technical details out of the public issue.

Include the affected version, conditions and potential impact. Omit Bluetooth addresses, account information, full logs and personal files. Coordinate a fix before publishing details.

Reports affecting the latest stable version take priority. Use the SHA-256 file from the same release to check the downloaded ZIP, and match the source code to the release tag. The ad hoc signature does not establish the author's identity. Apple has not notarized this build. Stop if macOS reports a threat.

XMDial uses an unofficial Sony communication channel and a private macOS API. Update checks run on request. The app does not send diagnostic reports automatically. See [Permissions and privacy](README.md#permissions-and-privacy) and the [architecture notes in Russian](docs/architecture.md).
