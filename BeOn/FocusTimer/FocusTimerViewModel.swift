import Foundation
import Combine

class FocusTimerViewModel: ObservableObject {
    @Published var timeRemaining: Int
    @Published var originalDuration: Int
    @Published var isActive: Bool = false
    @Published var selectedMinutes: Int
    @Published var completedSessions: Int = 0
    @Published var showingStats: Bool = false
    
    private var timer: Timer?
    private let timerOptions = [15, 25, 30, 45, 60]
    private let service: FocusTimerServiceProtocol
    
    var progress: Double {
        guard originalDuration > 0 else { return 0 }
        return Double(originalDuration - timeRemaining) / Double(originalDuration)
    }
    
    var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var statusText: String {
        if isActive {
            return "Focus Mode"
        } else if timeRemaining < originalDuration {
            return "Paused"
        } else {
            return "Ready"
        }
    }
    
    var timerOptionsList: [Int] { timerOptions }
    
    init(service: FocusTimerServiceProtocol = FocusTimerService()) {
        self.service = service
        self.selectedMinutes = 25
        self.timeRemaining = 25 * 60
        self.originalDuration = 25 * 60
        loadStats()
    }
    
    func toggleTimer() {
        isActive ? pauseTimer() : startTimer()
    }
    
    func startTimer() {
        isActive = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.completeTimer()
            }
        }
    }
    
    func pauseTimer() {
        isActive = false
        timer?.invalidate()
        timer = nil
    }
    
    func resetTimer(to minutes: Int) {
        timer?.invalidate()
        timer = nil
        isActive = false
        timeRemaining = minutes * 60
        originalDuration = minutes * 60
    }
    
    func completeTimer() {
        timer?.invalidate()
        timer = nil
        isActive = false
        completedSessions += 1
        saveStats()
        timeRemaining = originalDuration
    }
    
    func loadStats() {
        completedSessions = service.loadCompletedSessions()
    }
    
    func saveStats() {
        service.saveCompletedSessions(completedSessions)
    }
}
