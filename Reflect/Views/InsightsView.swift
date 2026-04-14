import SwiftUI
import SwiftData

struct InsightsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \JournalEntry.date, order: .reverse) private var entries: [JournalEntry]
    @State private var weeklySummary: WeeklySummary?
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let analysisService = JournalAnalysisService()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Mood chart
                    moodChartSection

                    // Stats
                    statsSection

                    // Weekly summary
                    weeklySummarySection
                }
                .padding(.vertical, 16)
            }
            .navigationTitle("Insights")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .tint(Color.reflectAccent)
                }
            }
        }
    }

    // MARK: - Mood Chart

    private var moodChartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "chart.bar.fill")
                    .foregroundStyle(Color.reflectAccent)
                Text("Mood Overview")
                    .font(.subheadline.weight(.semibold))
            }

            if analyzedEntries.isEmpty {
                Text("Analyze some entries to see mood trends.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                // Simple mood bar chart (last 7 analyzed entries)
                let recent = Array(analyzedEntries.prefix(7)).reversed()
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(Array(recent.enumerated()), id: \.offset) { _, entry in
                        VStack(spacing: 4) {
                            Text(Color.emoji(for: entry.mood ?? ""))
                                .font(.caption)

                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.color(for: entry.mood ?? "").gradient)
                                .frame(width: 30, height: moodBarHeight(for: entry.mood ?? ""))

                            Text(shortDate(entry.date))
                                .font(.system(size: 9))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .reflectCard()
        .padding(.horizontal, 16)
    }

    // MARK: - Stats

    private var statsSection: some View {
        HStack(spacing: 12) {
            statCard(title: "Entries", value: "\(entries.count)", icon: "book.fill", color: .reflectAccent)
            statCard(title: "Analyzed", value: "\(analyzedEntries.count)", icon: "sparkles", color: .moodGrateful)
            statCard(title: "This Week", value: "\(thisWeekCount)", icon: "calendar", color: .moodCalm)
        }
        .padding(.horizontal, 16)
    }

    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(color)
            Text(value)
                .font(.title2.weight(.bold))
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .reflectCard()
    }

    // MARK: - Weekly Summary

    private var weeklySummarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .foregroundStyle(Color.reflectAccent)
                Text("Weekly Insight")
                    .font(.subheadline.weight(.semibold))
            }

            if let summary = weeklySummary {
                VStack(alignment: .leading, spacing: 10) {
                    Label(summary.moodTrend, systemImage: "arrow.up.right")
                        .font(.subheadline.weight(.medium))

                    if !summary.topThemes.isEmpty {
                        Text("Top themes: \(summary.topThemes.joined(separator: ", "))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if !summary.positivePatterns.isEmpty {
                        ForEach(summary.positivePatterns, id: \.self) { pattern in
                            HStack(alignment: .top, spacing: 6) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.caption)
                                    .foregroundStyle(Color.moodGrateful)
                                Text(pattern)
                                    .font(.caption)
                            }
                        }
                    }

                    Text(summary.insight)
                        .font(.subheadline)
                        .italic()
                        .foregroundStyle(.secondary)
                        .lineSpacing(4)
                }
            } else if isLoading {
                HStack(spacing: 8) {
                    ProgressView()
                        .controlSize(.small)
                    Text("Generating weekly insight...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } else if thisWeekAnalyzed.count >= 2 {
                Button {
                    Task { await generateSummary() }
                } label: {
                    HStack {
                        Image(systemName: "sparkles")
                        Text("Generate Weekly Summary")
                            .font(.subheadline.weight(.medium))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.reflectAccent)
            } else {
                Text("Write and analyze at least 2 entries this week to unlock weekly insights.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .reflectCard()
        .padding(.horizontal, 16)
    }

    // MARK: - Helpers

    private var analyzedEntries: [JournalEntry] {
        entries.filter { $0.isAnalyzed }
    }

    private var thisWeekCount: Int {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return entries.filter { $0.date >= weekAgo }.count
    }

    private var thisWeekAnalyzed: [JournalEntry] {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return entries.filter { $0.date >= weekAgo && $0.isAnalyzed }
    }

    private func moodBarHeight(for mood: String) -> CGFloat {
        switch mood.lowercased() {
        case "happy", "joyful", "excited", "energetic", "motivated":
            return 60
        case "grateful", "thankful", "calm", "peaceful":
            return 50
        case "reflective", "thoughtful":
            return 40
        case "anxious", "worried":
            return 35
        case "sad", "frustrated":
            return 25
        default:
            return 40
        }
    }

    private func shortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return formatter.string(from: date)
    }

    @MainActor
    private func generateSummary() async {
        isLoading = true
        errorMessage = nil
        do {
            let texts = thisWeekAnalyzed.map { $0.text }
            weeklySummary = try await analysisService.generateWeeklySummary(entries: texts)
        } catch {
            errorMessage = "Could not generate summary. Please try again."
        }
        isLoading = false
    }
}

#Preview {
    InsightsView()
        .modelContainer(for: JournalEntry.self, inMemory: true)
}
