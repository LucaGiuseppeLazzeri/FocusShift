//
//  SettingsViewModel.swift
//  FocusShift
//
//  Created by lucazade on 16/03/2026.
//

import SwiftUI
import Combine

final class SettingsViewModel: ObservableObject{
    @Published var mappings: [KeybindingAction: Keybinding] = [:]
    @Published var listeningFor: KeybindingAction? = nil
    
    private let useCase: ConfigureKeybindingsUseCase
    
    init(useCase: ConfigureKeybindingsUseCase){
        self.useCase = useCase
        self.mappings = useCase.currentMappings()
    }
    
    func listening(for action: KeybindingAction) {
        listeningFor = action
    }

    func assign(_ keybinding: Keybinding, to action: KeybindingAction) {
        useCase.assign(keybinding, to: action)
        mappings = useCase.currentMappings()
        listeningFor = nil
    }

    func resetToDefaults() {
        useCase.resetToDefaults()
        mappings = useCase.currentMappings()
        listeningFor = nil
    }
    
    func cancelListening() {
        listeningFor = nil
    }
    
}
