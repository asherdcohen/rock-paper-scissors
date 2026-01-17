import Foundation
import SwiftData

@Model
class JournalEntry {
    var id: UUID
    var timestamp: Date
    var rawTranscription: String
    var processedNotes: String
    var mood: Mood
    var moodScore: Double // -1.0 (very negative) to 1.0 (very positive)
    var tags: [String]
    var audioFileName: String?

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        rawTranscription: String = "",
        processedNotes: String = "",
        mood: Mood = .neutral,
        moodScore: Double = 0.0,
        tags: [String] = [],
        audioFileName: String? = nil
    ) {
        self.id = id
        self.timestamp = timestamp
        self.rawTranscription = rawTranscription
        self.processedNotes = processedNotes
        self.mood = mood
        self.moodScore = moodScore
        self.tags = tags
        self.audioFileName = audioFileName
    }
}

enum Mood: String, Codable, CaseIterable {
    case veryPositive = "Very Positive"
    case positive = "Positive"
    case neutral = "Neutral"
    case negative = "Negative"
    case veryNegative = "Very Negative"

    var emoji: String {
        switch self {
        case .veryPositive: return "😄"
        case .positive: return "🙂"
        case .neutral: return "😐"
        case .negative: return "😔"
        case .veryNegative: return "😢"
        }
    }

    var color: String {
        switch self {
        case .veryPositive: return "green"
        case .positive: return "mint"
        case .neutral: return "gray"
        case .negative: return "orange"
        case .veryNegative: return "red"
        }
    }

    static func from(score: Double) -> Mood {
        switch score {
        case 0.5...1.0: return .veryPositive
        case 0.1..<0.5: return .positive
        case -0.1...0.1: return .neutral
        case -0.5..<(-0.1): return .negative
        default: return .veryNegative
        }
    }
}
