import SwiftData
import Foundation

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
        get { decodeArray(emotionsRaw) }
        set { emotionsRaw = encodeArray(newValue) }
    }

    var themes: [String] {
        get { decodeArray(themesRaw) }
        set { themesRaw = encodeArray(newValue) }
    }

    var gratitude: [String] {
        get { decodeArray(gratitudeRaw) }
        set { gratitudeRaw = encodeArray(newValue) }
    }

    var concerns: [String] {
        get { decodeArray(concernsRaw) }
        set { concernsRaw = encodeArray(newValue) }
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
        self.emotionsRaw = emotions.flatMap { encodeArray($0) }
        self.themesRaw = themes.flatMap { encodeArray($0) }
        self.gratitudeRaw = gratitude.flatMap { encodeArray($0) }
        self.concernsRaw = concerns.flatMap { encodeArray($0) }
        self.reflectionPrompt = reflectionPrompt
        self.isAnalyzed = isAnalyzed
    }

    // MARK: - JSON Helpers

    private func decodeArray(_ raw: String?) -> [String] {
        guard let raw, let data = raw.data(using: .utf8),
              let array = try? JSONDecoder().decode([String].self, from: data) else {
            return []
        }
        return array
    }

    private func encodeArray(_ array: [String]) -> String? {
        guard let data = try? JSONEncoder().encode(array) else { return nil }
        return String(data: data, encoding: .utf8)
    }
}

private func encodeArray(_ array: [String]) -> String? {
    guard let data = try? JSONEncoder().encode(array) else { return nil }
    return String(data: data, encoding: .utf8)
}
