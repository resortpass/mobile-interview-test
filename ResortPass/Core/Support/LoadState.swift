/// Canonical UI state for any asynchronously loaded screen.
///
/// Views render exhaustively from this enum, which keeps every state (loading /
/// success / empty / error) explicitly reachable, predictable, and trivial to
/// assert in unit tests. "Empty" is represented as `.loaded` with an empty
/// collection so each screen can phrase its own empty copy.
nonisolated enum LoadState<Value: Sendable>: Sendable {
    case idle
    /// `previous` keeps the last results available while a refresh is running,
    /// so the search list doesn't flash empty between keystrokes.
    case loading(previous: Value?)
    case loaded(Value)
    case failed(message: String)
}

nonisolated extension LoadState {
    var isLoading: Bool {
        if case .loading = self { true } else { false }
    }

    /// The most recently known value, if any (including stale data mid-refresh).
    var value: Value? {
        switch self {
        case .loaded(let value): value
        case .loading(let previous): previous
        case .idle, .failed: nil
        }
    }
}

extension LoadState: Equatable where Value: Equatable {}
