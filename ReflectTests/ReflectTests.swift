import Testing
@testable import Reflect

@Test func journalEntryCreation() {
    let entry = JournalEntry(text: "Today was a good day.")
    #expect(entry.text == "Today was a good day.")
    #expect(entry.isAnalyzed == false)
    #expect(entry.mood == nil)
}

@Test func journalEntryArrayAccessors() {
    let entry = JournalEntry(
        text: "Test entry",
        emotions: ["happy", "calm"],
        themes: ["work", "family"]
    )
    #expect(entry.emotions == ["happy", "calm"])
    #expect(entry.themes == ["work", "family"])
    #expect(entry.gratitude.isEmpty)
    #expect(entry.concerns.isEmpty)
}
