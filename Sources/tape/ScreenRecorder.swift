import AVFoundation
import CoreGraphics
import ScreenCaptureKit

final class ScreenRecorder: @unchecked Sendable {
    private let outputURL: URL
    private var stream: SCStream?
    private var assetWriter: AVAssetWriter?
    private var videoInput: AVAssetWriterInput?
    private var adaptor: AVAssetWriterInputPixelBufferAdaptor?
    private var startTime: CMTime?
    private(set) var isRecording = false
    private(set) var isStopped = false
    private let queue = DispatchQueue(label: "com.quick-screen-record.writer")
    private var frameCount = 0
    private var streamDelegate: StreamDelegate?

    init(outputURL: URL) {
        self.outputURL = outputURL
    }

    func start(completion: @escaping @Sendable (Error?) -> Void) {
        SCShareableContent.getExcludingDesktopWindows(false, onScreenWindowsOnly: false) { [weak self] content, error in
            guard let self = self else { return }

            if let error = error {
                completion(error)
                return
            }

            guard let content = content else {
                completion(DisplayError.noDisplaysAvailable)
                return
            }

            do {
                let display = try self.findMainDisplay(from: content)
                try self.setupRecording(display: display, completion: completion)
            } catch {
                completion(error)
            }
        }
    }

    private func findMainDisplay(from content: SCShareableContent) throws -> SCDisplay {
        let mainDisplayID = CGMainDisplayID()
        if let display = content.displays.first(where: { $0.displayID == mainDisplayID }) {
            return display
        }

        guard let firstDisplay = content.displays.first else {
            throw DisplayError.noDisplaysAvailable
        }
        return firstDisplay
    }

    private func setupRecording(display: SCDisplay, completion: @escaping @Sendable (Error?) -> Void) throws {
        // Configure stream
        let filter = SCContentFilter(display: display, excludingWindows: [])
        let config = SCStreamConfiguration()
        config.width = display.width
        config.height = display.height
        config.minimumFrameInterval = CMTime(value: 1, timescale: 30) // 30 fps
        config.pixelFormat = kCVPixelFormatType_32BGRA
        config.showsCursor = true

        // Set up asset writer
        assetWriter = try AVAssetWriter(outputURL: outputURL, fileType: .mov)

        let videoSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: display.width,
            AVVideoHeightKey: display.height
        ]

        videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        videoInput?.expectsMediaDataInRealTime = true

        let sourcePixelBufferAttributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: display.width,
            kCVPixelBufferHeightKey as String: display.height
        ]

        adaptor = AVAssetWriterInputPixelBufferAdaptor(
            assetWriterInput: videoInput!,
            sourcePixelBufferAttributes: sourcePixelBufferAttributes
        )

        assetWriter?.add(videoInput!)
        assetWriter?.startWriting()
        assetWriter?.startSession(atSourceTime: .zero)

        // Create and start stream
        streamDelegate = StreamDelegate(recorder: self)
        stream = SCStream(filter: filter, configuration: config, delegate: streamDelegate)
        try stream?.addStreamOutput(streamDelegate!, type: .screen, sampleHandlerQueue: queue)

        let width = display.width
        let height = display.height
        stream?.startCapture { [weak self] error in
            guard let self = self else { return }
            if let error = error {
                completion(error)
                return
            }
            self.isRecording = true
            print("Recording started (display: \(width)x\(height))")
            completion(nil)
        }
    }

    func stop(completion: @escaping @Sendable () -> Void) {
        guard isRecording else {
            completion()
            return
        }
        isRecording = false

        stream?.stopCapture { [weak self] error in
            guard let self = self else { return }

            if let error = error {
                print("Warning: Error stopping capture: \(error.localizedDescription)")
            }

            self.videoInput?.markAsFinished()
            self.assetWriter?.finishWriting {
                self.stream = nil
                print("Recording stopped (\(self.frameCount) frames captured)")
                self.isStopped = true
                completion()
            }
        }
    }

    func processFrame(_ sampleBuffer: CMSampleBuffer) {
        guard isRecording else { return }
        guard let videoInput = videoInput, videoInput.isReadyForMoreMediaData else { return }
        guard let imageBuffer = sampleBuffer.imageBuffer else { return }

        let timestamp = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)

        if startTime == nil {
            startTime = timestamp
        }

        let presentationTime = CMTimeSubtract(timestamp, startTime!)
        if adaptor?.append(imageBuffer, withPresentationTime: presentationTime) == true {
            frameCount += 1
        }
    }
}

// Stream delegate to handle incoming frames
final class StreamDelegate: NSObject, SCStreamDelegate, SCStreamOutput, @unchecked Sendable {
    private let recorder: ScreenRecorder

    init(recorder: ScreenRecorder) {
        self.recorder = recorder
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .screen else { return }
        recorder.processFrame(sampleBuffer)
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        print("Stream stopped with error: \(error.localizedDescription)")
        recorder.stop {}
    }
}

enum DisplayError: Error, LocalizedError {
    case noDisplaysAvailable

    var errorDescription: String? {
        switch self {
        case .noDisplaysAvailable:
            return "No displays available for recording"
        }
    }
}
