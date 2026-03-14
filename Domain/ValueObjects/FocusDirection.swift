//
//  FocusDirection.swift
//  FocusShift
//
//  Created by lucazade on 13/03/2026.
//

// The four cardinal directions a user can shift focus toward.
// A pure value type — no behaviour, just identity.
enum FocusDirection: String, CaseIterable, Codable {
    case left
    case right
    case up
    case down
}
