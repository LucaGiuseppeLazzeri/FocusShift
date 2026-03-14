//
//  Window.swift
//  FocusShift
//
//  Created by lucazade on 13/03/2026.
//

import Foundation

// A domain representation of visable application window
// Intentionally free of AXUIElemt or CGWindow types
// Thoses live in Infrastructure. Allow for a pure and testable system
struct Window: Identifiable, Equatable {
    
    let id: CGWindowID
    
    let appName: String
    
    let title: String
    
    let frame: CGRect
    
    let isFoucsed: Bool
    
    var center: CGPoint{
        CGPoint(x: frame.midX, y:frame.midY)
    }
}
