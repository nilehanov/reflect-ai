import Foundation
import FoundationModels

@MainActor
final class JournalAnalysisService {

    // MARK: - Availability

    /// Returns `true` when on-device Foundation Models are ready.
    func checkAvailability() -> Bool {
        let model = SystemLanguageModel.default
        switch model.availability {
        case .available: return true
        default: return false
        }
    }

    // MARK: - Journal Entry Analysis

    /// Analyzes a journal entry and returns extracted mood intelligence.
    func analyzeEntry(text: String) async throws -> JournalAnalysis {
        let session = LanguageModelSession()
        let prompt = """
        You are a compassionate and insightful journaling companion. Carefully read the \
        following journal entry and analyze the writer's emotional state. Extract the \
        primary mood, secondary emotions, themes discussed, things they expressed \
        gratitude for, any worries or concerns, and generate a thoughtful follow-up \
        question that would help them reflect more deeply.

        JOURNAL ENTRY:
        \(text)
        """

        let response = try await session.respond(
            to: prompt,
            generating: JournalAnalysis.self
        )
        return response.content
    }

    // MARK: - Weekly Summary

    /// Generates a weekly summary from multiple journal entries.
    func generateWeeklySummary(entries: [String]) async throws -> WeeklySummary {
        let session = LanguageModelSession()
        let combined = entries.enumerated().map { index, entry in
            "Entry \(index + 1):\n\(entry)"
        }.joined(separator: "\n\n---\n\n")

        let prompt = """
        You are a compassionate wellness coach reviewing a person's journal entries from \
        the past week. Analyze the overall mood trend, identify common themes, notice \
        positive patterns, flag areas that may need attention, and provide encouraging \
        insight or wisdom.

        THIS WEEK'S JOURNAL ENTRIES:
        \(combined)
        """

        let response = try await session.respond(
            to: prompt,
            generating: WeeklySummary.self
        )
        return response.content
    }
}
