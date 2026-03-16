//
//  AppDelegate.swift
//  FocusShift
//
//  Created by lucazade on 15/03/2026.
//

import AppKit
import OSLog

final class AppDelegate: NSObject, NSApplicationDelegate {

    
    let container = AppContainer()
    
    private var statusItem: NSStatusItem?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        Logger.app.info("FocusShift launching")
        setupStatusItem()
        checkAccessibilityPermissions()
        container.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        Logger.app.info("FocusShift terminating")
        container.stop()
    }
    
    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        
        if let button = statusItem?.button {
            button.image = NSImage(
                systemSymbolName: "arrow.left.arrow.right",
                accessibilityDescription: "FocusShift"
            )
        }
        
        let menu = NSMenu()
        
        let settingsItem = NSMenuItem(
            title: "Settings...",
            action: #selector(openSettings),
            keyEquivalent: ","
        )
        settingsItem.target = self
        menu.addItem(settingsItem)
        
        menu.addItem(.separator())
        
        menu.addItem(NSMenuItem(
            title: "Quit FocusShift",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
        )
        
        statusItem?.menu = menu
    }
        
    @objc private func openSettings() {
        Logger.app.debug("Opening settings window")
        NSApp.activate(ignoringOtherApps: true)
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
    }
    
    @discardableResult
    private func checkAccessibilityPermissions() -> Bool {
        let trusted = AXIsProcessTrustedWithOptions(nil)
        Logger.app.debug("Accessibility trusted: \(trusted)")

        if !trusted {
            Logger.app.warning("Accessibility not granted — showing alert")
            showAccessibilityAlert()
        }

        return trusted
    }

    private func showAccessibilityAlert() {
        NSApp.activate(ignoringOtherApps: true)

        let alert = NSAlert()
        alert.messageText = "FocusShift needs Accessibility access"
        alert.informativeText = "To switch window focus with hotkeys, FocusShift must be added to System Settings → Privacy & Security → Accessibility.\n\nClick Open Settings, enable FocusShift, then relaunch the app."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Open Settings")
        alert.addButton(withTitle: "Later")

        if alert.runModal() == .alertFirstButtonReturn {
            let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
            NSWorkspace.shared.open(url)
        }
    }
    
}
