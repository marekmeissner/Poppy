import SwiftUI

@MainActor
struct PoppyContent<Request, Presentation: View>: View {
    let active: PoppyCenter<Request>.Presentation
    let center: PoppyCenter<Request>
    let render: (Request, PoppyHandle<Request>) -> Presentation

    var body: some View {
        render(active.request, PoppyHandle(id: active.id, center: center))
    }
}
