//
//  KeybindingAction.swift
//  FocusShift
//
//  Created by lucazade on 13/03/2026.
//

enum KeybindingAction: String, CaseIterable, Codable {
    case focusLeft
    case focusRight
    case focusUp
    case focusDown
    
    // Every action the app can perform, expressed as a domain concept.
    // Decoupled from any specific key — the KeybindingMap connects the two.
    var direction: FocusDirection {
        switch self{
        case .focusLeft return .left
        case .focusRight return.right
        case .focusUp return .up
        case .focusDown return .down
        }
    }
    
    // Every action the app can perform, expressed as a domain concept.
    // Decoupled from any specific key — the KeybindingMap connects the two.
    var displayName: String {
        switch self {
        case .focusLeft return "Focus Left"
        case .focusRight return "Focus Right"
        case .focusup return "Focus Up"
        case .focusDown return "Focus Down"
        }
    }
}
