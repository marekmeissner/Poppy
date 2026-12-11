import SwiftUI

@MainActor
struct PoppyInteractiveContainer<Request, Presentation: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let center: PoppyCenter<Request>
    let motion: PoppyMotion
    let style: PoppyStyle
    let render: (Request, PoppyHandle<Request>) -> Presentation

    var body: some View {
        let motion = motion.resolved(reduceMotion: reduceMotion)
        let active = center.active

        ZStack {
            if let active {
                style.apply(to: PoppyContent(active: active, center: center, render: render))
                    .modifier(PoppySwipeDismissal(
                        center: center,
                        id: active.id,
                        snapBack: motion.swipeSnapBack
                    ))
                    .id(active.id)
                    .transition(motion.transition)
            }
        }
        .animation(motion.presentation ?? motion.dismissal, value: active?.id)
    }
}
