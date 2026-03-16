//
//  Window.swift
//  FocusShift
//
//  Created by lucazade on 13/03/2026.
//

import Foundation
import CoreGraphics

// A domain representation of a visible application window
// Intentionally free of AXUIElement or CGWindow types
// Those live in Infrastructure. Allows for a pure and testable system
struct Window: Identifiable, Equatable {

    let id: CGWindowID

    let appName: String

    let title: String

    let frame: CGRect

    let isFocused: Bool

    /// Front-to-back ordering. 0 = frontmost on screen.
    let zOrder: Int

    var center: CGPoint {
        CGPoint(x: frame.midX, y: frame.midY)
    }
}
