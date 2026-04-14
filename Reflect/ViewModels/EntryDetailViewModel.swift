import SwiftUI
import SwiftData

@MainActor
@Observable
final class EntryDetailViewModel {

    // MARK: - State

    var isAnalyzing = false
    var analysisError: String?
    var aiAvailable: Bool = false

    // MARK: - Services

    private let analysisService = JournalAnalysisService()

    // MARK: - Init

    init() {
        aiAvailable = analysisService.checkAvailability()
    }

    // MARK: - Analyze Entry

    func analyzeEntry(_ entry: JournalEntry, context: ModelContext) async {
        guard !entry.isAnalyzed else { return }
        guard aiAvailable else {
            analysisError = "Apple Intelligence is not available on this device."
            return
        }

        isAnalyzing = true
        analysisError = nil

        do {
            let analysis = try await analysisService.analyzeEntry(text: entry.text)
            entry.mood = analysis.mood
            entry.emotions = analysis.emotions
            entry.themes = analysis.themes
            entry.gratitude = analysis.gratitude
            entry.concerns = analysis.concerns
            entry.reflectionPrompt = analysis.reflectionPrompt
            entry.isAnalyzed = true
            try? context.save()
        } catch {
            analysisError = "Analysis failed. Please try again."
        }

        isAnalyzing = false
    }
}
