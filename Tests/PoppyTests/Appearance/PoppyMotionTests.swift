import SwiftUI
import Testing
@testable import Poppy

struct PoppyMotionTests {
    @Test func defaultMotionAnimatesAllThreePhases() {
        let motion = PoppyMotion().resolved(reduceMotion: false)

        #expect(motion.presentation != nil)
        #expect(motion.dismissal != nil)
        #expect(motion.swipeSnapBack != nil)
    }

    @Test func customAnimationsAndDisabledPhasesArePreserved() {
        let presentation = Animation.linear(duration: 0.1)
        let snapBack = Animation.easeOut(duration: 0.4)
        let motion = PoppyMotion(presentation: presentation, dismissal: nil, swipeSnapBack: snapBack)
            .resolved(reduceMotion: false)

        #expect(motion.presentation == presentation)
        #expect(motion.dismissal == nil)
        #expect(motion.swipeSnapBack == snapBack)
    }

    @Test func reduceMotionDisablesAllThreePhases() {
        let motion = PoppyMotion().resolved(reduceMotion: true)

        #expect(motion.presentation == nil)
        #expect(motion.dismissal == nil)
        #expect(motion.swipeSnapBack == nil)
    }
}
