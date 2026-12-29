import CoreGraphics
import Testing
@testable import Poppy

@MainActor
struct PoppySwipeDismissalTests {
    @Test func cancellationResumesTheRemainingTimeout() throws {
        let clock = ManualPoppyClock()
        let center = PoppyCenter<String>(clock: clock)
        PoppyPresenter(center: center).present(PoppyRequest(content: "Timed", timeout: .seconds(5)))
        let id = try #require(center.active?.id)
        let swipe = PoppySwipeDismissal(center: center, id: id)

        clock.advance(by: .seconds(2))
        swipe.dragActivityChanged(true)
        clock.advance(by: .seconds(10))
        #expect(center.active?.id == id)

        swipe.dragActivityChanged(false)
        clock.advance(by: .milliseconds(2_999))
        #expect(center.active?.id == id)
        clock.advance(by: .milliseconds(1))
        #expect(center.active == nil)
    }

    @Test(arguments: [
        CGSize(width: 0, height: -79),
        CGSize(width: 100, height: -90),
        CGSize(width: 0, height: 100)
    ])
    func incompleteSwipesKeepThePresentationAndResumeTheTimer(translation: CGSize) {
        let clock = ManualPoppyClock()
        let center = PoppyCenter<String>(clock: clock)
        let id = center.present("Timed", timeout: .seconds(5))
        let swipe = PoppySwipeDismissal(center: center, id: id)

        swipe.dragActivityChanged(true)
        swipe.endDrag(translation: translation)
        #expect(center.active?.id == id)

        clock.advance(by: .seconds(5))
        #expect(center.active == nil)
    }

    @Test func completedUpwardSwipeDismissesAndLeavesThePromotedTimeoutRunning() {
        let clock = ManualPoppyClock()
        let center = PoppyCenter<String>(clock: clock)
        let first = center.present("First", timeout: .seconds(1))
        let second = center.present("Second", timeout: .seconds(5))
        let swipe = PoppySwipeDismissal(center: center, id: first)

        swipe.dragActivityChanged(true)
        swipe.endDrag(translation: CGSize(width: 20, height: -80))
        #expect(center.active?.id == second)

        swipe.dragActivityChanged(false)
        clock.advance(by: .seconds(1))
        #expect(center.active?.id == second)
        clock.advance(by: .seconds(4))
        #expect(center.active == nil)
    }
}
