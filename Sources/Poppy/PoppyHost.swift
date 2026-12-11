import SwiftUI

/// Owns the presentation state for a SwiftUI scene
@MainActor
public struct PoppyHost<Request, Content: View, Presentation: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
        let motion = motion.resolved(reduceMotion: reduceMotion)
        return content(PoppyPresenter(center: center))
            .overlay(alignment: .bottom) {
                ZStack {
                    if let active = center.active {
                        style.apply(to: PoppyContent(active: active, center: center, render: presentation))
                            .modifier(PoppySwipeDismissal(
                                center: center,
                                id: active.id,
                                snapBack: motion.swipeSnapBack
                            ))
                            .id(active.id)
                            .transition(motion.transition)
                    }
                }
                .animation(motion.presentation ?? motion.dismissal, value: center.active?.id)
            }
    }
}
