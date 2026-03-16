//
//  Keybinding.swift
//  FocusShift
//
//  Created by lucazade on 13/03/2026.
//

import Foundation

// An immutable value object representing a keyboard shortcut.
// Defined by a key code and a set of modifier flags.
// Equatable and Hashable so it can be used in Sets and as Dictionary keys.
struct Keybinding: Equatable, Hashable, Codable{
    
    // The virtual key code (matches Carbon/CGEvent key codes)
    let keyCode: UInt32
    
    // Raw modifier flags (matching Carbon EventModifiers bitmask)
    let modifierFlags: UInt32

    // Human-readable representation for display in Settings UI
    var display: String {
        var parts: [String] = []
        if modifierFlags & 256  != 0 { parts.append("⌘") }
        if modifierFlags & 512  != 0 { parts.append("⇧") }
        if modifierFlags & 2048 != 0 { parts.append("⌥") }
        if modifierFlags & 4096 != 0 { parts.append("⌃") }
        
        parts.append(Self.keyCodeDisplayName(keyCode))
        return parts.joined()
    }
    
    private static func keyCodeDisplayName(_ keyCode: UInt32) -> String {
            // Common key code mappings (Carbon virtual key codes)
            switch keyCode {
            case 0:  return "A"
            case 1:  return "S"
            case 2:  return "D"
            case 3:  return "F"
            case 4:  return "H"
            case 5:  return "G"
            case 6:  return "Z"
            case 7:  return "X"
            case 8:  return "C"
            case 9:  return "V"
            case 11: return "B"
            case 12: return "Q"
            case 13: return "W"
            case 14: return "E"
            case 15: return "R"
            case 16: return "Y"
            case 17: return "T"
            case 31: return "O"
            case 32: return "U"
            case 34: return "I"
            case 35: return "P"
            case 37: return "L"
            case 38: return "J"
            case 40: return "K"
            case 45: return "N"
            case 46: return "M"
            case 123: return "←"
            case 124: return "→"
            case 125: return "↓"
            case 126: return "↑"
            default: return "Key(\(keyCode))"
            }
        }
}
