# FocusShift

A lightweight macOS menu bar app for directional window focus switching, inspired by [Hyprland](https://hyprland.org/).

Navigate between windows using keyboard shortcuts — shift focus left, right, up, or down based on window position on screen. No mouse needed.

![macOS](https://img.shields.io/badge/macOS-15.7+-black?logo=apple)
![Swift](https://img.shields.io/badge/Swift-5-orange?logo=swift)
![License](https://img.shields.io/badge/license-MIT-blue)

## Features

- **Directional focus** — Move focus to the nearest window in any cardinal direction
- **Raise mode** — Bring buried windows to the front from behind overlapping windows
- **Wrap-around** — Focus wraps to the opposite edge when there's no window in the direction
- **Smart targeting** — Cross-axis weighting and proximity clustering ensure the right window is always picked
- **Customizable hotkeys** — Rebind all 8 actions from the Settings panel
- **Menu bar only** — Lives in the status bar, no dock icon

## Default Keybindings

| Action | Shortcut |
|--------|----------|
| Focus Left | `Ctrl + Cmd + Left` |
| Focus Right | `Ctrl + Cmd + Right` |
| Focus Up | `Ctrl + Cmd + Up` |
| Focus Down | `Ctrl + Cmd + Down` |
| Raise Left | `Shift + Ctrl + Cmd + Left` |
| Raise Right | `Shift + Ctrl + Cmd + Right` |
| Raise Up | `Shift + Ctrl + Cmd + Up` |
| Raise Down | `Shift + Ctrl + Cmd + Down` |

All keybindings can be customized in **Settings**.

## How It Works

When a hotkey is pressed, FocusShift:

1. Scans all visible, non-minimized, non-hidden application windows via the macOS Accessibility API
2. Identifies directional candidates from the currently focused window's center point
3. Scores candidates using a weighted distance formula that penalizes off-axis windows (so "focus right" picks the window directly to your right, not one that's diagonally closer)
4. Clusters nearby candidates and picks the frontmost window in the nearest cluster
5. Wraps around to the opposite screen edge if no candidate exists in the direction

**Raise mode** works similarly but skips the topmost candidate and brings up a window from a lower z-layer — useful for reaching windows buried under others.

## Requirements

- macOS 15.7 (Sequoia) or later
- **Accessibility permissions** — FocusShift needs to be added to System Settings > Privacy & Security > Accessibility. The app will prompt on first launch.

## Building

Open `FocusShift.xcodeproj` in Xcode and build (`Cmd + B`). No external dependencies.

```bash
# Or from the command line:
xcodebuild -scheme FocusShift -destination 'platform=macOS' build
```

## Running Tests

```bash
xcodebuild test -scheme FocusShift -destination 'platform=macOS'
```

Tests cover the core focus selection algorithm, keybinding mapping, value objects, and entity behavior — all pure domain logic with no system dependencies.

## Architecture

FocusShift follows Clean Architecture with four layers:

```
App/                 Entry point, DI container, menu bar setup
Application/         Use cases and protocol interfaces
Domain/              Entities, value objects, services (pure, no frameworks)
Infrastructure/      Accessibility API, Carbon hotkeys, UserDefaults persistence
Presentation/        SwiftUI settings view + view model
```

The domain layer has zero framework imports (beyond Foundation/CoreGraphics), making the core algorithm fully testable with plain structs.

## License

MIT
