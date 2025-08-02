# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**BeOn** is a macOS application built with **SwiftUI**, aiming to support **remote workers** in coping with **isolation, distraction, demotivation, and burnout**.

The app is designed to be **simple**, **frictionless**, and **effective**, helping users stay focused, emotionally balanced, and connected in a remote work context.

BeOn is the first step in a broader mental well-being ecosystem (alongside related projects like BeSafe and BeMore).

---

## Platform

- Target: **macOS**
- Language: **Swift**
- UI Framework: **SwiftUI**
- Test Framework: **Swift Testing** (`import Testing`) — no XCTest

## Architecture

- **Main App**: `BeOn/BeOnApp.swift` - Entry point using SwiftUI's `@main` App protocol
- **UI**: `BeOn/ContentView.swift` - Primary view using SwiftUI declarative syntax
- **Tests**: 
  - `BeOnTests/` - Unit tests using Swift Testing framework
  - `BeOnUITests/` - UI tests for end-to-end testing
- **Assets**: `BeOn/Assets.xcassets/` - App icons, colors, and other visual assets

---

## Development Philosophy

- Minimalist design, clean UX
- Modular Swift code, focused on testability
- Emphasis on **user emotional experience**
- Preference for **native tools** — no 3rd-party analytics or SDKs
- All logic and storage to remain **local-first**, privacy-conscious

## Development Commands

### Building
```bash
# Build the project
xcodebuild -scheme BeOn -configuration Debug build

# Clean build
xcodebuild -scheme BeOn clean build
```

### Testing
```bash
# Run all tests (unit + UI)
xcodebuild -scheme BeOn -destination 'platform=macOS' test

# Run only unit tests
xcodebuild -scheme BeOn -destination 'platform=macOS' -only-testing BeOnTests test

# Run only UI tests
xcodebuild -scheme BeOn -destination 'platform=macOS' -only-testing BeOnUITests test
```

### Running
The app can be run through Xcode or using command line:
```bash
# Run app in macOS debug mode
xcodebuild -scheme BeOn -destination 'platform=macOS' -configuration Debug
```

## Key Files
Key Files
- `BeOn/BeOnApp.swift` — macOS app entry point
- `BeOn/ContentView.swift` — UI container for initial app logic
- `BeOn/BeOn.entitlements` — Entitlements (e.g., notifications, file access)
- `BeOn.xcodeproj/project.pbxproj — Xcode project settings
- Tests use the Swift Testing framework (not XCTest)

## Testing Framework

The project uses Swift Testing framework (`import Testing`) rather than the traditional XCTest framework. Tests are written using the `@Test` attribute and `#expect(...)` for assertions.

Example:
```swift
@Test
func testExample() {
    let result = add(2, 3)
    #expect(result == 5)
}
```

