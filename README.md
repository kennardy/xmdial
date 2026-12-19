<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/banner-dark.webp">
  <img src="docs/screenshots/banner-light.webp" width="100%" alt="XMDial — Sony WH-1000XM6 controls for Mac">
</picture>

<div align="center">

**[Download for Mac](https://kennardy.github.io/xmdial/#install)** · [Website](https://kennardy.github.io/xmdial/) · [Guides](https://kennardy.github.io/xmdial/#guides) · [Report a problem](https://github.com/kennardy/xmdial/issues) · [License](LICENSE)

**English**&nbsp; [Deutsch](README.de.md)&nbsp; [Español](README.es.md)&nbsp; [Français](README.fr.md)&nbsp; [Italiano](README.it.md)&nbsp; [Português (Brasil)](README.pt-BR.md)&nbsp; [हिन्दी](README.hi.md)&nbsp; [日本語](README.ja.md)&nbsp; [한국어](README.ko.md)&nbsp; [Русский](README.ru.md)&nbsp; [简体中文](README.zh-Hans.md)&nbsp; [繁體中文](README.zh-Hant.md)

</div>

# XMDial — Sony WH-1000XM6 controls for Mac

**Adjust your headphones without reaching for your phone.** XMDial is a free macOS menu bar app. Switch noise cancelling on or off, adjust ambient sound, tune the 10-band equalizer and choose which Multipoint device plays audio.

**Volume works, but double-tapping the right earcup won’t pause your music?** XMDial can recover missed play/pause commands, track skips and auto-pause on removal without reconnecting Bluetooth. [Troubleshoot play, pause and track skipping](https://kennardy.github.io/xmdial/touch-controls/)

<p align="center">
  <img src="docs/screenshots/en-home.png" width="328" alt="Sound controls in the Mac menu bar">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="site/assets/screens/en-gestures.webp">
    <img src="docs/screenshots/en-gesture.gif" width="328" alt="XMDial checks a double tap, sends play or pause, then handles a swipe to the next track.">
  </picture>
</p>

*The panels show sample data. The gesture history replays a double tap and a forward swipe.*

<details>
<summary>View the equalizer, listening history, Multipoint sources and power timer</summary>

<p align="center">
  <img src="site/assets/screens/en-eq.webp" width="328" alt="XMDial · Equalizer">
  <img src="site/assets/screens/en-stats.webp" width="328" alt="XMDial · Battery">
</p>
<p align="center">
  <img src="site/assets/screens/en-sources.webp" width="328" alt="XMDial · Sources">
  <img src="site/assets/screens/en-power.webp" width="328" alt="XMDial · Power">
</p>

</details>

<details>
<summary>How do I use head tracking with my player?</summary>

On macOS 14.2 or later, use your usual player. Choose all Mac audio or just the apps you want to hear in spatial audio. Select the XM6 as the stereo output and open Spatial Audio. Choose the apps first, then Head Tracked. Look straight ahead and click Recenter. Fixed works without a sensor. Choose Off to restore normal sound.

Drag Scene width to move L and R apart. The diagram shows the measured head angle. XMDial anticipates steady turns to reduce Bluetooth lag, but sudden changes can still lag behind.

Fixed widens the stereo image while keeping centered vocals in place. Mono stays unchanged. Tracking now waits for a steady signal and keeps calibration through brief dropouts. Above 50%, increasing the width gives instruments more separation.

In Audio calibration, measure the delay, adjust it manually or choose Use macOS to clear the saved value. Calibration helps predict head turns. It cannot reduce Bluetooth latency.

Includes alerts and calls routed to XM6. All sounds from each selected app are included.

<p align="center">
  <img src="site/assets/screens/en-spatial.webp" width="328" alt="XMDial · Spatial Audio">
</p>

</details>

If XMDial helps you, consider giving it a star on [GitHub](https://github.com/kennardy/xmdial).

## Before you install

1. Wear the headphones, select WH-1000XM6 as your Mac’s stereo output and play a track. If you use Multipoint, check which device is playing.
2. Try the Mac’s play/pause key, then double-tap the right earcup. If the key also fails, check which player macOS is controlling. If the earcup doesn’t respond at all, check the [touch controls](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001856848.html) in Sony | Sound Connect.
3. If only auto-pause fails, check the [wear sensor](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001861255.html) and enable pause on removal in Sound Connect.

If the earcup beeps but playback continues, open **Gestures** in XMDial and try again. **Via macOS** means XMDial saw a native command. **XMDial · Play / Pause** means XMDial sent the command. **No command sent** means XMDial held back, for example because the player state was unclear.

XMDial listens on Sony’s separate control channel. When the Mac appears to have lost its Bluetooth media control subscription (AVRCP), XMDial briefly waits for a native command to avoid sending it twice. It leaves the audio connection in place. Audio dropouts are a separate issue.

XMDial uses a heuristic to detect missing commands. It cannot catch every Bluetooth or player failure.

## Controls

| Open | What you can do |
| --- | --- |
| Main panel | Select ANC, Ambient or Off. Adjust ambient sound and voice focus. Switch Standard, BGM rooms or Cinema. Toggle Speak-to-Chat and DSEE Extreme. |
| Equalizer | Choose an available preset, adjust ten bands or bass, then save to a custom slot. Check the destination before saving. This replaces the curve in that slot on the headphones. |
| Sources | View connected devices and switch the playback source when Multipoint is active. |
| Gestures | Inspect the last three actions. Enable play/pause, track skipping and wear detection recovery. |
| Power | Set 1–1440 minutes after removal, restore Sony’s 15 minutes or use ∞ to disable automatic shutoff on the headphones. |
| Battery | See estimated play time, a weekly chart, sessions and totals for today, 7 and 30 days. |
| Settings | Follow macOS or pick one of 12 language options. Manage login, preview diagnostics and manually check GitHub Releases. |

## Compatibility

Requires Apple Silicon and macOS 14 or newer. The device profile matches the original Bluetooth name. Use the headphones as the default stereo output with a player that reports playback to macOS.

| Model | Status | Scope |
| --- | --- | --- |
| WH-1000XM6 | Official | Maintained by the author. Features depend on the replies from your headphones. |
| Other models | No profile | Passive diagnostics only for detected audio devices. No Sony control commands. |

**Community** means maintained by device owners. **Experimental** means partial or preliminary support. Official refers to this project. XMDial is independent of Sony and has no Sony endorsement.

## Install

Free for personal and work use. No account, ads, subscription or telemetry. You can [build from source](.github/CONTRIBUTING.md).

<details>
<summary>What’s new in 1.1.0</summary>

- On macOS 14.2 or later, use your usual player. Choose all Mac audio or just the apps you want to hear in spatial audio.
- Select the XM6 as the stereo output and open Spatial Audio. Choose the apps first, then Head Tracked. Look straight ahead and click Recenter. Fixed works without a sensor. Choose Off to restore normal sound.
- Drag Scene width to move L and R apart. The diagram shows the measured head angle. XMDial anticipates steady turns to reduce Bluetooth lag, but sudden changes can still lag behind.
- Fixed widens the stereo image while keeping centered vocals in place. Mono stays unchanged. Tracking now waits for a steady signal and keeps calibration through brief dropouts. Above 50%, increasing the width gives instruments more separation.
- In Audio calibration, measure the delay, adjust it manually or choose Use macOS to clear the saved value. Calibration helps predict head turns. It cannot reduce Bluetooth latency.

</details>

1. Download `XMDial-1.1.0-macOS-arm64.zip` and its `.sha256` file from [Releases](https://github.com/kennardy/xmdial/releases). In the download directory, run `shasum -a 256 -c XMDial-1.1.0-macOS-arm64.zip.sha256`. Stop if it fails.
2. Quit the previous version, unzip the archive and move **XMDial.app** into Applications.
3. The app is signed ad hoc and has no Apple notarization. If macOS cannot verify the developer, first try opening the app. If you trust the download, follow [Apple’s instructions](https://support.apple.com/en-us/102445) in **System Settings → Privacy & Security → Open Anyway**. Keep Gatekeeper enabled. Do not override malware or damage warnings.
4. Allow Bluetooth, connect the headphones normally and click the headphones icon in the menu bar. Choose **Gestures** to see how a command was handled.

Upgrading from the local 0.6.0 build? The first recognized pair inherits unassigned local history and gesture preferences. Timer preferences keep their existing per-pair keys. The public bundle has a new identifier. Check login items and grant Bluetooth access again if prompted.

## Guides

- [Sony Sound Connect alternatives for Mac](https://kennardy.github.io/xmdial/sony-sound-connect-mac/)
- [Adjust the ten-band equalizer](https://kennardy.github.io/xmdial/equalizer/)
- [Noise cancelling and ambient sound](https://kennardy.github.io/xmdial/noise-cancelling/)
- [Change the auto power-off timer](https://kennardy.github.io/xmdial/auto-power-off/)
- [Switch between Mac and iPhone](https://kennardy.github.io/xmdial/multipoint/)

<a name="privacy"></a>

## Permissions and privacy

**Spatial Audio** — Requires system audio access. Sound and motion stay in memory on this Mac. XMDial uses the built-in microphone for about four seconds only when you start an automatic measurement. It never saves or sends audio and never uses the camera. Processing starts off. The app list and selection stay in memory until you quit. Selecting a browser includes its tabs. Some protected streams and separate audio processes may be unavailable. If calibrated, the output delay is stored locally for that pair of headphones and sample rate.

Bluetooth access lets XMDial use an already connected headset. To check for duplicate commands it reads filtered local Bluetooth events for the preceding six hours and then live events. It uses the private MediaRemote API to control the current player. macOS updates can affect both mechanisms.

Listening time counts while the headphones are worn, the Mac is the stereo source and playback is reported. XMDial stores session intervals for the last 30 days and recent battery drain estimates locally per pair. It does not keep track titles. **Settings → Diagnostics** previews exactly what you can copy or save. It excludes device addresses, names of paired devices, serial numbers, personal paths and raw logs. Review any extra information before posting an issue.

The app contacts GitHub only when you request an update check or follow a link. Checking sends a public releases request to GitHub, which can see your IP address. Only newer stable releases are offered. Nothing installs automatically.

## Build and test

Install Xcode Command Line Tools with Swift 6.1 or later and Python 3. Use an Apple Silicon Mac. From the repository root run

```sh
scripts/test.sh
scripts/build.sh
scripts/package.sh v1.1.0
```

The app, ZIP and checksum are in `.build/`. No external Swift packages are needed. Tests use synthetic frames and isolated preferences. To regenerate the original icons, run `swift scripts/Artwork.swift` and `iconutil -c icns .build/XMDial.iconset -o Sources/Resources/XMDial.icns`.

## FAQ

**Why did the player ignore a swipe?** Check the stereo output, permissions, factory device name and active Multipoint source. Close other Sony controllers. Choose **… → Reconnect Sony channel** in XMDial. During calls and uncertain player states XMDial skips commands to avoid duplicates.

**Will playback resume when I put the headphones back on?** If enabled, XMDial only resumes playback within two minutes of a pause it issued itself.

**Will the timer run with the lid closed?** Custom intervals need an awake Mac and an active connection. For longer intervals XMDial temporarily disables Sony’s timer and attempts to restore it before shutoff or when stopped. After a sudden disconnect check the setting again. The ∞ choice persists on the headphones without the Mac.

**How accurate is the forecast?** It starts with [Sony’s AAC figures](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001856818.html) and learns from measured drain. Processing, settings and short sessions can affect it.

[Troubleshooting](docs/troubleshooting.md) · [Architecture](docs/architecture.md) (in Russian)

## Help improve XMDial

Have a different pair of Sony headphones? Tell us the model, firmware version and which features you can test. No coding required.

We welcome pull requests for new headphone models, bug fixes and improvements to the interface, translations and documentation.

Before we merge your changes, you must agree to commercial use of your contribution without revenue sharing. [CLA 1.0 (EN)](CLA.md)

[Suggest a model](https://github.com/kennardy/xmdial/issues/new?template=device_support.yml) · [Add a device profile (RU)](docs/adding-device-support.md) · [How to contribute](.github/CONTRIBUTING.md)

## License and contribution terms

[XMDial Community License 1.1 (EN)](LICENSE) · source-available · [CLA 1.0 (EN)](CLA.md) · [xmdial@icloud.com](mailto:xmdial@icloud.com)

This version is free to use at home and at work. You may distribute free forks with complete corresponding source, credit and the same terms. Sales, paid access, embedding the code in other products and closed-source editions require separate written permission.

Under the CLA, contributors keep their copyright and allow the creator of XMDial to use their work in proprietary releases, paid features and subscriptions. The agreement provides no royalties or share of revenue.

This is a summary. The full English texts govern.

See [third-party notices](THIRD_PARTY_NOTICES.md) and [security reporting](SECURITY.md).
