import Foundation
import FoundationModels

// MARK: - Journal Analysis

@Generable
struct JournalAnalysis: Codable {
    @Guide(description: "The primary mood expressed")
    var mood: String

    @Guide(description: "Secondary emotions detected")
    var emotions: [String]

    @Guide(description: "Main topics or themes discussed")
    var themes: [String]

    @Guide(description: "Things the writer expressed gratitude for")
    var gratitude: [String]

    @Guide(description: "Worries or concerns mentioned")
    var concerns: [String]

    @Guide(description: "A thoughtful follow-up question for deeper reflection")
    var reflectionPrompt: String
}

// MARK: - Weekly Summary

@Generable
struct WeeklySummary: Codable {
    @Guide(description: "Overall mood trend for the week")
    var moodTrend: String

    @Guide(description: "Most common themes across entries")
    var topThemes: [String]

    @Guide(description: "Positive patterns noticed")
    var positivePatterns: [String]

    @Guide(description: "Areas that may need attention")
    var areasOfConcern: [String]

    @Guide(description: "Encouragement or insight based on the week")
    var insight: String
}
