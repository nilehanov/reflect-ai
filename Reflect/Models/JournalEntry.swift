import SwiftData
import Foundation

// MARK: - JSON Helpers (file-level)

private func encodeStringArray(_ array: [String]) -> String? {
    guard let data = try? JSONEncoder().encode(array) else { return nil }
    return String(data: data, encoding: .utf8)
}

private func decodeStringArray(_ raw: String?) -> [String] {
    guard let raw, let data = raw.data(using: .utf8),
          let array = try? JSONDecoder().decode([String].self, from: data) else {
        return []
    }
    return array
}

// MARK: - Journal Entry Model

@Model
final class JournalEntry {
    var id: UUID
    var date: Date
    var text: String
    var mood: String?
    var emotionsRaw: String?
    var themesRaw: String?
    var gratitudeRaw: String?
    var concernsRaw: String?
    var reflectionPrompt: String?
    var isAnalyzed: Bool

    // MARK: - Array Accessors

    var emotions: [String] {
        get { decodeStringArray(emotionsRaw) }
        set { emotionsRaw = encodeStringArray(newValue) }
    }

    var themes: [String] {
        get { decodeStringArray(themesRaw) }
        set { themesRaw = encodeStringArray(newValue) }
    }

    var gratitude: [String] {
        get { decodeStringArray(gratitudeRaw) }
        set { gratitudeRaw = encodeStringArray(newValue) }
    }

    var concerns: [String] {
        get { decodeStringArray(concernsRaw) }
        set { concernsRaw = encodeStringArray(newValue) }
    }

    // MARK: - Init

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        text: String,
        mood: String? = nil,
        emotions: [String]? = nil,
        themes: [String]? = nil,
        gratitude: [String]? = nil,
        concerns: [String]? = nil,
        reflectionPrompt: String? = nil,
        isAnalyzed: Bool = false
    ) {
        self.id = id
        self.date = date
        self.text = text
        self.mood = mood
        self.emotionsRaw = emotions.flatMap { encodeStringArray($0) }
        self.themesRaw = themes.flatMap { encodeStringArray($0) }
        self.gratitudeRaw = gratitude.flatMap { encodeStringArray($0) }
        self.concernsRaw = concerns.flatMap { encodeStringArray($0) }
        self.reflectionPrompt = reflectionPrompt
        self.isAnalyzed = isAnalyzed
    }
}
