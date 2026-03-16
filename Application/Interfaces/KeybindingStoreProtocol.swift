//
//  KeybindingStoreProtocol.swift
//  FocusShift
//
//  Created by lucazade on 15/03/2026.
//

import Foundation

protocol KeybindingStoreProtocol {
    
    func load() -> KeybindingMap
    
    func save(_ map: KeybindingMap)
}
