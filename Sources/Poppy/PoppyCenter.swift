import Foundation
import Observation

/// Presentations coordinator,  FIFO queue 
@Observable
@MainActor
final class PoppyCenter<Request> {
    struct Presentation: Identifiable {
        let id: UUID
        var request: Request
        let timeout: Duration?
    }

    private(set) var active: Presentation?
    private var pending: [Presentation] = []

    private let scheduler: PoppyScheduler

    init(clock: any PoppySchedulingClock = PoppySuspendingClock()) {
        self.scheduler = PoppyScheduler(clock: clock)
    }

    /// The timeout is measured from when the presentation becomes active.
    func present(_ request: Request, timeout: Duration? = nil) -> UUID {
        let presentation = Presentation(id: UUID(), request: request, timeout: timeout)
        if active == nil {
            activate(presentation)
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
            activate(pending.isEmpty ? nil : pending.removeFirst())
        } else {
            pending.removeAll { $0.id == id }
        }
    }

    func pauseTimeout(for id: UUID) {
        guard active?.id == id else { return }
        scheduler.pause()
    }

    func resumeTimeout(for id: UUID) {
        guard active?.id == id else { return }
        scheduler.resume()
    }

    private func activate(_ presentation: Presentation?) {
        active = presentation
        guard let presentation, let timeout = presentation.timeout else {
            scheduler.cancel()
            return
        }
        let id = presentation.id
        scheduler.start(after: timeout) { [weak self] in
            self?.dismiss(id)
        }
    }
}
