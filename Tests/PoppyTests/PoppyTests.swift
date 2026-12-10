import Testing
@testable import Poppy

@MainActor
struct PoppyCenterTests {
    @Test func dismissingActivePromotesRequestsInOrder() {
        let center = PoppyCenter<String>()
        #expect(center.active == nil)

        let first = center.present("First")
        let second = center.present("Second")
        let third = center.present("Third")
        #expect(center.active?.id == first)

        center.dismiss(first)
        #expect(center.active?.id == second)

        center.dismiss(second)
        #expect(center.active?.id == third)

        center.dismiss(third)
        #expect(center.active == nil)
    }

    @Test func updatingPreservesIdentityAndQueuePosition() {
        let center = PoppyCenter<String>()
        let first = center.present("First")
        let second = center.present("Second")
        let third = center.present("Third")

        center.update(first, with: "Updated first")
        center.update(second, with: "Updated second")
        #expect(center.active?.id == first)
        #expect(center.active?.request == "Updated first")

        center.dismiss(first)
        #expect(center.active?.id == second)
        #expect(center.active?.request == "Updated second")

        center.dismiss(second)
        #expect(center.active?.id == third)
    }

    @Test func queuedDismissalAndStaleIDsLeaveActivePresentationAlone() {
        let center = PoppyCenter<String>()
        let first = center.present("First")
        let second = center.present("Second")
        let third = center.present("Third")

        center.dismiss(second)
        #expect(center.active?.id == first)

        center.dismiss(first)
        center.dismiss(first)
        center.update(second, with: "Stale update")
        #expect(center.active?.id == third)
        #expect(center.active?.request == "Third")

        center.dismiss(third)
        #expect(center.active == nil)
    }

    @Test func centersMaintainIndependentPresentationState() {
        let first = PoppyCenter<String>()
        let second = PoppyCenter<String>()
        let firstID = first.present("First host")
        let secondID = second.present("Second host")

        first.dismiss(secondID)
        #expect(first.active?.id == firstID)

        first.dismiss(firstID)
        #expect(first.active == nil)
        #expect(second.active?.id == secondID)
    }
}
