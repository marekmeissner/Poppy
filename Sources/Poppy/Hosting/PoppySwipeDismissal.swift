import SwiftUI

@MainActor
struct PoppySwipeDismissal<Request>: ViewModifier {
    let center: PoppyCenter<Request>
    let id: UUID
    var snapBack: Animation?

    @GestureState private var translation: CGSize?

    func body(content: Content) -> some View {
        content
            .offset(y: translation.map { isDownward($0) ? $0.height : 0 } ?? 0)
            .animation(translation == nil ? snapBack : nil, value: translation == nil)
            .simultaneousGesture(
                DragGesture(coordinateSpace: .global)
                    .updating($translation) { value, translation, _ in
                        translation = value.translation
                    }
                    .onEnded { value in
                        endDrag(translation: value.translation)
                    }
            )
            .onChange(of: translation != nil) { _, isDragging in
                dragActivityChanged(isDragging)
            }
            .onDisappear {
                dragActivityChanged(false)
            }
    }

    func dragActivityChanged(_ isDragging: Bool) {
        if isDragging {
            center.pauseTimeout(for: id)
        } else {
            center.resumeTimeout(for: id)
        }
    }

    func endDrag(translation: CGSize) {
        if isDownward(translation), translation.height >= 80 {
            center.dismiss(id)
        } else {
            dragActivityChanged(false)
        }
    }

    private func isDownward(_ translation: CGSize) -> Bool {
        translation.height > abs(translation.width)
    }
}
