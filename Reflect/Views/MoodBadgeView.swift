import SwiftUI

struct MoodBadgeView: View {
    let mood: String?

    var body: some View {
        ZStack {
            Circle()
                .fill(moodColor.opacity(0.15))
                .frame(width: 44, height: 44)

            Text(moodEmoji)
                .font(.title2)
        }
    }

    private var moodColor: Color {
        guard let mood else { return .gray }
        return Color.color(for: mood)
    }

    private var moodEmoji: String {
        guard let mood else { return "📝" }
        return Color.emoji(for: mood)
    }
}

#Preview {
    HStack(spacing: 16) {
        MoodBadgeView(mood: "happy")
        MoodBadgeView(mood: "calm")
        MoodBadgeView(mood: "anxious")
        MoodBadgeView(mood: "grateful")
        MoodBadgeView(mood: nil)
    }
}
