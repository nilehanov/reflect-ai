import SwiftUI

extension Color {
    // MARK: - Brand Colors

    /// Warm lavender accent used for primary actions and emphasis
    static let reflectAccent = Color(red: 0.55, green: 0.40, blue: 0.85)

    /// Light tint of the accent for subtle backgrounds
    static let reflectAccentLight = Color(red: 0.55, green: 0.40, blue: 0.85).opacity(0.10)

    /// Warm background for cards and surfaces
    static let reflectWarm = Color(red: 0.98, green: 0.96, blue: 0.94)

    // MARK: - Mood Colors

    static let moodHappy = Color.yellow
    static let moodCalm = Color.blue
    static let moodAnxious = Color.orange
    static let moodGrateful = Color.green
    static let moodSad = Color.indigo
    static let moodFrustrated = Color.red
    static let moodReflective = Color.purple
    static let moodEnergetic = Color.pink

    /// Returns a color for the given mood string.
    static func color(for mood: String) -> Color {
        switch mood.lowercased() {
        case "happy", "joyful", "excited":
            return .moodHappy
        case "calm", "peaceful", "relaxed":
            return .moodCalm
        case "anxious", "worried", "nervous":
            return .moodAnxious
        case "grateful", "thankful", "appreciative":
            return .moodGrateful
        case "sad", "down", "melancholy":
            return .moodSad
        case "frustrated", "angry", "irritated":
            return .moodFrustrated
        case "reflective", "thoughtful", "contemplative":
            return .moodReflective
        case "energetic", "motivated", "inspired":
            return .moodEnergetic
        default:
            return .reflectAccent
        }
    }

    /// Returns an emoji for the given mood string.
    static func emoji(for mood: String) -> String {
        switch mood.lowercased() {
        case "happy", "joyful", "excited":
            return "😊"
        case "calm", "peaceful", "relaxed":
            return "😌"
        case "anxious", "worried", "nervous":
            return "😰"
        case "grateful", "thankful", "appreciative":
            return "🙏"
        case "sad", "down", "melancholy":
            return "😢"
        case "frustrated", "angry", "irritated":
            return "😤"
        case "reflective", "thoughtful", "contemplative":
            return "🤔"
        case "energetic", "motivated", "inspired":
            return "⚡"
        default:
            return "📝"
        }
    }
}

// MARK: - Card Style Modifiers

extension View {
    /// Applies the standard Reflect card styling with warm shadow.
    func reflectCard() -> some View {
        self
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
            .shadow(color: .black.opacity(0.02), radius: 2, y: 1)
    }
}
