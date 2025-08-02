import Foundation

enum Mood: String, CaseIterable {
    case excellent = "😊"
    case good = "🙂"
    case okay = "😐"
    case rough = "😔"
    case terrible = "😞"
    
    var description: String {
        switch self {
        case .excellent: return "Excellent"
        case .good: return "Good"
        case .okay: return "Okay"
        case .rough: return "Rough"
        case .terrible: return "Terrible"
        }
    }
}

struct MoodEntry: Codable {
    let date: Date
    let mood: String
    let notes: String?
    
    init(mood: Mood, notes: String? = nil) {
        self.date = Date()
        self.mood = mood.rawValue
        self.notes = notes
    }
}

struct RoutineItem: Identifiable, Codable {
    let id: UUID
    let title: String
    var isCompleted: Bool
    let createdDate: Date
    
    init(title: String) {
        self.id = UUID()
        self.title = title
        self.isCompleted = false
        self.createdDate = Date()
    }
}

struct Quote {
    let text: String
    let author: String?
    
    static let motivationalQuotes = [
        Quote(text: "The way to get started is to quit talking and begin doing.", author: "Walt Disney"),
        Quote(text: "Don't let yesterday take up too much of today.", author: "Will Rogers"),
        Quote(text: "It's not whether you get knocked down, it's whether you get up.", author: "Vince Lombardi"),
        Quote(text: "We may encounter many defeats but we must not be defeated.", author: "Maya Angelou"),
        Quote(text: "Whether you think you can or you think you can't, you're right.", author: "Henry Ford"),
        Quote(text: "Security is mostly a superstition. Life is either a daring adventure or nothing.", author: "Helen Keller"),
        Quote(text: "The only limit to our realization of tomorrow will be our doubts of today.", author: "Franklin D. Roosevelt"),
        Quote(text: "Creativity is intelligence having fun.", author: "Albert Einstein"),
        Quote(text: "What lies behind us and what lies before us are tiny matters compared to what lies within us.", author: "Ralph Waldo Emerson"),
        Quote(text: "Focus on being productive instead of busy.", author: nil),
        Quote(text: "You are never too old to set another goal or to dream a new dream.", author: "C.S. Lewis"),
        Quote(text: "Success is not final, failure is not fatal: it is the courage to continue that counts.", author: "Winston Churchill")
    ]
}