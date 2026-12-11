@MainActor
protocol PoppySchedulingClock {
    /// Elapsed time from the clock's origin
    var now: Duration { get }

    /// Schedules an action for a later turn and returns a closure that cancels it
    func schedule(
        at deadline: Duration,
        action: @escaping @MainActor () -> Void
    ) -> @MainActor () -> Void
}

@MainActor
struct PoppySuspendingClock: PoppySchedulingClock {
    private let origin = SuspendingClock.now

    var now: Duration { origin.duration(to: SuspendingClock.now) }

    func schedule(
        at deadline: Duration,
        action: @escaping @MainActor () -> Void
    ) -> @MainActor () -> Void {
        let instant = origin + deadline
        let task = Task {
            do {
                try await Task.sleep(until: instant, clock: .suspending)
                try Task.checkCancellation()
                action()
            } catch {
                // A cancelled sleep does not deliver its action.
            }
        }
        return { task.cancel() }
    }
}

@MainActor
final class PoppyScheduler {
    private enum State {
        case idle
        case running(deadline: Duration, cancel: @MainActor () -> Void)
        case paused(remaining: Duration)
    }

    private let clock: any PoppySchedulingClock
    private var state: State = .idle
    private var onTimeout: (@MainActor () -> Void)?

    init(clock: any PoppySchedulingClock) {
        self.clock = clock
    }

    isolated deinit {
        cancel()
    }

    func start(after duration: Duration, onTimeout: @escaping @MainActor () -> Void) {
        cancel()
        self.onTimeout = onTimeout
        schedule(after: max(.zero, duration))
    }

    func pause() {
        guard case let .running(deadline, cancel) = state else { return }
        cancel()
        state = .paused(remaining: max(.zero, deadline - clock.now))
    }

    func resume() {
        guard case let .paused(remaining) = state else { return }
        schedule(after: remaining)
    }

    func cancel() {
        if case let .running(_, cancel) = state {
            cancel()
        }
        state = .idle
        onTimeout = nil
    }

    private func schedule(after delay: Duration) {
        let deadline = clock.now + delay
        let cancel = clock.schedule(at: deadline) { [weak self] in
            self?.fire()
        }
        state = .running(deadline: deadline, cancel: cancel)
    }

    private func fire() {
        let action = onTimeout
        state = .idle
        onTimeout = nil
        action?()
    }
}
