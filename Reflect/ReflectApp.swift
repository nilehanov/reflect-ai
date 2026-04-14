import SwiftUI
import SwiftData

@main
struct ReflectApp: App {
    var body: some Scene {
        WindowGroup {
            JournalListView()
        }
        .modelContainer(for: [JournalEntry.self])
    }
}
