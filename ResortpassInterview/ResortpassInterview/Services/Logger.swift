import Foundation

protocol LoggerService {
    func logError(_ error: Error)
}

class Logger: LoggerService {
    func logError(_ error: Error) {
        print("error occurred: %s", error)
    }
}
