import Foundation
@testable import ResortpassInterview

class MockLogger: LoggerService {
    func logError(_ error: any Error) {
        // do nothing for now
    }
}
