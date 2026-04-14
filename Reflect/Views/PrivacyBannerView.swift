import SwiftUI

struct PrivacyBannerView: View {
    @AppStorage("privacyDismissed") private var dismissed = false

    var body: some View {
        if !dismissed {
            VStack(spacing: 12) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(Color.reflectAccent)

                Text("Your Journal, Your Privacy")
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text("Every word stays on your device. No cloud. No accounts. No data ever leaves your iPhone.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    withAnimation(.easeOut(duration: 0.25)) {
                        dismissed = true
                    }
                } label: {
                    Text("Got it")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.reflectAccent)
            }
            .padding(20)
            .reflectCard()
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .transition(.opacity.combined(with: .move(edge: .top)))
        }
    }
}

#Preview {
    PrivacyBannerView()
}
