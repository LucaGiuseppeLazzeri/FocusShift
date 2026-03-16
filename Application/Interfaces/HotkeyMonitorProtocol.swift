//
//  HotkeyMonitorProtocol.swift
//  FocusShift
//
//  Created by lucazade on 15/03/2026.
//

import Foundation

protocol HotkeyMonitorProtocol: AnyObject{
    
    func register(keybindings: [KeybindingAction: Keybinding])
    
    func unregisterAll()
    
    var onAction: ((KeybindingAction) -> Void)? { get set }
}
