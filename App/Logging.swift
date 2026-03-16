//
//  Logging.swift
//  FocusShift
//
//  Created by lucazade on 16/03/2026.
//

import OSLog

extension Logger {
    private static let subsystem = "com.focusshift"

    static let app        = Logger(subsystem: subsystem, category: "app")
    static let hotkeys    = Logger(subsystem: subsystem, category: "hotkeys")
    static let windows    = Logger(subsystem: subsystem, category: "windows")
    static let focus      = Logger(subsystem: subsystem, category: "focus")
    static let keybinding = Logger(subsystem: subsystem, category: "keybinding")
}
