import SwiftUI
import SwiftData

@MainActor
@Observable
final class JournalListViewModel {

    // MARK: - State

    var showNewEntry = false
    var showInsights = false

    // MARK: - Delete

    func deleteEntry(_ entry: JournalEntry, context: ModelContext) {
        context.delete(entry)
        try? context.save()
    }
}
