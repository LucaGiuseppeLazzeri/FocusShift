//
//  KeybindingMap.swift
//  FocusShift
//
//  Created by lucazade on 13/03/2026.
//

import Foundation

final class KeybindingMap {

    private var mappings: [KeybindingAction: Keybinding]

    init(mappings: [KeybindingAction: Keybinding] = KeybindingMap.defaults) {
        self.mappings = mappings
    }

    func keybinding(for action: KeybindingAction) -> Keybinding? {
        mappings[action]
    }

    func assign(_ keybinding: Keybinding, to action: KeybindingAction) {
        mappings = mappings.filter { $0.value != keybinding }
        mappings[action] = keybinding
    }

    func allMappings() -> [KeybindingAction: Keybinding] {
        mappings
    }

    static let defaults: [KeybindingAction: Keybinding] = [
        .focusLeft:  Keybinding(keyCode: 123, modifierFlags: 4096 | 256),         // Ctrl+Cmd+Left
        .focusRight: Keybinding(keyCode: 124, modifierFlags: 4096 | 256),         // Ctrl+Cmd+Right
        .focusUp:    Keybinding(keyCode: 126, modifierFlags: 4096 | 256),         // Ctrl+Cmd+Up
        .focusDown:  Keybinding(keyCode: 125, modifierFlags: 4096 | 256),         // Ctrl+Cmd+Down
        .raiseLeft:  Keybinding(keyCode: 123, modifierFlags: 4096 | 256 | 512),   // Shift+Ctrl+Cmd+Left
        .raiseRight: Keybinding(keyCode: 124, modifierFlags: 4096 | 256 | 512),   // Shift+Ctrl+Cmd+Right
        .raiseUp:    Keybinding(keyCode: 126, modifierFlags: 4096 | 256 | 512),   // Shift+Ctrl+Cmd+Up
        .raiseDown:  Keybinding(keyCode: 125, modifierFlags: 4096 | 256 | 512),   // Shift+Ctrl+Cmd+Down
    ]
}
