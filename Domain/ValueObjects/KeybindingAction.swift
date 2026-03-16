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
    case raiseLeft
    case raiseRight
    case raiseUp
    case raiseDown

    var direction: FocusDirection {
        switch self {
        case .focusLeft,  .raiseLeft:  return .left
        case .focusRight, .raiseRight: return .right
        case .focusUp,    .raiseUp:    return .up
        case .focusDown,  .raiseDown:  return .down
        }
    }

    /// Whether this action targets the topmost window (false) or a lower-layer window (true).
    var raises: Bool {
        switch self {
        case .focusLeft, .focusRight, .focusUp, .focusDown: return false
        case .raiseLeft, .raiseRight, .raiseUp, .raiseDown: return true
        }
    }

    var displayName: String {
        switch self {
        case .focusLeft:  return "Focus Left"
        case .focusRight: return "Focus Right"
        case .focusUp:    return "Focus Up"
        case .focusDown:  return "Focus Down"
        case .raiseLeft:  return "Raise Left"
        case .raiseRight: return "Raise Right"
        case .raiseUp:    return "Raise Up"
        case .raiseDown:  return "Raise Down"
        }
    }
}
