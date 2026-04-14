import SwiftUI
import SwiftData

struct JournalListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \JournalEntry.date, order: .reverse) private var entries: [JournalEntry]
    @State private var viewModel = JournalListViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    emptyState
                } else {
                    entryList
                }
            }
            .navigationTitle("Reflect")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.showInsights = true
                    } label: {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                    }
                    .tint(Color.reflectAccent)
                }
                ToolbarItem(placement: .bottomBar) {
                    Button {
                        viewModel.showNewEntry = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("New Entry")
                                .fontWeight(.semibold)
                        }
                    }
                    .tint(Color.reflectAccent)
                }
            }
            .sheet(isPresented: $viewModel.showNewEntry) {
                NewEntryView()
            }
            .sheet(isPresented: $viewModel.showInsights) {
                InsightsView()
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 20) {
            PrivacyBannerView()

            Spacer()

            VStack(spacing: 16) {
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(Color.reflectAccent.opacity(0.6))

                Text("Start Your Journal")
                    .font(.title2.weight(.semibold))

                Text("Write freely. AI will help you understand your thoughts and emotions.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }

            Spacer()
        }
    }

    // MARK: - Entry List

    private var entryList: some View {
        List {
            PrivacyBannerView()
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)

            ForEach(groupedByDate, id: \.key) { date, dayEntries in
                Section {
                    ForEach(dayEntries) { entry in
                        NavigationLink(destination: EntryDetailView(entry: entry)) {
                            entryRow(entry)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            viewModel.deleteEntry(dayEntries[index], context: modelContext)
                        }
                    }
                } header: {
                    Text(date, style: .date)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.reflectAccent)
                }
            }
        }
        .listStyle(.plain)
    }

    // MARK: - Entry Row

    private func entryRow(_ entry: JournalEntry) -> some View {
        HStack(spacing: 12) {
            MoodBadgeView(mood: entry.mood)

            VStack(alignment: .leading, spacing: 4) {
                Text(entry.text.prefix(80).replacingOccurrences(of: "\n", with: " "))
                    .font(.body)
                    .lineLimit(2)
                    .foregroundStyle(.primary)

                HStack(spacing: 8) {
                    Text(entry.date, style: .time)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if let mood = entry.mood {
                        Text(mood.capitalized)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color.color(for: mood))
                    }

                    if !entry.themes.isEmpty {
                        Text(entry.themes.first ?? "")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Grouping

    private var groupedByDate: [(key: Date, value: [JournalEntry])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: entries) { entry in
            calendar.startOfDay(for: entry.date)
        }
        return grouped.sorted { $0.key > $1.key }
    }
}

#Preview {
    JournalListView()
        .modelContainer(for: JournalEntry.self, inMemory: true)
}
