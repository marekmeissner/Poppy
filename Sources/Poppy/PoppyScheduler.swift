import Foundation

@MainActor
protocol PoppySchedulingClock {
    /// Monotonic seconds from the clock's origin
    var now: TimeInterval { get }

    /// Schedules an action for a later turn and returns a closure that cancels it
    func schedule(
        at deadline: TimeInterval,
        action: @escaping @MainActor () -> Void
    ) -> @MainActor () -> Void
}

@MainActor
struct PoppyDispatchClock: PoppySchedulingClock {
    private let origin = DispatchTime.now()

    var now: TimeInterval {
        TimeInterval(DispatchTime.now().uptimeNanoseconds - origin.uptimeNanoseconds) / 1_000_000_000
    }

    func schedule(
        at deadline: TimeInterval,
        action: @escaping @MainActor () -> Void
    ) -> @MainActor () -> Void {
        let work = DispatchWorkItem {
            MainActor.assumeIsolated { action() }
        }
        DispatchQueue.main.asyncAfter(deadline: origin + deadline, execute: work)
        return { work.cancel() }
    }
}

@MainActor
final class PoppyScheduler {
    private enum State {
        case idle
        case running(deadline: TimeInterval, cancel: @MainActor () -> Void)
        case paused(remaining: TimeInterval)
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

    func start(after duration: TimeInterval, onTimeout: @escaping @MainActor () -> Void) {
        cancel()
        guard duration.isFinite else { return }
        self.onTimeout = onTimeout
        schedule(after: max(0, duration))
    }

    func pause() {
        guard case let .running(deadline, cancel) = state else { return }
        cancel()
        state = .paused(remaining: max(0, deadline - clock.now))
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

    private func schedule(after delay: TimeInterval) {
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
