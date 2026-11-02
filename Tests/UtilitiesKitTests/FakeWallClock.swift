import Foundation
import Synchronization
import UtilitiesKit

internal final class FakeWallClock: WallClock {
    private struct State {
        var instant: Date
        var nextStreamID = 0
        var continuations: [Int: AsyncStream<Void>.Continuation] = [:]
    }

    private let state: Mutex<State>

    internal init(instant: Date) {
        state = Mutex(State(instant: instant))
    }

    internal var instant: Date {
        get { state.withLock { $0.instant } }
        set { state.withLock { $0.instant = newValue } }
    }

    internal var streamCount: Int {
        state.withLock { $0.continuations.count }
    }

    internal func now() -> Date {
        instant
    }

    internal func timeChanges() -> AsyncStream<Void> {
        let (stream, continuation) = AsyncStream<Void>.makeStream(bufferingPolicy: .bufferingNewest(1))
        let streamID = state.withLock { state in
            let streamID = state.nextStreamID
            state.nextStreamID += 1
            state.continuations[streamID] = continuation
            return streamID
        }
        continuation.onTermination = { [weak self] _ in
            self?.dropStream(streamID)
        }
        return stream
    }

    internal func deliverTimeChange() {
        let continuations = state.withLock { Array($0.continuations.values) }
        for continuation in continuations {
            continuation.yield()
        }
    }

    private func dropStream(_ streamID: Int) {
        _ = state.withLock { $0.continuations.removeValue(forKey: streamID) }
    }
}
