import Testing
import CoreGraphics
@testable import FocusShift

@Suite("Window")
struct WindowTests {

    @Test("Center is computed from frame midpoint")
    func center() {
        let w = Window(
            id: 1,
            appName: "App",
            title: "Title",
            frame: CGRect(x: 100, y: 200, width: 400, height: 300),
            isFocused: false,
            zOrder: 0
        )
        #expect(w.center.x == 300) // 100 + 400/2
        #expect(w.center.y == 350) // 200 + 300/2
    }

    @Test("Equality compares all fields")
    func equality() {
        let a = Window(id: 1, appName: "A", title: "T", frame: .zero, isFocused: false, zOrder: 0)
        let b = Window(id: 1, appName: "A", title: "T", frame: .zero, isFocused: false, zOrder: 0)
        let c = Window(id: 2, appName: "A", title: "T", frame: .zero, isFocused: false, zOrder: 0)
        #expect(a == b)
        #expect(a != c)
    }

    @Test("ID conforms to Identifiable")
    func identifiable() {
        let w = Window(id: 42, appName: "App", title: "", frame: .zero, isFocused: false, zOrder: 0)
        #expect(w.id == 42)
    }
}
