//
//  ConfigureKeybindingsUseCase.swift
//  FocusShift
//
//  Created by lucazade on 16/03/2026.
//

import Foundation

final class ConfigureKeybindingsUseCase {

    private let keybindingStore: KeybindingStoreProtocol
    private let onKeybindingsChanged: ([KeybindingAction: Keybinding]) -> Void

    init(
        keybindingStore: KeybindingStoreProtocol,
        onKeybindingsChanged: @escaping ([KeybindingAction: Keybinding]) -> Void
    ) {
        self.keybindingStore = keybindingStore
        self.onKeybindingsChanged = onKeybindingsChanged
    }

    func currentMappings() -> [KeybindingAction: Keybinding] {
        keybindingStore.load().allMappings()
    }

    func assign(_ keybinding: Keybinding, to action: KeybindingAction) {
        let map = keybindingStore.load()
        map.assign(keybinding, to: action)
        keybindingStore.save(map)
        onKeybindingsChanged(map.allMappings())
    }

    func resetToDefaults() {
        let map = KeybindingMap()
        keybindingStore.save(map)
        onKeybindingsChanged(map.allMappings())
    }
}
