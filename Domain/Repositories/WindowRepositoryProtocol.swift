//
//  WindowRepositoryProtocol.swift
//  FocusShift
//
//  Created by lucazade on 13/03/2026.
//

// Protocol defines a blueprint for methods and properties types must implement

// Defines how the domain retrieves and manipulates windows
// Infrastructure layer provides the implementation
// Application layer depends on this protocol and never AXUIElement
protocol WindowRepositoryProtocol {

    // Returns all visible and standard windows across all apps
    func fetchWindows() -> [Window]

    // Shift keyboard focus to specified window
    // Parameter window: The domain window entity to focus
    func focusWindow(_ window: Window)
}
