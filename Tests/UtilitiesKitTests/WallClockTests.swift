import Foundation
import Testing
import UtilitiesKit

internal struct WallClockTests {
    @Test func `AC-8`() throws {
        let later = try Date("2026-11-01T10:00:00Z", strategy: .iso8601)
        let earlier = try Date("2026-10-31T10:00:00Z", strategy: .iso8601)
        let fake = FakeWallClock(instant: later)
        let clock: any WallClock = fake
        #expect(clock.now() == later)
        fake.instant = earlier
        #expect(clock.now() == earlier)
    }

    @Test func `AC-9`() async throws {
        let fake = FakeWallClock(instant: try Date("2026-11-01T10:00:00Z", strategy: .iso8601))
        let clock: any WallClock = fake

        let first = clock.timeChanges()
        let second = clock.timeChanges()
        fake.deliverTimeChange()
        #expect(await changesReceived(by: first) == 1)
        #expect(await changesReceived(by: second) == 1)

        let lagging = clock.timeChanges()
        fake.deliverTimeChange()
        fake.deliverTimeChange()
        fake.deliverTimeChange()
        #expect(await changesReceived(by: lagging) == 1)

        let cancelled = clock.timeChanges()
        let kept = clock.timeChanges()
        #expect(fake.streamCount == 2)
        let consumer = Task {
            var received = 0
            for await _ in cancelled {
                received += 1
            }
            return received
        }
        consumer.cancel()
        #expect(await consumer.value == 0)
        #expect(fake.streamCount == 1)
        fake.deliverTimeChange()
        #expect(await changesReceived(by: kept) == 1)
    }

    private func changesReceived(by stream: AsyncStream<Void>) async -> Int {
        let consumer = Task {
            var received = 0
            for await _ in stream {
                received += 1
            }
            return received
        }
        consumer.cancel()
        return await consumer.value
    }
}
