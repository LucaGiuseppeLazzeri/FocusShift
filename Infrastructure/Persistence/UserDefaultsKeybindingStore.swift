//
//  UserDefaultsKeybindingStore.swift
//  FocusShift
//
//  Created by lucazade on 15/03/2026.
//

import Foundation
import OSLog

final class UserDefaultsKeybindingStore: KeybindingStoreProtocol {
    private let defaults: UserDefaults
    private let storageKey = "com.focusshift.keybindings"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> KeybindingMap {
        guard let data = defaults.data(forKey: storageKey) else {
            Logger.keybinding.info("No saved keybindings found — using defaults")
            return KeybindingMap()
        }

        Logger.keybinding.debug("Loading keybindings from UserDefaults (\(data.count) bytes)")

        do {
            let decoded = try JSONDecoder().decode(
                [String: Keybinding].self, from: data
            )

            let mappings = decoded.reduce(into: [KeybindingAction: Keybinding]()) { result, pair in
                if let action = KeybindingAction(rawValue: pair.key) {
                    result[action] = pair.value
                } else {
                    Logger.keybinding.warning("Unrecognised keybinding action key '\(pair.key)' — skipping")
                }
            }

            Logger.keybinding.info("Loaded \(mappings.count) keybinding(s)")
            return KeybindingMap(mappings: mappings)

        } catch {
            Logger.keybinding.error("Failed to decode keybindings: \(error)")
            return KeybindingMap()
        }
    }

    func save(_ map: KeybindingMap) {
        Logger.keybinding.debug("Saving \(map.allMappings().count) keybinding(s) to UserDefaults")

        let stringKeyed = Dictionary(
            uniqueKeysWithValues: map.allMappings().map {
                ($0.key.rawValue, $0.value)
            }
        )

        do {
            let data = try JSONEncoder().encode(stringKeyed)
            defaults.set(data, forKey: storageKey)
            Logger.keybinding.info("Keybindings saved (\(data.count) bytes)")
        } catch {
            Logger.keybinding.error("Failed to encode keybindings: \(error)")
        }
    }
}
