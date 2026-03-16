//
//  AppContainer.swift
//  FocusShift
//
//  Created by lucazade on 15/03/2026.
//

import Foundation

final class AppContainer {
    private let windowRepository: WindowRepositoryProtocol
    private let hotkeyMonitor: HotkeyMonitorProtocol
    private let keybindingStore: KeybindingStoreProtocol

    let shiftFocusUseCase: ShiftFocusUseCase
    let configureKeybindingsUseCase: ConfigureKeybindingsUseCase
    
    init() {
        let windowRepository = AXWindowRepository()
        let hotkeyMonitor = CarbonHotkeyMonitor()
        let keybindingStore = UserDefaultsKeybindingStore()

        self.windowRepository = windowRepository
        self.hotkeyMonitor = hotkeyMonitor
        self.keybindingStore = keybindingStore

        self.shiftFocusUseCase = ShiftFocusUseCase(
            windowRepository: windowRepository,
            hotkeyMonitor: hotkeyMonitor,
            keybindingStore: keybindingStore
        )

        self.configureKeybindingsUseCase = ConfigureKeybindingsUseCase(
            keybindingStore: keybindingStore,
            onKeybindingsChanged: { newMappings in
                hotkeyMonitor.unregisterAll()
                hotkeyMonitor.register(keybindings: newMappings)
            }
        )
    }
    
    
    func start() {
        shiftFocusUseCase.start()
    }
    
    func stop() {
        shiftFocusUseCase.stop()
    }
}
