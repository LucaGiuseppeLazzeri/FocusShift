import Foundation
import Testing
@testable import FocusShift

@Suite("Keybinding")
struct KeybindingTests {

    @Test("Display string shows modifier symbols")
    func displayModifiers() {
        // Cmd (256) + Option (2048) + H (keyCode 4)
        let kb = Keybinding(keyCode: 4, modifierFlags: 256 | 2048)
        let display = kb.display
        #expect(display.contains("\u{2318}")) // Cmd symbol
        #expect(display.contains("\u{2325}")) // Option symbol
        #expect(display.contains("H"))
    }

    @Test("Display string for Ctrl+Cmd+Left arrow")
    func displayCtrlCmdLeft() {
        let kb = Keybinding(keyCode: 123, modifierFlags: 4096 | 256)
        let display = kb.display
        #expect(display.contains("\u{2303}")) // Ctrl
        #expect(display.contains("\u{2318}")) // Cmd
        #expect(display.contains("\u{2190}")) // Left arrow
    }

    @Test("Display string for Shift modifier")
    func displayShift() {
        let kb = Keybinding(keyCode: 38, modifierFlags: 512)
        let display = kb.display
        #expect(display.contains("\u{21E7}")) // Shift
        #expect(display.contains("J"))
    }

    @Test("Unknown key code shows Key(n)")
    func displayUnknownKey() {
        let kb = Keybinding(keyCode: 999, modifierFlags: 0)
        #expect(kb.display == "Key(999)")
    }

    @Test("Equality works correctly")
    func equality() {
        let a = Keybinding(keyCode: 4, modifierFlags: 256)
        let b = Keybinding(keyCode: 4, modifierFlags: 256)
        let c = Keybinding(keyCode: 4, modifierFlags: 512)
        #expect(a == b)
        #expect(a != c)
    }

    @Test("Hashable: same values produce same hash")
    func hashable() {
        let a = Keybinding(keyCode: 4, modifierFlags: 256)
        let b = Keybinding(keyCode: 4, modifierFlags: 256)
        #expect(a.hashValue == b.hashValue)
    }

    @Test("Codable round-trip preserves values")
    func codableRoundTrip() throws {
        let original = Keybinding(keyCode: 38, modifierFlags: 2048)
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Keybinding.self, from: data)
        #expect(decoded == original)
    }
}
