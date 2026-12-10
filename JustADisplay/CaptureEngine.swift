import AVFoundation

/// Owns the `AVCaptureSession` and performs all session work on a private serial queue,
/// because starting/reconfiguring a capture session blocks.
nonisolated final class CaptureEngine: @unchecked Sendable {
    let session = AVCaptureSession()

    private let queue = DispatchQueue(label: "CaptureEngine.session")
    private var videoInput: AVCaptureDeviceInput?
    private var audioInput: AVCaptureDeviceInput?
    /// Plays the captured audio directly to the system output (lowest latency path on macOS).
    private let audioOutput = AVCaptureAudioPreviewOutput()

    init() {
        audioOutput.volume = 1
        queue.async { [self] in
            session.beginConfiguration()
            if session.canAddOutput(audioOutput) {
                session.addOutput(audioOutput)
            }
            session.commitConfiguration()
        }
    }

    /// Switches to the given video device (or none) and puts it into its best format.
    func setVideoDevice(id: String?) async {
        await perform { [self] in
            session.beginConfiguration()
            if let videoInput {
                session.removeInput(videoInput)
                self.videoInput = nil
            }

            // On macOS the session may pick its own format when the topology changes.
            // Holding the configuration lock until the session runs keeps our format.
            var lockedDevice: AVCaptureDevice?
            if let id,
               let device = AVCaptureDevice(uniqueID: id),
               let input = try? AVCaptureDeviceInput(device: device),
               session.canAddInput(input) {
                session.addInput(input)
                videoInput = input
                if (try? device.lockForConfiguration()) != nil {
                    lockedDevice = device
                    Self.applyBestFormat(to: device)
                }
            }
            session.commitConfiguration()
            updateRunningState()
            lockedDevice?.unlockForConfiguration()
        }
    }

    func setAudioDevice(id: String?) async {
        await perform { [self] in
            session.beginConfiguration()
            if let audioInput {
                session.removeInput(audioInput)
                self.audioInput = nil
            }
            if let id,
               let device = AVCaptureDevice(uniqueID: id),
               let input = try? AVCaptureDeviceInput(device: device),
               session.canAddInput(input) {
                session.addInput(input)
                audioInput = input
            }
            session.commitConfiguration()
            updateRunningState()
        }
    }

    func stop() {
        queue.async { [self] in
            if session.isRunning { session.stopRunning() }
        }
    }

    // MARK: - Private

    private func updateRunningState() {
        let hasInput = videoInput != nil || audioInput != nil
        if hasInput && !session.isRunning {
            session.startRunning()
        } else if !hasInput && session.isRunning {
            session.stopRunning()
        }
    }

    private func perform(_ work: @escaping @Sendable () -> Void) async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            queue.async {
                work()
                continuation.resume()
            }
        }
    }

    /// Picks the best format: highest resolution, then highest frame rate, then uncompressed
    /// over compressed (e.g. YUV over MJPEG). The device must already be locked for configuration.
    private static func applyBestFormat(to device: AVCaptureDevice) {
        let compressed: Set<FourCharCode> = [kCMVideoCodecType_JPEG, kCMVideoCodecType_JPEG_OpenDML,
                                             kCMVideoCodecType_H264, kCMVideoCodecType_HEVC]

        let candidates = device.formats.flatMap { format -> [(AVCaptureDevice.Format, AVFrameRateRange)] in
            guard format.mediaType == .video else { return [] }
            return format.videoSupportedFrameRateRanges.map { (format, $0) }
        }

        let best = candidates.max { a, b in
            let dimsA = CMVideoFormatDescriptionGetDimensions(a.0.formatDescription)
            let dimsB = CMVideoFormatDescriptionGetDimensions(b.0.formatDescription)
            let pixelsA = Int(dimsA.width) * Int(dimsA.height)
            let pixelsB = Int(dimsB.width) * Int(dimsB.height)
            if pixelsA != pixelsB { return pixelsA < pixelsB }

            let fpsA = a.1.maxFrameRate.rounded(), fpsB = b.1.maxFrameRate.rounded()
            if fpsA != fpsB { return fpsA < fpsB }

            let isCompressedA = compressed.contains(CMFormatDescriptionGetMediaSubType(a.0.formatDescription))
            let isCompressedB = compressed.contains(CMFormatDescriptionGetMediaSubType(b.0.formatDescription))
            return isCompressedA && !isCompressedB
        }

        guard let (format, range) = best else { return }
        device.activeFormat = format
        device.activeVideoMinFrameDuration = range.minFrameDuration
        device.activeVideoMaxFrameDuration = range.minFrameDuration
    }
}
