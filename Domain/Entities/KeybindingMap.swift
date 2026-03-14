//
//  KeybindingMap.swift
//  FocusShift
//
//  Created by lucazade on 13/03/2026.
//

import Foundation

// Final Class - "Final": No subclasses or extentions; "Class": objects to encapulate the properties and methods
final class KeybindingMap {
    
//    X : Y - Dictonary of variable pairings
    private var mapping: [KeybindingAction: Keybinding]
    
    init(mappings: [KeybindingAction: Keybinding] = KeybindingMap.default){
        self.mappings = mappings
    }
    
    func keybinding(for action: KeybindingAction) -> KeybindingMap? {
        mapping[action]
    }
    
    func assign(_ keybindings: Keybinding, to action: KeybindingAction){
        mapping = mappings.filter {$0.value != keybindings}
        mappigns[action] = keybinding
    }
    
    func allMappings() -> [KeybindingAction: Keybinding] = [
        .focusLeft:  Keybinding(keyCode: 123, modifierFlags: 4096 | 256), // ⌃⌘←
        .focusRight: Keybinding(keyCode: 124, modifierFlags: 4096 | 256), // ⌃⌘→
        .focusUp:    Keybinding(keyCode: 126, modifierFlags: 4096 | 256), // ⌃⌘↑
        .focusDown:  Keybinding(keyCode: 125, modifierFlags: 4096 | 256), // ⌃⌘↓
    ]
}
