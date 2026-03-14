//
//  WindowRepositoryProtocol.swift
//  FocusShift
//
//  Created by lucazade on 13/03/2026.
//

// Protocol define a blueprint for methods and properties types must implement

// Defines how the domain retrieves and manipulates windows
// Infrastructure layer provides the implementation
// Application layr depends on this protocol and never AXUIElement
protocol WindowRepositoryProtocol {
    
    // returns all visable and standard windows across all apps
    func fetchWindows() -> [Window]
    
    // Shift keyboard focus to specifed window
    // Paramater window: The domain window entity to focus
    func foucsWindows(_ window: Window)
}
