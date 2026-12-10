import Foundation
import Testing
@testable import Poppy

@MainActor
struct PoppySchedulerTests {
    @Test func timeoutsStartWhenPresentationsBecomeActive() {
        let clock = ManualPoppyClock()
        let center = PoppyCenter<String>(clock: clock)
        let first = center.present("First", timeout: 5)
        let second = center.present("Second", timeout: 2)

        clock.advance(by: 4)
        #expect(center.active?.id == first)

        clock.advance(by: 1)
        #expect(center.active?.id == second)

        clock.advance(by: 1)
        #expect(center.active?.id == second)

        clock.advance(by: 1)
        #expect(center.active == nil)
    }

    @Test func resumingUsesOnlyTheRemainingTime() {
        let clock = ManualPoppyClock()
        let center = PoppyCenter<String>(clock: clock)
        let id = center.present("Timed", timeout: 5)

        clock.advance(by: 2)
        center.pauseTimeout(for: id)
        clock.advance(by: 10)
        center.pauseTimeout(for: id)
        #expect(center.active?.id == id)

        center.resumeTimeout(for: id)
        clock.advance(by: 2)
        center.resumeTimeout(for: id)
        #expect(center.active?.id == id)

        clock.advance(by: 1)
        #expect(center.active == nil)
    }

    @Test func dismissingCancelsRunningAndPausedTimeouts() {
        let clock = ManualPoppyClock()
        let center = PoppyCenter<String>(clock: clock)
        let first = center.present("First", timeout: 5)
        let second = center.present("Second", timeout: 10)
        let third = center.present("Persistent")

        center.dismiss(first)
        #expect(clock.scheduledCount == 1)
        clock.advance(by: 5)
        #expect(center.active?.id == second)

        center.pauseTimeout(for: second)
        center.dismiss(second)
        center.resumeTimeout(for: second)
        #expect(clock.scheduledCount == 0)
        clock.advance(by: 10)
        #expect(center.active?.id == third)
    }

    @Test func aZeroTimeoutFiresOnTheNextClockTurn() {
        let clock = ManualPoppyClock()
        let center = PoppyCenter<String>(clock: clock)
        let id = center.present("Immediate", timeout: 0)

        #expect(center.active?.id == id)
        clock.advance(by: 0)
        #expect(center.active == nil)
    }
}

@MainActor
private final class ManualPoppyClock: PoppySchedulingClock {
    private struct ScheduledAction {
        let id: Int
        let deadline: TimeInterval
        let action: @MainActor () -> Void
    }

    private(set) var now: TimeInterval = 0
    private var nextID = 0
    private var actions: [ScheduledAction] = []

    var scheduledCount: Int { actions.count }

    func schedule(
        at deadline: TimeInterval,
        action: @escaping @MainActor () -> Void
    ) -> @MainActor () -> Void {
        let id = nextID
        nextID += 1
        actions.append(ScheduledAction(id: id, deadline: deadline, action: action))
        return { [weak self] in
            self?.actions.removeAll { $0.id == id }
        }
    }

    func advance(by duration: TimeInterval) {
        let target = now + duration
        while let next = actions.min(by: { $0.deadline < $1.deadline }), next.deadline <= target {
            now = next.deadline
            actions.removeAll { $0.id == next.id }
            next.action()
        }
        now = target
    }
}
