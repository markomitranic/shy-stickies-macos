# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build Commands

```bash
make        # Build the app bundle (build/ShyStickies.app)
make run    # Build and open the app
make clean  # Remove build directory
make install # Copy ShyStickies.app to /Applications/
```

No Xcode project or Swift Package Manager — the app compiles directly with `swiftc` via the Makefile. Target is `arm64-apple-macosx26.0` (macOS Tahoe only). There are no tests or linter configured.

## Architecture

Shy Stickies is a minimal macOS menu bar app that toggles the Stickies app (launch/quit). It runs as an LSUIElement (no Dock icon, no windows).

**Entry point** (`Sources/main.swift`): Creates `NSApplication` with `.accessory` activation policy and starts the run loop.

**AppDelegate** (`Sources/AppDelegate.swift`): Owns the `NSStatusItem` (menu bar icon). Left-click toggles Stickies visibility (launches or quits the app), right-click shows a Quit context menu. The icon is drawn programmatically with `NSBezierPath` — a sticky note character peeking over a wall when Stickies is running, just hands gripping the wall when Stickies is not running. The sticky note has a folded corner, eyes, and a smile.

**StickiesManager** (`Sources/StickiesManager.swift`): Manages the Stickies app lifecycle. Checks if Stickies is running via `NSWorkspace.shared.runningApplications`, launches via `NSWorkspace.openApplication`, quits via `NSRunningApplication.terminate()`. Observes `NSWorkspace.didLaunchApplicationNotification` and `NSWorkspace.didTerminateApplicationNotification` to stay in sync with the Stickies app state.
