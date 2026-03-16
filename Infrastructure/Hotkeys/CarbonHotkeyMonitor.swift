//
//  CarbonHotkeyMonitor.swift
//  FocusShift
//
//  Created by lucazade on 15/03/2026.
//

import Carbon
import Foundation
import OSLog

final class CarbonHotkeyMonitor: HotkeyMonitorProtocol {
    var onAction: ((KeybindingAction) -> Void)?

    private var actionMap: [UInt32: KeybindingAction] = [:]

    private var registeredHotKeys: [EventHotKeyRef] = []

    private var eventHandler: EventHandlerRef?

    private var nextHotkeyID: UInt32 = 1

    func register(keybindings: [KeybindingAction: Keybinding]) {
        Logger.hotkeys.info("Registering \(keybindings.count) hotkeys")
        installEventHandlerIfNeeded()

        for (action, keybinding) in keybindings {
            register(keybinding: keybinding, for: action)
        }
    }

    func unregisterAll() {
        Logger.hotkeys.info("Unregistering all hotkeys (\(self.registeredHotKeys.count) active)")
        for hotkeyRef in registeredHotKeys {
            UnregisterEventHotKey(hotkeyRef)
        }
        registeredHotKeys.removeAll()
        actionMap.removeAll()
        nextHotkeyID = 1
    }

    private func register(keybinding: Keybinding, for action: KeybindingAction) {
        let hotkeyID = nextHotkeyID
        nextHotkeyID += 1

        Logger.hotkeys.debug("Registering hotkey id=\(hotkeyID) action=\(action.rawValue) keyCode=\(keybinding.keyCode) modifiers=\(keybinding.modifierFlags)")

        // Build the Carbon EventHotKeyID struct
        // signature is a 4-byte OSType — we use 'FSFT' for FocusShift
        var carbonHotkeyID = EventHotKeyID()
        carbonHotkeyID.signature = 0x46534654 // 'FSFT' as OSType
        carbonHotkeyID.id = hotkeyID

        var hotkeyRef: EventHotKeyRef?

        let status = RegisterEventHotKey(
            keybinding.keyCode,
            keybinding.modifierFlags,
            carbonHotkeyID,
            GetApplicationEventTarget(),
            0,
            &hotkeyRef
        )

        guard status == noErr, let hotkeyRef else {
            Logger.hotkeys.error("Failed to register hotkey for \(action.rawValue) — Carbon status \(status)")
            return
        }

        Logger.hotkeys.info("Hotkey registered: \(action.rawValue) → id \(hotkeyID)")
        registeredHotKeys.append(hotkeyRef)
        actionMap[hotkeyID] = action
    }

    private func installEventHandlerIfNeeded() {
        guard eventHandler == nil else {
            Logger.hotkeys.debug("Event handler already installed — skipping")
            return
        }
        Logger.hotkeys.info("Installing Carbon event handler")

        var eventSpec = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let selfPointer = Unmanaged.passUnretained(self).toOpaque()

        InstallEventHandler(
            GetApplicationEventTarget(),
            {
                (_, event, userData) -> OSStatus in
                guard let userData else { return OSStatus(eventNotHandledErr) }
                let monitor = Unmanaged<CarbonHotkeyMonitor>
                    .fromOpaque(userData)
                    .takeUnretainedValue()
                return monitor.handleCarbonEvent(event)
            },
            1,
            &eventSpec,
            selfPointer,
            &eventHandler
        )
    }

    private func handleCarbonEvent(_ event: EventRef?) -> OSStatus {
        guard let event else { return OSStatus(eventNotHandledErr) }

        var hotkeyID = EventHotKeyID()
        let status = GetEventParameter(
            event,
            EventParamName(kEventParamDirectObject),
            EventParamType(typeEventHotKeyID),
            nil,
            MemoryLayout<EventHotKeyID>.size,
            nil,
            &hotkeyID
        )

        guard status == noErr else { return OSStatus(eventNotHandledErr) }

        guard let action = actionMap[hotkeyID.id] else {
            Logger.hotkeys.warning("Received hotkey id=\(hotkeyID.id) with no mapped action")
            return OSStatus(eventNotHandledErr)
        }

        Logger.hotkeys.info("Hotkey fired: \(action.rawValue)")
        DispatchQueue.main.async { [weak self] in self?.onAction?(action) }

        return noErr
    }

    deinit {
        unregisterAll()
        if let eventHandler {
            RemoveEventHandler(eventHandler)
        }
    }
}
