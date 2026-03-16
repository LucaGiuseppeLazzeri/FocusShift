//
//  FocusService.swift
//  FocusShift
//
//  Created by lucazade on 13/03/2026.
//

import Foundation
import OSLog

struct FocusService {

    /// Normal mode: pick the nearest *topmost* window in the given direction.
    /// Among directional candidates, lower zOrder = closer to the front.
    func nextWindow(
        from windows: [Window],
        in direction: FocusDirection,
        raises: Bool = false
    ) -> Window? {
        guard let focused = windows.first(where: { $0.isFocused }) else {
            Logger.focus.warning("No focused window found — falling back to first window")
            return windows.first
        }

        Logger.focus.debug("Current focus: '\(focused.title)' at \(focused.center.x),\(focused.center.y) z=\(focused.zOrder)")

        let origin = focused.center
        let others = windows.filter { $0.id != focused.id }

        let candidates = others.filter { isWindow($0, inDirection: direction, from: origin) }

        Logger.focus.debug("\(candidates.count) candidate(s) in direction \(String(describing: direction)): \(candidates.map(\.title).joined(separator: ", "))")

        let target: Window?

        if raises {
            // Raise mode: skip the frontmost candidate, pick the best lower-layer one
            target = bestRaiseCandidate(candidates, from: origin, in: direction)
        } else {
            // Focus mode: pick the nearest topmost window
            target = bestFocusCandidate(candidates, from: origin, in: direction)
        }

        if let target {
            Logger.focus.debug("Target: '\(target.title)' z=\(target.zOrder)")
            return target
        }

        // Wrap around: pick the window furthest in the opposite direction
        let wrapped = wrapAroundTarget(others, in: direction, raises: raises)
        if let wrapped {
            Logger.focus.debug("Wrapping around — target: '\(wrapped.title)'")
        }
        return wrapped
    }

    // MARK: - Wrap-around

    private func wrapAroundTarget(_ others: [Window], in direction: FocusDirection, raises: Bool) -> Window? {
        guard !others.isEmpty else { return nil }

        if raises {
            let nonFront = others.filter { $0.zOrder > 0 }
            let pool = nonFront.isEmpty ? others : nonFront
            return pool.max(by: { edgeDistance($0, in: direction) < edgeDistance($1, in: direction) })
        }

        // Focus mode: wrap to the furthest topmost window
        return others.max(by: { edgeDistance($0, in: direction) < edgeDistance($1, in: direction) })
    }

    // MARK: - Candidate selection

    /// Focus mode: group candidates by approximate screen position, pick the
    /// nearest group, then within that group pick the frontmost (lowest zOrder).
    private func bestFocusCandidate(
        _ candidates: [Window],
        from origin: CGPoint,
        in direction: FocusDirection
    ) -> Window? {
        guard !candidates.isEmpty else { return nil }

        // Sort by directional distance
        let sorted = candidates.sorted {
            directionalDistance(from: origin, to: $0.center, in: direction) <
            directionalDistance(from: origin, to: $1.center, in: direction)
        }

        // Take the nearest cluster (windows within 150pt of the closest)
        let nearestDist = directionalDistance(from: origin, to: sorted[0].center, in: direction)
        let cluster = sorted.filter {
            directionalDistance(from: origin, to: $0.center, in: direction) - nearestDist < 150
        }

        // Within the cluster, pick the frontmost (lowest zOrder)
        return cluster.min(by: { $0.zOrder < $1.zOrder })
    }

    /// Raise mode: among directional candidates, skip windows that are already
    /// frontmost and pick the nearest lower-layer window.
    private func bestRaiseCandidate(
        _ candidates: [Window],
        from origin: CGPoint,
        in direction: FocusDirection
    ) -> Window? {
        guard !candidates.isEmpty else { return nil }

        // Find the best z-order among candidates (lowest = frontmost)
        let bestZ = candidates.min(by: { $0.zOrder < $1.zOrder })!.zOrder

        // Filter to only windows behind the frontmost layer
        let lowerLayer = candidates.filter { $0.zOrder > bestZ }

        // If everything is on the same layer, just pick nearest
        let pool = lowerLayer.isEmpty ? candidates : lowerLayer

        return pool.min(by: {
            directionalDistance(from: origin, to: $0.center, in: direction) <
            directionalDistance(from: origin, to: $1.center, in: direction)
        })
    }

    // MARK: - Geometry helpers

    private func isWindow(
        _ window: Window,
        inDirection direction: FocusDirection,
        from origin: CGPoint
    ) -> Bool {
        let target = window.center
        switch direction {
        case .left:  return target.x < origin.x
        case .right: return target.x > origin.x
        case .up:    return target.y < origin.y
        case .down:  return target.y > origin.y
        }
    }

    private static let crossAxisWeight: CGFloat = 3.0

    private func directionalDistance(
        from a: CGPoint, to b: CGPoint, in direction: FocusDirection
    ) -> CGFloat {
        let dx = abs(b.x - a.x)
        let dy = abs(b.y - a.y)

        switch direction {
        case .left, .right:
            return dx + dy * Self.crossAxisWeight
        case .up, .down:
            return dy + dx * Self.crossAxisWeight
        }
    }

    private func edgeDistance(_ window: Window, in direction: FocusDirection) -> CGFloat {
        switch direction {
        case .right: return -window.center.x
        case .left:  return window.center.x
        case .down:  return -window.center.y
        case .up:    return window.center.y
        }
    }
}
