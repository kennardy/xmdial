# Changelog

[Русский](CHANGELOG.ru.md)

## 1.0.0

XMDial brings Sony WH-1000XM6 controls to the Mac menu bar. Adjust noise cancellation, ambient sound, EQ, listening modes and power settings. If macOS misses a tap, swipe or pause on removal, XMDial can relay the command without reconnecting your headphones.

**[Download and install](https://kennardy.github.io/xmdial/#install)** · [Check playback controls](https://kennardy.github.io/xmdial/touch-controls/) · [Русский](https://github.com/kennardy/xmdial/blob/main/CHANGELOG.ru.md)

### What's new

- The app is now called XMDial. Existing settings and listening history stay in the same macOS profile.
- Click the menu bar icon again, click outside the panel or press Esc to close it. Choosing an item from a drop-down menu keeps the panel open.
- Choose one of 12 languages or follow the macOS language. Duplicate entries have been removed. Each language has a README with screenshots and a guide to testing playback controls.
- When the playback status is too long to fit, an icon replaces it. Hover over the icon to read the full status or use VoiceOver to hear it.
- Build 14 is the first stable release. Manual update checks only offer newer stable versions.

### Installation

Requires Apple Silicon and macOS 14 or later. Quit the previous version before upgrading. Verify the ZIP against the matching SHA-256 file. This build is signed ad hoc and has not been notarized by Apple. Follow [Apple's instructions](https://support.apple.com/en-us/102445) if macOS warns about an unidentified developer. macOS may ask for Bluetooth permission again.

### License and contributions

Version 1.0.0 is free to use. The [XMDial Community License 1.1](https://github.com/kennardy/xmdial/blob/v1.0.0/LICENSE) and [Contributor License Agreement 1.0](https://github.com/kennardy/xmdial/blob/v1.0.0/CLA.md) are also available offline in About. For licensing or contribution questions, contact [xmdial@icloud.com](mailto:xmdial@icloud.com).

[Source code for this release](https://github.com/kennardy/xmdial/tree/v1.0.0)

## 0.7.0

This development build prepared XMDial for a public beta on Apple Silicon Macs running macOS 14 or later.

- Recover missed playback gestures and automatic pauses without reconnecting Bluetooth.
- Manage noise control, listening modes, EQ, audio sources and power.
- Track listening time and estimate battery life for each pair of headphones.
- Use the English or Russian interface, preview diagnostic reports and check GitHub Releases manually.
- Test the device profile with protocol fixtures and use passive diagnostics for unknown models.

The build used an ad hoc signature and was not notarized by Apple. Users upgrading from a local 0.6.0 build needed to quit the older version, verify the checksum and check Bluetooth permission and login items after the bundle identifier changed.
