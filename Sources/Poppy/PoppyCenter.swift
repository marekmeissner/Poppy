import Foundation

/// Presentations coordinator,  FIFO queue 
@MainActor
final class PoppyCenter<Request> {
    struct Presentation: Identifiable {
        let id: UUID
        var request: Request
    }

    private(set) var active: Presentation?
    private var pending: [Presentation] = []

    func present(_ request: Request) -> UUID {
        let presentation = Presentation(id: UUID(), request: request)
        if active == nil {
            active = presentation
        } else {
            pending.append(presentation)
        }
        return presentation.id
    }

    func update(_ id: UUID, with request: Request) {
        if active?.id == id {
            active?.request = request
        } else if let index = pending.firstIndex(where: { $0.id == id }) {
            pending[index].request = request
        }
    }

    func dismiss(_ id: UUID) {
        if active?.id == id {
            active = pending.isEmpty ? nil : pending.removeFirst()
        } else {
            pending.removeAll { $0.id == id }
        }
    }
}
