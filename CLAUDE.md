# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build and Run

```bash
# Build
swift build

# Run (records to timestamped file)
swift run

# Run with custom output filename
swift run tape output.mov

# Build release
swift build -c release
```

Stop recording with Ctrl+C.

## Architecture

This is a macOS CLI screen recorder using Swift 6 and ScreenCaptureKit.

**main.swift** - Entry point that parses arguments, sets up SIGINT handler for graceful stop, and runs the main loop.

**ScreenRecorder.swift** - Core recording logic:
- Uses `SCShareableContent` to enumerate displays
- Detects main screen via `NSScreen.main` and matches to `SCDisplay` by display ID
- Captures frames via `SCStream` with `SCStreamOutput` delegate
- Writes H.264 video to .MOV via `AVAssetWriter` pipeline

**Recording flow:**
1. Get shareable content and find the main display
2. Create `SCContentFilter` and `SCStreamConfiguration` (30fps, BGRA, cursor visible)
3. Set up `AVAssetWriter` with H.264 codec
4. Start `SCStream` capture, frames arrive in `StreamDelegate`
5. On Ctrl+C: stop stream, finalize writer, exit

## Requirements

- macOS 15+ (uses ScreenCaptureKit)
- Screen Recording permission (granted via System Settings > Privacy & Security)
