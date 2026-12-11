import Poppy
import SwiftUI
import Testing
import UIKit

@MainActor
struct PoppyHostTests {
    @Test(.serialized, arguments: [false, true])
    func hostRendersAndRoutesContentActions(useDefaultStyle: Bool) async throws {
        let probe = RenderProbe()
        let host = useDefaultStyle
            ? PoppyHost(content: probe.content, presentation: probe.presentation)
            : PoppyHost(style: .plain, content: probe.content, presentation: probe.presentation)
        let controller = UIHostingController(rootView: host)
        // The Swift package test runner does not supply a UIWindowScene.
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        try await waitForRender { probe.nestedPresenter != nil }
        #expect(probe.latestRequest == nil)
        #expect(probe.hasMismatchedPresenter == false)

        let nestedPresenter = try #require(probe.nestedPresenter)
        nestedPresenter.present(PoppyRequest(content: "First"))
        nestedPresenter.present(PoppyRequest(content: "Second"))
        try await waitForRender { probe.latestRequest == "First" && probe.isPresenting }

        let firstActions = try #require(probe.latestActions)
        firstActions.update(with: "Updated first")
        try await waitForRender { probe.latestRequest == "Updated first" }

        firstActions.dismiss()
        try await waitForRender { probe.latestRequest == "Second" && probe.isPresenting }

        let secondActions = try #require(probe.latestActions)
        firstActions.update(with: "Stale update")
        firstActions.dismiss()
        secondActions.update(with: "Updated second")
        try await waitForRender { probe.latestRequest == "Updated second" }

        secondActions.dismiss()
        try await waitForRender { !probe.isPresenting }
    }

    private func waitForRender(_ condition: () -> Bool) async throws {
        let deadline = ContinuousClock.now + .seconds(2)
        while !condition(), ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
        try #require(condition(), "The hosting controller did not render the expected state")
    }
}

@MainActor
private final class RenderProbe {
    var nestedPresenter: PoppyPresenter<String>?
    var hasMismatchedPresenter: Bool?
    var latestRequest: String?
    var latestActions: PoppyHandle<String>?
    private var visibleIDs: Set<UUID> = []
    var isPresenting: Bool { !visibleIDs.isEmpty }

    func content() -> some View {
        VStack {
            NestedPresenterProbe(probe: self)
        }
    }

    func presentation(_ request: String, actions: PoppyHandle<String>) -> some View {
        latestRequest = request
        latestActions = actions
        return Text(request)
            .modifier(TrackVisibility(probe: self))
    }

    private struct NestedPresenterProbe: View {
        @PoppyEnvironmentPresenter<String> private var presenter
        @PoppyEnvironmentPresenter<Int> private var mismatchedPresenter
        let probe: RenderProbe

        var body: some View {
            probe.nestedPresenter = presenter
            probe.hasMismatchedPresenter = mismatchedPresenter != nil
            return Color.clear
        }
    }

    private struct TrackVisibility: ViewModifier {
        let probe: RenderProbe
        @State private var id = UUID()

        func body(content: Content) -> some View {
            content
                .onAppear { _ = probe.visibleIDs.insert(id) }
                .onDisappear { probe.visibleIDs.remove(id) }
        }
    }
}
