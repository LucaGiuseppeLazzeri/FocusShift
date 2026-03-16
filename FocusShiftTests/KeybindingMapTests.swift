import Testing
@testable import FocusShift

@Suite("KeybindingMap")
struct KeybindingMapTests {

    @Test("Defaults contain all 8 actions")
    func defaultsComplete() {
        let map = KeybindingMap()
        for action in KeybindingAction.allCases {
            #expect(map.keybinding(for: action) != nil, "Missing default for \(action)")
        }
    }

    @Test("allMappings returns all 8 entries")
    func allMappingsCount() {
        let map = KeybindingMap()
        #expect(map.allMappings().count == 8)
    }

    @Test("Assign overwrites existing keybinding for an action")
    func assignOverwrites() {
        let map = KeybindingMap()
        let custom = Keybinding(keyCode: 0, modifierFlags: 256) // Cmd+A
        map.assign(custom, to: .focusLeft)
        #expect(map.keybinding(for: .focusLeft) == custom)
    }

    @Test("Assign removes duplicate keybinding from other action")
    func assignRemovesDuplicate() {
        let map = KeybindingMap()
        let binding = map.keybinding(for: .focusRight)!
        // Assign focusRight's binding to focusLeft — should remove it from focusRight
        map.assign(binding, to: .focusLeft)
        #expect(map.keybinding(for: .focusLeft) == binding)
        #expect(map.keybinding(for: .focusRight) == nil)
    }

    @Test("Custom init with empty mappings")
    func emptyInit() {
        let map = KeybindingMap(mappings: [:])
        #expect(map.allMappings().isEmpty)
        #expect(map.keybinding(for: .focusLeft) == nil)
    }
}
