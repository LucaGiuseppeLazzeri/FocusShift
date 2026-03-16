//
//  ShiftFocusUseCase.swift
//  FocusShift
//
//  Created by lucazade on 15/03/2026.
//

import CoreGraphics
import Foundation
import OSLog

final class ShiftFocusUseCase {
    
    private let windowRepository: WindowRepositoryProtocol
    private let hotkeyMonitor: HotkeyMonitorProtocol
    private let keybindingStore: KeybindingStoreProtocol
    private let focusService: FocusService
    
    private var keybindingMap: KeybindingMap
    
    init(
        windowRepository: WindowRepositoryProtocol,
        hotkeyMonitor: HotkeyMonitorProtocol,
        keybindingStore: KeybindingStoreProtocol,
        focusService: FocusService = FocusService()
    ) {
        self.windowRepository = windowRepository
        self.hotkeyMonitor = hotkeyMonitor
        self.keybindingStore = keybindingStore
        self.focusService = focusService
        self.keybindingMap = keybindingStore.load()
    }
    func start() {
        Logger.focus.info("ShiftFocusUseCase starting")
        hotkeyMonitor.onAction = { [weak self] action in
            self?.handleAction(action)
        }
        hotkeyMonitor.register(keybindings: keybindingMap.allMappings())
    }

    func stop() {
        Logger.focus.info("ShiftFocusUseCase stopping")
        hotkeyMonitor.unregisterAll()
    }
    
    func updateKeyBinding(_ keybinding: Keybinding, for action: KeybindingAction) {
        keybindingMap.assign(keybinding, to: action)
        keybindingStore.save(keybindingMap)
        
        hotkeyMonitor.unregisterAll()
        hotkeyMonitor.register(keybindings: keybindingMap.allMappings())
        
    }
    
    func currentKeybindingMap() -> KeybindingMap {
        keybindingMap
    }
    
    private func handleAction(_ action: KeybindingAction) {
        Logger.focus.info("Action received: \(action.rawValue) → direction \(String(describing: action.direction)) raises=\(action.raises)")

        let windows = windowRepository.fetchWindows()
        Logger.focus.debug("Found \(windows.count) window(s) to consider")

        guard let target = focusService.nextWindow(from: windows, in: action.direction, raises: action.raises) else {
            Logger.focus.warning("No target window found for \(action.rawValue)")
            return
        }

        Logger.focus.info("Shifting focus to '\(target.title)' (\(target.appName))")
        windowRepository.focusWindow(target)
    }
    

}
