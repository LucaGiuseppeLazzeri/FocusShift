//
//  FocusShiftApp.swift
//  FocusShift
//
//  Created by lucazade on 13/03/2026.
//

import SwiftUI

@main
struct FocusShiftApp: App {

    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // No WindowGroup — this is a menu bar only app
        Settings {
            SettingsView(
                useCase: appDelegate.container.configureKeybindingsUseCase
            )
        }
    }
}
