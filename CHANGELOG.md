# Changelog

[Русский](CHANGELOG.ru.md)

## 1.1.1

Fixed an issue that could leave Head Tracked mode waiting for the XM6 sensor after reconnecting, even when stereo audio worked.

XMDial now sends only the two control bytes expected by the WH-1000XM6 when macOS returns a padded Bluetooth report. If the sensor is missing from macOS, reconnect the headphones once and select Head Tracked again.

Build 25 for Apple Silicon requires macOS 14 or later. Spatial Audio requires macOS 14.2 or later. The app is signed ad hoc and has not been notarized by Apple.

## 1.1.0

Spatial Audio works with your usual player on macOS 14.2 or later. Select the WH-1000XM6 as your stereo output, then open **Spatial Audio** in the menu bar.

- Choose **Selected apps** for a player or browser, or **All Mac audio** for the whole stereo output, including alerts. Browser selection covers all tabs. Protected audio and some separate helper processes may be unavailable.
- Choose **Fixed** for a stationary scene or **Head Tracked** to use the XM6 motion sensor. Adjust scene width, face forward and click **Recenter**. If the sensor is unavailable, the scene stays fixed.
- The scene diagram follows the width slider and shows your measured heading. Tracking starts alongside audio and anticipates steady turns to reduce Bluetooth lag. Sudden movements may still lag.
- Fixed now widens stereo instruments while preserving the center and mono sound. Tracking uses the XM6 sampling interval to predict motion, waits for a steady signal and retains calibration across brief gaps.
- Above 50%, Scene width adds more separation between instruments. Head tracking can use a locally calibrated output delay for the current headphones and sample rate. Sudden turns can still sound late.
- In **Audio calibration**, choose **Measure delay** to play four tones with the headphones off. Only this optional measurement needs the built-in microphone for about four seconds. Audio stays in memory. Adjust the delay manually without microphone access, or choose **Use macOS** to remove the saved value. Calibration improves motion prediction without changing the Bluetooth transport.
- Processing starts off. Allow system audio access when prompted. Audio and motion are processed in memory on your Mac without recording, uploading or camera access. **Off** restores ordinary playback. Re-enable after sleep or an output change.

The other controls still require macOS 14 or later. Build 22 for Apple Silicon is signed ad hoc and has not been notarized by Apple. Quit the previous version, verify the download and replace the app in Applications.

[Installation](https://kennardy.github.io/xmdial/#install) · [Privacy](https://kennardy.github.io/xmdial/#privacy) · [Report a problem](https://github.com/kennardy/xmdial/issues)

## 1.0.1

XMDial 1.0.1 fixes a power setting that could bring back Sony’s 15-minute timer after you chose ∞. It also makes it easier to see which equalizer preset you’re about to replace.

### Power

- Enter 1–1440 minutes. XMDial saves the delay after a short pause or when you press Return. There’s no Apply button.
- Choose ∞ and wait for **Auto power off disabled**. Clicking ∞ again leaves it on. To switch back, enter a delay or restore Sony’s 15 minutes.
- **Upgrading from 1.0.0?** Check Power once after updating. If the old version restored the timer, choose ∞ again. Custom delays still require an awake Mac and an active connection.

### Equalizer and controls

- Going back keeps EQ edits in memory while the Sony channel stays connected. Restoring all ten bands to their original values unlocks preset selection.
- Use **Save as…** to copy a factory curve. Check the custom preset name on the save button before overwriting it.
- Find pause, reconnect and quit in **…**. The refresh arrows in Sources and Diagnostics only update those views. Selecting a source does not start playback.
- BGM rooms now appear below the listening modes. Language and login controls are more compact. Turning off gesture recovery hides its dependent settings without losing your choices.

### Installation

For Sony WH-1000XM6 on Apple Silicon Macs running macOS 14 or later. Quit XMDial, verify the ZIP against its matching SHA-256 file, then replace the app in Applications. Build 17 is signed ad hoc and has not been notarized by Apple. Follow [Apple’s instructions](https://support.apple.com/en-us/102445) if macOS cannot verify the developer.

[Installation and guides](https://kennardy.github.io/xmdial/#install) · [Source code](https://github.com/kennardy/xmdial/tree/v1.0.1) · [License](https://github.com/kennardy/xmdial/blob/v1.0.1/LICENSE) · [Report a problem](https://github.com/kennardy/xmdial/issues)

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
