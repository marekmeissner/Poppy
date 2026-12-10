import Testing
@testable import Poppy

@MainActor
struct PoppyPresenterTests {
    @Test func presentsUpdatesAndDismissesThroughPublicAPI() throws {
        let center = PoppyCenter<String>()
        let presenter = PoppyPresenter(center: center)

        let handle = presenter.present("Initial")
        let presentation = try #require(center.active)
        #expect(presentation.request == "Initial")

        handle.update(with: "Updated")
        #expect(center.active?.id == presentation.id)
        #expect(center.active?.request == "Updated")

        handle.dismiss()
        #expect(center.active == nil)
    }

    @Test func handlesTargetTheirOwnPresentationAcrossQueueTransitions() {
        let center = PoppyCenter<String>()
        let presenter = PoppyPresenter(center: center)
        let first = presenter.present("First")
        let second = presenter.present("Second")
        let third = presenter.present("Third")

        second.dismiss()
        third.update(with: "Updated third")
        #expect(center.active?.request == "First")

        first.dismiss()
        #expect(center.active?.request == "Updated third")

        first.update(with: "Stale update")
        second.dismiss()
        #expect(center.active?.request == "Updated third")

        third.dismiss()
        #expect(center.active == nil)
    }

    @Test func retainingAHandleDoesNotKeepTheCoordinatorAlive() {
        weak var coordinator: PoppyCenter<String>?
        let handle: PoppyHandle<String>
        do {
            let center = PoppyCenter<String>()
            coordinator = center
            let presenter = PoppyPresenter(center: center)
            handle = presenter.present("Initial")
            #expect(coordinator != nil)
        }

        #expect(coordinator == nil)
        handle.update(with: "Stale update")
        handle.dismiss()
    }
}
