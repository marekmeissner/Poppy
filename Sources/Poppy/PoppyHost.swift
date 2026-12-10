import SwiftUI

/// Owns the presentation state for a SwiftUI scene
@MainActor
public struct PoppyHost<Request, Content: View, Presentation: View>: View {
    @State private var center = PoppyCenter<Request>()

    private let content: (PoppyPresenter<Request>) -> Content
    private let presentation: (Request) -> Presentation

    public init(
        @ViewBuilder content: @escaping (PoppyPresenter<Request>) -> Content,
        @ViewBuilder presentation: @escaping (Request) -> Presentation
    ) {
        self.content = content
        self.presentation = presentation
    }

    public var body: some View {
        content(PoppyPresenter(center: center))
            .overlay(alignment: .bottom) {
                if let active = center.active {
                    presentation(active.request)
                        .modifier(PoppySwipeDismissal(center: center, id: active.id))
                        .id(active.id)
                }
            }
    }
}
