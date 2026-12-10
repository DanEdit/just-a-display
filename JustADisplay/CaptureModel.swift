import AVFoundation
import Observation

/// Finds the connected capture card (and its audio) and keeps watching for hot-plug events.
/// Only external USB/Thunderbolt video devices are considered – no built-in or Continuity cameras,
/// and no microphones.
@Observable
final class CaptureModel {
    let engine = CaptureEngine()

    private(set) var permissionDenied = false
    private(set) var videoDeviceID: String?
    private var audioDeviceID: String?

    func start() async {
        let videoAllowed = await AVCaptureDevice.requestAccess(for: .video)
        // Needed to receive the capture card's own audio stream.
        _ = await AVCaptureDevice.requestAccess(for: .audio)
        guard videoAllowed else {
            permissionDenied = true
            return
        }

        refreshDevices()

        await withTaskGroup(of: Void.self) { group in
            for name in [AVCaptureDevice.wasConnectedNotification, AVCaptureDevice.wasDisconnectedNotification] {
                group.addTask { @MainActor [weak self] in
                    for await _ in NotificationCenter.default.notifications(named: name) {
                        self?.refreshDevices()
                    }
                }
            }
        }
    }

    // MARK: - Private

    private func refreshDevices() {
        let videoDevices = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.external],
            mediaType: .video,
            position: .unspecified
        ).devices

        // Keep the current card if it is still connected, otherwise take the first one.
        let video = videoDevices.first { $0.uniqueID == videoDeviceID } ?? videoDevices.first
        if video?.uniqueID != videoDeviceID {
            videoDeviceID = video?.uniqueID
            let id = videoDeviceID
            Task { await engine.setVideoDevice(id: id) }
        }

        let audio = video.flatMap(matchingAudioDevice(for:))
        if audio?.uniqueID != audioDeviceID {
            audioDeviceID = audio?.uniqueID
            let id = audioDeviceID
            Task { await engine.setAudioDevice(id: id) }
        }
    }

    /// Capture cards expose their audio as a separate device with the same model or a similar name
    /// (e.g. "Elgato HD60 X"). Returns nil if there is no such device – a microphone is never used.
    private func matchingAudioDevice(for video: AVCaptureDevice) -> AVCaptureDevice? {
        let audioDevices = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.external, .microphone],
            mediaType: .audio,
            position: .unspecified
        ).devices

        let videoName = video.localizedName.lowercased()
        let videoWords = Set(videoName.split(separator: " ").filter { $0.count > 2 })

        return audioDevices.first { audio in
            let audioName = audio.localizedName.lowercased()
            if audio.modelID == video.modelID { return true }
            if audioName.contains(videoName) || videoName.contains(audioName) { return true }
            let audioWords = Set(audioName.split(separator: " ").filter { $0.count > 2 })
            return !videoWords.isDisjoint(with: audioWords)
        }
    }
}
