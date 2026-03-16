import Testing
import CoreGraphics
@testable import FocusShift

// MARK: - Helpers

private func window(
    id: UInt32 = 0,
    app: String = "App",
    title: String = "",
    x: CGFloat,
    y: CGFloat,
    width: CGFloat = 200,
    height: CGFloat = 200,
    focused: Bool = false,
    z: Int = 0
) -> Window {
    Window(
        id: CGWindowID(id),
        appName: app,
        title: title,
        frame: CGRect(x: x, y: y, width: width, height: height),
        isFocused: focused,
        zOrder: z
    )
}

// MARK: - Basic directional focus

@Suite("FocusService — Directional Focus")
struct FocusServiceDirectionalTests {

    let service = FocusService()

    @Test("Picks the window to the right")
    func focusRight() {
        let windows = [
            window(id: 1, title: "Left",    x: 0,   y: 100, focused: true, z: 0),
            window(id: 2, title: "Right",   x: 500, y: 100, z: 1),
        ]
        let result = service.nextWindow(from: windows, in: .right)
        #expect(result?.id == 2)
    }

    @Test("Picks the window to the left")
    func focusLeft() {
        let windows = [
            window(id: 1, title: "Right",  x: 500, y: 100, focused: true, z: 0),
            window(id: 2, title: "Left",   x: 0,   y: 100, z: 1),
        ]
        let result = service.nextWindow(from: windows, in: .left)
        #expect(result?.id == 2)
    }

    @Test("Picks the window above")
    func focusUp() {
        let windows = [
            window(id: 1, title: "Bottom", x: 100, y: 500, focused: true, z: 0),
            window(id: 2, title: "Top",    x: 100, y: 0,   z: 1),
        ]
        let result = service.nextWindow(from: windows, in: .up)
        #expect(result?.id == 2)
    }

    @Test("Picks the window below")
    func focusDown() {
        let windows = [
            window(id: 1, title: "Top",    x: 100, y: 0,   focused: true, z: 0),
            window(id: 2, title: "Bottom", x: 100, y: 500, z: 1),
        ]
        let result = service.nextWindow(from: windows, in: .down)
        #expect(result?.id == 2)
    }

    @Test("Returns nil when only the focused window exists")
    func singleWindow() {
        let windows = [
            window(id: 1, title: "Only", x: 100, y: 100, focused: true, z: 0),
        ]
        let result = service.nextWindow(from: windows, in: .right)
        #expect(result == nil)
    }

    @Test("Falls back to first window when none is focused")
    func noFocusedWindow() {
        let windows = [
            window(id: 1, title: "A", x: 0,   y: 0, z: 0),
            window(id: 2, title: "B", x: 500, y: 0, z: 1),
        ]
        let result = service.nextWindow(from: windows, in: .right)
        #expect(result?.id == 1)
    }
}

// MARK: - Cross-axis weighting

@Suite("FocusService — Cross-Axis Weighting")
struct FocusServiceCrossAxisTests {

    let service = FocusService()

    @Test("Prefers directly-right window over diagonally-closer one")
    func crossAxisPenalty() {
        let windows = [
            window(id: 1, title: "Focused",  x: 0,   y: 300, focused: true, z: 0),
            window(id: 2, title: "Diagonal", x: 100, y: 0,   z: 1),  // closer Euclidean, but huge cross-axis
            window(id: 3, title: "Direct",   x: 400, y: 300, z: 2),  // further but on-axis
        ]
        let result = service.nextWindow(from: windows, in: .right)
        #expect(result?.id == 3)
    }

    @Test("Prefers directly-below window over diagonally-closer one")
    func crossAxisPenaltyVertical() {
        let windows = [
            window(id: 1, title: "Focused",  x: 300, y: 0,   focused: true, z: 0),
            window(id: 2, title: "Diagonal", x: 0,   y: 100, z: 1),
            window(id: 3, title: "Direct",   x: 300, y: 400, z: 2),
        ]
        let result = service.nextWindow(from: windows, in: .down)
        #expect(result?.id == 3)
    }
}

// MARK: - Clustering and z-order

@Suite("FocusService — Cluster + Z-Order")
struct FocusServiceClusterTests {

    let service = FocusService()

    @Test("Within a cluster, picks the frontmost window (lowest zOrder)")
    func clusterPicksFrontmost() {
        let windows = [
            window(id: 1, title: "Focused", x: 0,   y: 100, focused: true, z: 0),
            window(id: 2, title: "Back",    x: 400, y: 100, z: 5),
            window(id: 3, title: "Front",   x: 410, y: 100, z: 1),  // same cluster, lower z
        ]
        let result = service.nextWindow(from: windows, in: .right)
        #expect(result?.id == 3)
    }

    @Test("Nearest window wins when not in the same cluster")
    func differentClusters() {
        let windows = [
            window(id: 1, title: "Focused", x: 0,   y: 100, focused: true, z: 0),
            window(id: 2, title: "Near",    x: 300, y: 100, z: 5),   // closer cluster
            window(id: 3, title: "Far",     x: 800, y: 100, z: 1),   // further cluster, better z
        ]
        let result = service.nextWindow(from: windows, in: .right)
        #expect(result?.id == 2)
    }
}

// MARK: - Wrap-around

@Suite("FocusService — Wrap-Around")
struct FocusServiceWrapAroundTests {

    let service = FocusService()

    @Test("Wraps around when no window exists to the right")
    func wrapRight() {
        let windows = [
            window(id: 1, title: "Rightmost", x: 800, y: 100, focused: true, z: 0),
            window(id: 2, title: "Leftmost",  x: 0,   y: 100, z: 1),
        ]
        let result = service.nextWindow(from: windows, in: .right)
        #expect(result?.id == 2)
    }

    @Test("Wraps around when no window exists to the left")
    func wrapLeft() {
        let windows = [
            window(id: 1, title: "Leftmost",  x: 0,   y: 100, focused: true, z: 0),
            window(id: 2, title: "Rightmost", x: 800, y: 100, z: 1),
        ]
        let result = service.nextWindow(from: windows, in: .left)
        #expect(result?.id == 2)
    }

    @Test("Wraps around vertically")
    func wrapDown() {
        let windows = [
            window(id: 1, title: "Bottom", x: 100, y: 800, focused: true, z: 0),
            window(id: 2, title: "Top",    x: 100, y: 0,   z: 1),
        ]
        let result = service.nextWindow(from: windows, in: .down)
        #expect(result?.id == 2)
    }
}

// MARK: - Raise mode

@Suite("FocusService — Raise Mode")
struct FocusServiceRaiseTests {

    let service = FocusService()

    @Test("Raise mode skips frontmost candidate and picks lower layer")
    func raiseSkipsFrontmost() {
        let windows = [
            window(id: 1, title: "Focused", x: 0,   y: 100, focused: true, z: 0),
            window(id: 2, title: "Front",   x: 400, y: 100, z: 1),
            window(id: 3, title: "Behind",  x: 420, y: 100, z: 5),
        ]
        let result = service.nextWindow(from: windows, in: .right, raises: true)
        #expect(result?.id == 3)
    }

    @Test("Raise mode falls back to nearest when all on same layer")
    func raiseSameLayer() {
        let windows = [
            window(id: 1, title: "Focused", x: 0,   y: 100, focused: true, z: 0),
            window(id: 2, title: "A",       x: 300, y: 100, z: 1),
            window(id: 3, title: "B",       x: 600, y: 100, z: 1),
        ]
        let result = service.nextWindow(from: windows, in: .right, raises: true)
        #expect(result?.id == 2)
    }

    @Test("Raise mode wrap-around prefers non-frontmost windows")
    func raiseWrapAround() {
        let windows = [
            window(id: 1, title: "Right",  x: 800, y: 100, focused: true, z: 0),
            window(id: 2, title: "LeftF",  x: 0,   y: 100, z: 0),
            window(id: 3, title: "LeftB",  x: 50,  y: 100, z: 3),
        ]
        let result = service.nextWindow(from: windows, in: .right, raises: true)
        // Should wrap and prefer the non-front window
        #expect(result?.id == 3)
    }
}

// MARK: - Edge cases

@Suite("FocusService — Edge Cases")
struct FocusServiceEdgeCaseTests {

    let service = FocusService()

    @Test("Empty window list returns nil")
    func emptyList() {
        let result = service.nextWindow(from: [], in: .right)
        #expect(result == nil)
    }

    @Test("Multiple windows in every direction picks correct one per direction")
    func fourDirections() {
        let focused = window(id: 1, title: "Center", x: 400, y: 400, focused: true, z: 0)
        let left    = window(id: 2, title: "Left",   x: 0,   y: 400, z: 1)
        let right   = window(id: 3, title: "Right",  x: 800, y: 400, z: 1)
        let top     = window(id: 4, title: "Top",    x: 400, y: 0,   z: 1)
        let bottom  = window(id: 5, title: "Bottom", x: 400, y: 800, z: 1)
        let all = [focused, left, right, top, bottom]

        #expect(service.nextWindow(from: all, in: .left)?.id  == 2)
        #expect(service.nextWindow(from: all, in: .right)?.id == 3)
        #expect(service.nextWindow(from: all, in: .up)?.id    == 4)
        #expect(service.nextWindow(from: all, in: .down)?.id  == 5)
    }

    @Test("Ignores windows on the wrong side entirely")
    func noCandidate() {
        let windows = [
            window(id: 1, title: "A", x: 500, y: 100, focused: true, z: 0),
            window(id: 2, title: "B", x: 600, y: 100, z: 1),
            window(id: 3, title: "C", x: 700, y: 100, z: 2),
        ]
        // All other windows are to the right, nothing to the left except wrap-around
        let result = service.nextWindow(from: windows, in: .left)
        // Should wrap to the furthest-right window
        #expect(result?.id == 3)
    }
}
