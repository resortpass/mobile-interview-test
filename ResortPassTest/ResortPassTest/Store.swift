import Combine
import SwiftUI

@MainActor
protocol Reducer {
    associatedtype State
    associatedtype Action

    func reduce(into state: inout State, action: Action) -> Effect<Action>
}

enum Effect<Action> {
    case none
    case run(
        id: AnyHashable? = nil,
        cancelInFlight: Bool = false,
        operation: @Sendable (@MainActor @escaping (Action) -> Void) async -> Void
    )
    case cancel(id: AnyHashable)
}

@MainActor
final class Store<Feature: Reducer>: ObservableObject {
    @Published private(set) var state: Feature.State

    private let feature: Feature
    private var tasks: [AnyHashable: Task<Void, Never>] = [:]

    init(initialState: Feature.State, feature: Feature) {
        self.state = initialState
        self.feature = feature
    }

    deinit {
        tasks.values.forEach { $0.cancel() }
    }

    func send(_ action: Feature.Action) {
        let effect = feature.reduce(into: &state, action: action)
        handle(effect)
    }

    func binding<Value>(
        get: @escaping (Feature.State) -> Value,
        send action: @escaping (Value) -> Feature.Action
    ) -> Binding<Value> {
        Binding(
            get: { get(self.state) },
            set: { self.send(action($0)) }
        )
    }

    private func handle(_ effect: Effect<Feature.Action>) {
        switch effect {
        case .none:
            break
        case let .cancel(id):
            tasks[id]?.cancel()
            tasks[id] = nil
        case let .run(id, cancelInFlight, operation):
            if let id, cancelInFlight {
                tasks[id]?.cancel()
            }

            let task = Task { @MainActor [weak self] in
                await operation { [weak self] action in
                    self?.send(action)
                }

                guard let id else { return }
                self?.tasks[id] = nil
            }

            if let id {
                tasks[id] = task
            }
        }
    }
}
