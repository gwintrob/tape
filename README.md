# tape

A simple CLI screen recorder for macOS using ScreenCaptureKit.

## Installation

```bash
brew install gwintrob/tap/tape
```

## Usage

```bash
# Record to timestamped file (e.g., recording-2025-01-23-143052.mov)
tape

# Record to specific file
tape output.mov
```

Stop recording with **Ctrl+C**.

## Requirements

- macOS 15+ (Sequoia)
- Screen Recording permission (System Settings > Privacy & Security > Screen Recording)

## Building from Source

```bash
# Clone the repo
git clone https://github.com/gwintrob/tape.git
cd tape

# Build
swift build -c release

# Run
.build/release/tape
```

## How It Works

tape uses Apple's ScreenCaptureKit framework to capture the main display at 30fps, encoding frames as H.264 video in a .MOV container.

## License

MIT
