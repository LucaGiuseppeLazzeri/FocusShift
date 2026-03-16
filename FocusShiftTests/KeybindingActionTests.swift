import Foundation
import Testing
@testable import FocusShift

@Suite("KeybindingAction")
struct KeybindingActionTests {

    @Test("All 8 cases exist")
    func caseCount() {
        #expect(KeybindingAction.allCases.count == 8)
    }

    @Test("Focus actions do not raise")
    func focusDoesNotRaise() {
        let focusActions: [KeybindingAction] = [.focusLeft, .focusRight, .focusUp, .focusDown]
        for action in focusActions {
            #expect(action.raises == false, "\(action) should not raise")
        }
    }

    @Test("Raise actions do raise")
    func raiseDoesRaise() {
        let raiseActions: [KeybindingAction] = [.raiseLeft, .raiseRight, .raiseUp, .raiseDown]
        for action in raiseActions {
            #expect(action.raises == true, "\(action) should raise")
        }
    }

    @Test("Direction mapping is correct")
    func directions() {
        #expect(KeybindingAction.focusLeft.direction  == .left)
        #expect(KeybindingAction.focusRight.direction == .right)
        #expect(KeybindingAction.focusUp.direction    == .up)
        #expect(KeybindingAction.focusDown.direction  == .down)
        #expect(KeybindingAction.raiseLeft.direction  == .left)
        #expect(KeybindingAction.raiseRight.direction == .right)
        #expect(KeybindingAction.raiseUp.direction    == .up)
        #expect(KeybindingAction.raiseDown.direction  == .down)
    }

    @Test("Display names are non-empty and unique")
    func displayNames() {
        let names = KeybindingAction.allCases.map(\.displayName)
        #expect(names.allSatisfy { !$0.isEmpty })
        #expect(Set(names).count == names.count, "Display names should be unique")
    }

    @Test("Codable round-trip preserves value")
    func codableRoundTrip() throws {
        for action in KeybindingAction.allCases {
            let data = try JSONEncoder().encode(action)
            let decoded = try JSONDecoder().decode(KeybindingAction.self, from: data)
            #expect(decoded == action)
        }
    }
}
