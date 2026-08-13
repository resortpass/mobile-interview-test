import Foundation
import Combine

/// Standard ViewModel state for a Loading, Content, Error (LCE) pattern.
enum ViewModelState<T: Equatable>: Equatable {

    case loading
    case content(T)
    case error(Error)

    static func == (lhs: ViewModelState<T>, rhs: ViewModelState<T>) -> Bool {
        switch (lhs, rhs) {
        case (.loading, .loading):
            return true
        case let (.content(lhsContent), .content(rhsContent)):
            return lhsContent == rhsContent
        case let (.error(lhsError), .error(rhsError)):
            return type(of: lhsError) == type(of: rhsError) && lhsError.localizedDescription == rhsError.localizedDescription
        default:
            /// all other variants should be false
            return false
        }
    }
}

/**
 ViewModel base made for extending when adhering to a LCE pattern.

 ```
 class MyViewModel: ObservableObject<ContentObject> {
 // access to state and updating the state are always here.

 }

 ```
 */
class ObservableViewModel<T: Equatable>: ObservableObject {
    
    @Published var state: ViewModelState<T> = .loading

    func updateState(_ state: ViewModelState<T>, completion: (() -> Void)? = nil) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async {
                self.updateState(state, completion: completion)
            }
            return
        }

        self.state = state

        if let completion = completion {
            completion()
        }
    }

}
