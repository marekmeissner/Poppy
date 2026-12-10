import Poppy
import SwiftUI
import Testing
import UIKit

@MainActor
struct PoppyHostTests {
    @Test(.serialized, arguments: [false, true])
    func hostRendersTheActiveRequestAndPromotesQueuedRequests(useDefaultStyle: Bool) async throws {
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

        try await waitForRender { probe.presenter != nil }
        #expect(probe.latestRequest == nil)

        let presenter = try #require(probe.presenter)
        let first = presenter.present("First")
        let second = presenter.present("Second")
        try await waitForRender { probe.latestRequest == "First" && probe.isPresenting }

        first.update(with: "Updated first")
        try await waitForRender { probe.latestRequest == "Updated first" }

        first.dismiss()
        try await waitForRender { probe.latestRequest == "Second" && probe.isPresenting }

        second.dismiss()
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
    var presenter: PoppyPresenter<String>?
    var latestRequest: String?
    private var visibleIDs: Set<UUID> = []
    var isPresenting: Bool { !visibleIDs.isEmpty }

    func content(presenter: PoppyPresenter<String>) -> some View {
        self.presenter = presenter
        return Color.clear
    }

    func presentation(_ request: String) -> some View {
        latestRequest = request
        return Text(request)
            .modifier(TrackVisibility(probe: self))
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
