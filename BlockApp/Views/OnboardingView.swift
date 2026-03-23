import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var manager: ScreenTimeManager

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "lock.shield.fill")
                .font(.system(size: 72))
                .foregroundStyle(.indigo)

            VStack(spacing: 12) {
                Text("Block")
                    .font(.largeTitle.bold())
                Text("Stay focused by blocking distracting apps on a schedule — or right now.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            VStack(alignment: .leading, spacing: 16) {
                FeatureRow(icon: "hand.raised.fill",    color: .indigo,  title: "OS-level blocking",   body: "Apps are blocked by iOS itself — impossible to bypass.")
                FeatureRow(icon: "calendar.badge.clock", color: .orange, title: "Daily schedules",     body: "Automatically block apps during your work or sleep hours.")
                FeatureRow(icon: "timer",               color: .green,   title: "Focus sessions",      body: "Block on demand with a cooldown that prevents cheating.")
            }
            .padding(.horizontal, 24)

            Spacer()

            Button {
                Task { await manager.requestAuthorization() }
            } label: {
                Text("Get Started")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.indigo)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 24)
            }
            .padding(.bottom, 40)
        }
    }
}

private struct FeatureRow: View {
    let icon: String
    let color: Color
    let title: String
    let body: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(body).font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}
