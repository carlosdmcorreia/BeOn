//
//  TimerModel.swift
//  BeOn
//
//  Created by Carlos Correia on 05/08/2025.
//

import Foundation
import Combine

final class TimerModel: ObservableObject {
    @Published var timeRemaining: Int
    @Published var originalDuration: Int
    @Published var isActive = false
    @Published var isPaused = false
    @Published var completedSessions = 0

    private var timer: Timer?

    init(minutes: Int) {
        self.timeRemaining = minutes * 60
        self.originalDuration = minutes * 60
    }

    func start() {
        isActive = true
        isPaused = false

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.complete()
            }
        }
    }

    func pause() {
        isActive = false
        isPaused = true
        timer?.invalidate()
    }

    func reset(to minutes: Int) {
        timer?.invalidate()
        isActive = false
        isPaused = false
        timeRemaining = minutes * 60
        originalDuration = minutes * 60
    }

    func complete() {
        timer?.invalidate()
        isActive = false
        isPaused = false
        timeRemaining = originalDuration
        completedSessions += 1
        saveStats()
    }

    func loadStats() {
        completedSessions = UserDefaults.standard.integer(forKey: "CompletedSessions")
    }

    private func saveStats() {
        UserDefaults.standard.set(completedSessions, forKey: "CompletedSessions")
    }
}
