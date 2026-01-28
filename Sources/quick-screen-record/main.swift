import AppKit
import Foundation

// Initialize AppKit to ensure a stable WindowServer connection for capture.
let app = NSApplication.shared
app.setActivationPolicy(.prohibited)

// Disable stdout buffering
setbuf(stdout, nil)

// Parse command line arguments
let outputPath: String
var args = CommandLine.arguments.dropFirst()
if let first = args.first, !first.hasPrefix("-") {
    outputPath = first
} else {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd-HHmmss"
    let timestamp = formatter.string(from: Date())
    outputPath = "recording-\(timestamp).mov"
}

let outputURL = URL(fileURLWithPath: outputPath).absoluteURL

// Create recorder
let recorder = ScreenRecorder(outputURL: outputURL)

// Set up signal handler for Ctrl+C
signal(SIGINT) { _ in
    DispatchQueue.main.async {
        recorder.stop {
            print("")
            print("Recording saved to \(outputPath)")
            exit(0)
        }
    }
}

print("Starting screen recording...")
print("Output: \(outputPath)")
print("Press Ctrl+C to stop recording.")
print("")

// Start recording
recorder.start { error in
    if let error = error {
        print("Error: \(error.localizedDescription)")
        exit(1)
    }
}

// Run the main run loop (required for ScreenCaptureKit callbacks)
RunLoop.main.run()
