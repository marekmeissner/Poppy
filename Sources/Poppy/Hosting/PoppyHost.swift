import SwiftUI

/// Owns the presentation state for a SwiftUI scene
@MainActor
public struct PoppyHost<Request, Content: View, Presentation: View>: View {
    @State private var center = PoppyCenter<Request>()

    private let motion: PoppyMotion
    private let style: PoppyStyle
    private let content: (PoppyPresenter<Request>) -> Content
    private let presentation: (Request, PoppyHandle<Request>) -> Presentation

    public init(
        motion: PoppyMotion = PoppyMotion(),
        style: PoppyStyle = PoppyStyle(),
        @ViewBuilder content: @escaping (PoppyPresenter<Request>) -> Content,
        @ViewBuilder presentation: @escaping (Request, PoppyHandle<Request>) -> Presentation
    ) {
        self.motion = motion
        self.style = style
        self.content = content
        self.presentation = presentation
    }

    public var body: some View {
        content(PoppyPresenter(center: center))
            .overlay(alignment: .bottom) {
                PoppyInteractiveContainer(center: center, motion: motion, style: style, render: presentation)
            }
    }
}
