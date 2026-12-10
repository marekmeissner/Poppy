import SwiftUI

/// Configures the animations used by `PoppyHost`
///
/// Pass `nil` to disable an individual animation. Reduce Motion disables all three
public struct PoppyMotion: Sendable {
    public let presentation: Animation?
    public let dismissal: Animation?
    public let swipeSnapBack: Animation?

    public init(
        presentation: Animation? = .smooth(duration: 0.3),
        dismissal: Animation? = .easeIn(duration: 0.2),
        swipeSnapBack: Animation? = .snappy(duration: 0.3)
    ) {
        self.presentation = presentation
        self.dismissal = dismissal
        self.swipeSnapBack = swipeSnapBack
    }

    func resolved(reduceMotion: Bool) -> Self {
        if reduceMotion {
            return Self(presentation: nil, dismissal: nil, swipeSnapBack: nil)
        }
        return self
    }

    var transition: AnyTransition {
        let slide = AnyTransition.move(edge: .bottom).combined(with: .opacity)
        return .asymmetric(
            insertion: presentation.map { slide.animation($0) } ?? .identity,
            removal: dismissal.map { slide.animation($0) } ?? .identity
        )
    }
}
