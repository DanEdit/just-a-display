<p align="center">
  <img src="JustADisplay/Assets.xcassets/AppIcon.appiconset/icon_128x128@2x.png" width="128" alt="Just a Display icon">
</p>

<h1 align="center">Just a Display</h1>

<p align="center">
  A minimal macOS app that turns your Mac into a monitor for a USB/Thunderbolt capture card.<br>
  No buttons, no settings, no network. Just the picture.
</p>

---

## Features

- **Best quality automatically.** Picks the capture card's highest resolution, then the highest frame rate, and prefers uncompressed formats (e.g. YUV) over MJPEG.
- **Low latency.** Frames go straight from the card to the GPU via `AVCaptureVideoPreviewLayer`, without passing through app code.
- **Audio passthrough.** Plays the capture card's own audio. Microphones are never used.
- **Plug and play.** Detects when a capture card is connected or disconnected.
- **Full screen.** Double-click the picture.

## Privacy

Just a Display only talks to your capture card. It runs in the macOS App Sandbox, and these are **all** of its entitlements ([`JustADisplay.entitlements`](JustADisplay/JustADisplay.entitlements)):

| Entitlement | Why |
|---|---|
| `com.apple.security.app-sandbox` | Isolates the app from the rest of the system |
| `com.apple.security.device.camera` | Read the capture card's video |
| `com.apple.security.device.audio-input` | Read the capture card's audio |

There is no network entitlement, so the sandbox blocks all internet access. The app reads and writes no files. Only external video devices are used; built-in and Continuity cameras are ignored.

## Requirements

- macOS 14 Sonoma or later (Apple silicon or Intel)
- A UVC-compatible capture card (most USB capture cards, e.g. Elgato, AVerMedia, generic HDMI-to-USB sticks)

## Installation

1. Download the latest `Just-a-Display-x.y.zip` from [Releases](https://github.com/DanEdit/just-a-display/releases) and unzip it.
2. Move **Just a Display.app** to your Applications folder.
3. The app is not notarized by Apple, so on first launch macOS will block it. Open **System Settings › Privacy & Security** and click **Open Anyway**.
4. Allow camera and microphone access when asked. The microphone permission is required to receive the capture card's audio.

## Building from source

The project uses Xcode's new text-based project format, so a current version of Xcode is required.

- **In Xcode:** Open `Just a Display.xcodeproj`, select your team under *Signing & Capabilities* (or use *Sign to Run Locally*), and press ⌘R.
- **Release zip:** Run `Scripts/build-release.sh`. It creates a universal build in `build/`.

The app icon is drawn in code. To regenerate it, run `swift Scripts/make-icon.swift JustADisplay/Assets.xcassets/AppIcon.appiconset`.

## License

[MIT](LICENSE) © DanEdit
