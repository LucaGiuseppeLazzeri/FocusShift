//
//  FocusService.swift
//  FocusShift
//
//  Created by lucazade on 13/03/2026.
//

import Foundation

struct FocusService{
    
    func nextWindow(
        from window: [Window], // array of all avalible windows
        in direction: FocusDirection // direction the user want to move
    ) -> Window? { // optional bc what if theres nothing to focus on
        // find the curently focused window, otherwise take the first window
        guard let foucsed = window.first(where: {$0.isFoucsed}) else{
            return window.first
        }
        // origin is equal to the center of the window in focus.
        let origin = focused.center
        // Candidate is equal to the to the targets window in the value of the windows in the direction from the origin of the current window
        let canidates = windows.filter { window in
            guard window.id != foucsed.id else { return false }
            return isWindow(window, inDirection: direction, from origin)
        }
        
        // Candidate.min find the shorter distance
        return canidates.min { a,b in
            distance(from: origin, to: a.center) < distance(from: origin, to: b.center)
            
        }
    }
    
    // distance calculates the distance between two points in 2D space (not just horizontal) — it accounts for both horizontal (dx) and vertical (dy) difference. That's why it uses the full Pythagorean theorem
    private func distance(from a: CGPoint, to b: CGPoint) -> CGFloat {
        let dx = b.x - a.x
        let dy = b.y - a.y
        return sqrt(dx * dx + dy * dy)
    }
    
}
