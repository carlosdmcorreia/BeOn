import Foundation

protocol FocusTimerServiceProtocol {
    func loadCompletedSessions() -> Int
    func saveCompletedSessions(_ count: Int)
}

class FocusTimerService: FocusTimerServiceProtocol {
    private let completedSessionsKey = "CompletedSessions"
    
    func loadCompletedSessions() -> Int {
        UserDefaults.standard.integer(forKey: completedSessionsKey)
    }
    
    func saveCompletedSessions(_ count: Int) {
        UserDefaults.standard.set(count, forKey: completedSessionsKey)
    }
}
