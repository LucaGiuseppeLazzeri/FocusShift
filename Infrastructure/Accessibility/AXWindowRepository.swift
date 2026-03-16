//
//  AXWindowRepository.swift
//  FocusShift
//
//  Created by lucazade on 14/03/2026.
//

import ApplicationServices
import AppKit
import OSLog

// Private Apple API — needed to retrieve CGWindowID from an AXUIElement
@_silgen_name("_AXUIElementGetWindow")
private func _AXUIElementGetWindow(_ element: AXUIElement, _ windowID: UnsafeMutablePointer<CGWindowID>) -> AXError

final class AXWindowRepository: WindowRepositoryProtocol {

    func fetchWindows() -> [Window] {
        var windows: [Window] = []

        let runningApps = NSWorkspace.shared.runningApplications.filter {
            $0.activationPolicy == .regular && !$0.isHidden
        }

        let focusedWindowID = systemFocusedWindowID()
        let zOrderMap = windowZOrderMap()

        Logger.windows.debug("Scanning \(runningApps.count) running apps (focusedWindowID=\(focusedWindowID), zOrderMap has \(zOrderMap.count) entries)")

        for app in runningApps {
            let axApp = AXUIElementCreateApplication(app.processIdentifier)
            let appName = app.localizedName ?? ""
            let appWindows = fetchWindows(for: axApp, appName: appName, focusedWindowID: focusedWindowID, zOrderMap: zOrderMap)
            Logger.windows.debug("\(appName): \(appWindows.count) window(s)")
            windows.append(contentsOf: appWindows)
        }

        Logger.windows.info("fetchWindows complete — \(windows.count) total window(s)")
        return windows
    }

    /// Returns a map of CGWindowID → front-to-back index (0 = frontmost).
    private func windowZOrderMap() -> [CGWindowID: Int] {
        guard let windowList = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
            return [:]
        }
        var map: [CGWindowID: Int] = [:]
        for (index, info) in windowList.enumerated() {
            if let windowNumber = info[kCGWindowNumber as String] as? Int {
                map[CGWindowID(windowNumber)] = index
            }
        }
        return map
    }

    private func systemFocusedWindowID() -> CGWindowID {
        // Try the frontmost app first, then fall back to other regular apps
        // This handles cases where the frontmost app is an accessory (e.g. KeyCastr)
        // whose windows aren't in our regular-app window list
        let candidates: [NSRunningApplication]
        if let front = NSWorkspace.shared.frontmostApplication, front.activationPolicy == .regular {
            candidates = [front]
        } else {
            // Frontmost app isn't regular — find regular apps ordered by activation
            candidates = NSWorkspace.shared.runningApplications.filter {
                $0.activationPolicy == .regular && $0.isActive
            }
        }

        for app in candidates {
            let axApp = AXUIElementCreateApplication(app.processIdentifier)
            var value: CFTypeRef?
            let result = AXUIElementCopyAttributeValue(axApp, kAXFocusedWindowAttribute as CFString, &value)
            guard result == .success else { continue }

            let axWindow = value as! AXUIElement
            var windowID: CGWindowID = 0
            _ = _AXUIElementGetWindow(axWindow, &windowID)
            if windowID != 0 { return windowID }
        }

        return 0
    }

    func focusWindow(_ window: Window) {
        Logger.windows.info("Focusing window id=\(window.id) '\(window.title)' in \(window.appName)")

        guard let axWindow = findAXWindow(matchingID: window.id) else {
            Logger.windows.error("AXUIElement not found for window id=\(window.id)")
            return
        }

        // Raise the window to front
        AXUIElementPerformAction(axWindow, kAXRaiseAction as CFString)

        // Set focus within the app
        AXUIElementSetAttributeValue(axWindow, kAXMainAttribute as CFString, kCFBooleanTrue)

        let runningApps = NSWorkspace.shared.runningApplications
        if let app = runningApps.first(where: { $0.localizedName == window.appName }) {
            Logger.windows.debug("Activating app \(window.appName)")
            app.activate(options: .activateIgnoringOtherApps)
        } else {
            Logger.windows.warning("Could not find running app named '\(window.appName)' to activate")
        }
    }

    private func fetchWindows(for axApp: AXUIElement, appName: String, focusedWindowID: CGWindowID, zOrderMap: [CGWindowID: Int]) -> [Window] {
        var value: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(
            axApp,
            kAXWindowsAttribute as CFString,
            &value
        )

        guard result == .success,
              let axWindows = value as? [AXUIElement] else {
            return []
        }

        return axWindows.compactMap { axWindow in
            buildWindow(from: axWindow, appName: appName, focusedWindowID: focusedWindowID, zOrderMap: zOrderMap)
        }
    }

    private static let minimumWindowSize: CGFloat = 100

    private func buildWindow(
        from axWindow: AXUIElement,
        appName: String,
        focusedWindowID: CGWindowID,
        zOrderMap: [CGWindowID: Int]
    ) -> Window? {

        var titleValue: CFTypeRef?
        AXUIElementCopyAttributeValue(axWindow, kAXTitleAttribute as CFString, &titleValue)
        let title = (titleValue as? String) ?? ""

        var positionValue: CFTypeRef?
        AXUIElementCopyAttributeValue(axWindow, kAXPositionAttribute as CFString, &positionValue)
        var position: CGPoint = .zero
        if let positionValue {
            AXValueGetValue(positionValue as! AXValue, .cgPoint, &position)
        }

        var readSize: CFTypeRef?
        AXUIElementCopyAttributeValue(axWindow, kAXSizeAttribute as CFString, &readSize)
        var size: CGSize = .zero
        if let sizeValue = readSize {
            AXValueGetValue(sizeValue as! AXValue, .cgSize, &size)
        }

        guard size.width >= Self.minimumWindowSize, size.height >= Self.minimumWindowSize else {
            Logger.windows.debug("Skipping small window '\(title)' in \(appName) (\(size.width)x\(size.height))")
            return nil
        }

        var minimizedValue: CFTypeRef?
        AXUIElementCopyAttributeValue(axWindow, kAXMinimizedAttribute as CFString, &minimizedValue)
        if let minimized = minimizedValue as? Bool, minimized {
            Logger.windows.debug("Skipping minimized window '\(title)' in \(appName)")
            return nil
        }

        var windowID: CGWindowID = 0
        _AXUIElementGetWindow(axWindow, &windowID)

        guard windowID != 0 else {
            Logger.windows.debug("Skipping window with id=0 in \(appName)")
            return nil
        }

        let isFocused = (windowID == focusedWindowID)
        let zOrder = zOrderMap[windowID] ?? Int.max

        Logger.windows.debug("Built window id=\(windowID) '\(title)' \(appName) focused=\(isFocused) z=\(zOrder) frame=\(position.x),\(position.y) \(size.width)x\(size.height)")
        return Window(id: windowID, appName: appName, title: title, frame: CGRect(origin: position, size: size), isFocused: isFocused, zOrder: zOrder)
    }

    private func findAXWindow(matchingID targetID: CGWindowID) -> AXUIElement? {
        let runningApps = NSWorkspace.shared.runningApplications.filter {
            $0.activationPolicy == .regular
        }

        for app in runningApps {
            let axApp = AXUIElementCreateApplication(app.processIdentifier)

            var value: CFTypeRef?
            let result = AXUIElementCopyAttributeValue(
                axApp,
                kAXWindowsAttribute as CFString,
                &value
            )

            guard result == .success,
                  let axWindows = value as? [AXUIElement] else { continue }

            for axWindow in axWindows {
                var windowID: CGWindowID = 0
                _AXUIElementGetWindow(axWindow, &windowID)
                if windowID == targetID { return axWindow }
            }
        }

        return nil
    }
}
