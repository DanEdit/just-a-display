<p align="center">
  <img src="JustADisplay/Assets.xcassets/AppIcon.appiconset/icon_128x128@2x.png" width="128" alt="Just a Display Icon">
</p>

<h1 align="center">Just a Display</h1>

<p align="center">
  Eine minimalistische macOS-App, die deinen Mac zum Monitor für eine USB-/Thunderbolt-Capture-Card macht.<br>
  Keine Buttons, keine Einstellungen, kein Netzwerk. Nur das Bild.
</p>

---

## Funktionen

- **Automatisch beste Qualität.** Wählt die höchste Auflösung der Capture Card, dann die höchste Bildrate, und bevorzugt unkomprimierte Formate (z. B. YUV) gegenüber komprimierten (z. B. MJPEG).
- **Geringe Latenz.** Die Bilder gehen über `AVCaptureVideoPreviewLayer` direkt von der Karte zur GPU, ohne durch App-Code zu laufen.
- **Ton-Durchleitung.** Spielt den Ton des Audiogeräts ab, das zur Capture Card gehört (siehe [Geräteauswahl](#geräteauswahl)).
- **Plug and Play.** Erkennt automatisch, wenn eine Capture Card angesteckt oder abgezogen wird.
- **Vollbild.** Doppelklick auf das Bild.

## Geräteauswahl

- **Video:** Verwendet wird das erste externe Videogerät (USB/Thunderbolt). Das kann eine Capture Card, aber auch eine externe USB-Webcam sein. Eingebaute Kameras und Continuity-Kameras werden ignoriert. Solange das aktuelle Gerät angeschlossen bleibt, wird nicht gewechselt.
- **Audio:** Capture Cards melden ihren Ton als eigenes Audiogerät. Die App sucht unter den externen Audiogeräten und Mikrofonen eines, das zum Videogerät passt: gleiche Modell-ID, ein Gerätename enthält den anderen, oder beide Namen teilen ein Wort mit mehr als zwei Buchstaben (z. B. „Elgato“). Gibt es kein passendes Gerät, bleibt die App stumm. Hat ein Mikrofon zufällig einen passenden Namen, wird es verwendet.

## Datenschutz

Just a Display läuft in der macOS App Sandbox. Das sind **alle** Berechtigungen der App ([`JustADisplay.entitlements`](JustADisplay/JustADisplay.entitlements)):

| Berechtigung | Wozu |
|---|---|
| `com.apple.security.app-sandbox` | Isoliert die App vom Rest des Systems |
| `com.apple.security.device.camera` | Bild der Capture Card lesen |
| `com.apple.security.device.audio-input` | Ton der Capture Card lesen |

Es gibt keine Netzwerk-Berechtigung, die Sandbox blockiert also jeden Internetzugriff. Die App liest und schreibt keine Dateien.

## Voraussetzungen

- macOS 14 Sonoma oder neuer (Apple Silicon oder Intel)
- Eine UVC-kompatible Capture Card (die meisten USB-Capture-Cards, z. B. Elgato, AVerMedia, einfache HDMI-zu-USB-Sticks)

## Installation

1. Lade die neueste `Just-a-Display-x.y.zip` unter [Releases](https://github.com/DanEdit/just-a-display/releases) herunter und entpacke sie.
2. Verschiebe **Just a Display.app** in deinen Programme-Ordner.
3. Die App ist nicht von Apple notarisiert, daher blockiert macOS sie beim ersten Start. Öffne **Systemeinstellungen › Datenschutz & Sicherheit** und klicke auf **Trotzdem öffnen**.
4. Erlaube den Zugriff auf Kamera und Mikrofon, wenn danach gefragt wird. Die Mikrofon-Berechtigung ist nötig, um den Ton der Capture Card zu empfangen.

## Selbst bauen

Das Projekt verwendet das neue textbasierte Projektformat von Xcode, daher wird eine aktuelle Xcode-Version benötigt.

- **In Xcode:** Öffne `Just a Display.xcodeproj`, wähle unter *Signing & Capabilities* dein Team (oder *Sign to Run Locally*) und drücke ⌘R.
- **Release-Zip:** Führe `Scripts/build-release.sh` aus. Das Skript erstellt einen Universal-Build in `build/`.

Das App-Icon wird per Code gezeichnet. Zum Neu-Erzeugen: `swift Scripts/make-icon.swift JustADisplay/Assets.xcassets/AppIcon.appiconset`.

## Lizenz

[MIT](LICENSE) © DanEdit
