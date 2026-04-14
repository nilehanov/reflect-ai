import SwiftUI
import SwiftData

struct EntryDetailView: View {
    @Environment(\.modelContext) private var modelContext
    let entry: JournalEntry
    @State private var viewModel = EntryDetailViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Date and mood header
                headerSection

                // Journal text
                textSection

                // Analysis section
                if entry.isAnalyzed {
                    analysisSection
                } else if viewModel.isAnalyzing {
                    loadingSection
                } else {
                    analyzeButton
                }

                // Error
                if let error = viewModel.analysisError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .padding(.horizontal)
                }
            }
            .padding(.vertical, 16)
        }
        .navigationTitle("Entry")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.date, style: .date)
                    .font(.headline)
                Text(entry.date, style: .time)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let mood = entry.mood {
                VStack(spacing: 4) {
                    Text(Color.emoji(for: mood))
                        .font(.system(size: 36))
                    Text(mood.capitalized)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.color(for: mood))
                }
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Text

    private var textSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(entry.text)
                .font(.body)
                .lineSpacing(6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .reflectCard()
        .padding(.horizontal, 16)
    }

    // MARK: - Analysis

    private var analysisSection: some View {
        VStack(spacing: 12) {
            // Emotions
            if !entry.emotions.isEmpty {
                analysisCard(title: "Emotions", icon: "heart.fill", color: .pink) {
                    FlowLayout(spacing: 8) {
                        ForEach(entry.emotions, id: \.self) { emotion in
                            Text(emotion)
                                .font(.caption.weight(.medium))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.reflectAccentLight)
                                .clipShape(Capsule())
                        }
                    }
                }
            }

            // Themes
            if !entry.themes.isEmpty {
                analysisCard(title: "Themes", icon: "tag.fill", color: .reflectAccent) {
                    FlowLayout(spacing: 8) {
                        ForEach(entry.themes, id: \.self) { theme in
                            Text(theme)
                                .font(.caption.weight(.medium))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.reflectAccent.opacity(0.12))
                                .clipShape(Capsule())
                        }
                    }
                }
            }

            // Gratitude
            if !entry.gratitude.isEmpty {
                analysisCard(title: "Gratitude", icon: "sparkles", color: .moodGrateful) {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(entry.gratitude, id: \.self) { item in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "leaf.fill")
                                    .font(.caption)
                                    .foregroundStyle(Color.moodGrateful)
                                Text(item)
                                    .font(.subheadline)
                            }
                        }
                    }
                }
            }

            // Concerns
            if !entry.concerns.isEmpty {
                analysisCard(title: "Concerns", icon: "exclamationmark.triangle.fill", color: .moodAnxious) {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(entry.concerns, id: \.self) { item in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "circle.fill")
                                    .font(.system(size: 6))
                                    .foregroundStyle(Color.moodAnxious)
                                    .padding(.top, 5)
                                Text(item)
                                    .font(.subheadline)
                            }
                        }
                    }
                }
            }

            // Reflection Prompt
            if let prompt = entry.reflectionPrompt, !prompt.isEmpty {
                analysisCard(title: "Reflect Deeper", icon: "lightbulb.fill", color: .reflectAccent) {
                    Text(prompt)
                        .font(.subheadline)
                        .italic()
                        .foregroundStyle(.secondary)
                        .lineSpacing(4)
                }
            }
        }
    }

    // MARK: - Analysis Card

    private func analysisCard<Content: View>(
        title: String,
        icon: String,
        color: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .reflectCard()
        .padding(.horizontal, 16)
    }

    // MARK: - Loading

    private var loadingSection: some View {
        VStack(spacing: 12) {
            ProgressView()
                .controlSize(.large)
                .tint(Color.reflectAccent)
            Text("Analyzing your entry...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .reflectCard()
        .padding(.horizontal, 16)
    }

    // MARK: - Analyze Button

    private var analyzeButton: some View {
        Button {
            Task {
                await viewModel.analyzeEntry(entry, context: modelContext)
            }
        } label: {
            HStack {
                Image(systemName: "sparkles")
                Text("Analyze Entry")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
        }
        .buttonStyle(.borderedProminent)
        .tint(Color.reflectAccent)
        .padding(.horizontal, 16)
        .disabled(!viewModel.aiAvailable)
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func arrangeSubviews(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x)
        }

        return (CGSize(width: maxX, height: y + rowHeight), positions)
    }
}
