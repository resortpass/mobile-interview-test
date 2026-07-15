import Foundation
@testable import ResortPass_Search

/// A `Clock` whose `sleep` returns immediately, recording each requested
/// duration. It deliberately does NOT check cancellation in `sleep`: that
/// models the production race where the sleep's continuation was already
/// queued when the cancel landed, so post-sleep code runs on a cancelled
/// task.
final class ImmediateClock: Clock, @unchecked Sendable {
    struct Instant: InstantProtocol {
        var offset: Duration

        func advanced(by duration: Duration) -> Instant {
            Instant(offset: offset + duration)
        }

        func duration(to other: Instant) -> Duration {
            other.offset - offset
        }

        static func < (lhs: Instant, rhs: Instant) -> Bool {
            lhs.offset < rhs.offset
        }
    }

    var now: Instant { Instant(offset: .zero) }
    var minimumResolution: Duration { .zero }

    private let lock = NSLock()
    private var recordedSleepDurations: [Duration] = []

    var sleepDurations: [Duration] {
        lock.withLock { recordedSleepDurations }
    }

    func sleep(until deadline: Instant, tolerance: Duration?) async throws {
        let duration = now.duration(to: deadline)
        lock.withLock { recordedSleepDurations.append(duration) }
    }
}
