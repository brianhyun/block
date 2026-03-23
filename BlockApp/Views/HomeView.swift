import SwiftUI
import FamilyControls

struct HomeView: View {
    @EnvironmentObject var manager: ScreenTimeManager
    @State private var showAppPicker = false
    @State private var showSessionSetup = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let session = manager.activeSession {
                        ActiveSessionCard(session: session)
                    } else {
                        IdleCard(showSessionSetup: $showSessionSetup)
                    }

                    AppSelectionCard(showPicker: $showAppPicker)
                }
                .padding()
            }
            .navigationTitle("Block")
            .sheet(isPresented: $showAppPicker) {
                AppPickerSheet()
            }
            .sheet(isPresented: $showSessionSetup) {
                SessionSetupView()
            }
        }
    }
}

// MARK: - Idle state

private struct IdleCard: View {
    @Binding var showSessionSetup: Bool

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.green)
            Text("No active session")
                .font(.title3.bold())
            Text("Start a focus session to block distracting apps right now.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                showSessionSetup = true
            } label: {
                Label("Start Session", systemImage: "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.indigo)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding(24)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}

// MARK: - Active session card

private struct ActiveSessionCard: View {
    @EnvironmentObject var manager: ScreenTimeManager
    let session: BlockSession

    @State private var showEndConfirm = false
    @State private var pin = ""
    @State private var wrongPin = false
    @State private var now = Date()

    private let storedPin = "1234" // TODO: replace with Keychain-stored PIN
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.name)
                        .font(.title3.bold())
                    Text("Started \(session.startedAt.formatted(.relative(presentation: .named)))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "lock.fill")
                    .font(.title2)
                    .foregroundStyle(.indigo)
            }

            if let end = session.endsAt {
                ProgressView(value: progress(end: end))
                    .tint(.indigo)
                Text(end, style: .timer)
                    .font(.title2.monospacedDigit().bold())
                    .foregroundStyle(.indigo)
            }

            if !session.isCooldownOver {
                CooldownBadge(remaining: session.remainingCooldown, now: now)
            }

            Button(role: .destructive) {
                showEndConfirm = true
            } label: {
                Text(session.isCooldownOver ? "End Session" : "End Early…")
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.red.opacity(0.12))
                    .foregroundStyle(.red)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(24)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
        .onReceive(timer) { now = $0 }
        .sheet(isPresented: $showEndConfirm) {
            EndSessionSheet(wrongPin: $wrongPin) { enteredPin in
                if session.isCooldownOver || enteredPin == storedPin {
                    manager.endSession()
                    showEndConfirm = false
                    wrongPin = false
                } else {
                    wrongPin = true
                }
            }
            .presentationDetents([.medium])
        }
    }

    private func progress(end: Date) -> Double {
        let total = end.timeIntervalSince(session.startedAt)
        let elapsed = now.timeIntervalSince(session.startedAt)
        return min(max(elapsed / total, 0), 1)
    }
}

private struct CooldownBadge: View {
    let remaining: TimeInterval
    let now: Date

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "timer")
            Text("Cooldown: \(Int(remaining))s remaining")
                .font(.caption.bold())
        }
        .foregroundStyle(.orange)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.orange.opacity(0.12), in: Capsule())
    }
}

private struct EndSessionSheet: View {
    @Binding var wrongPin: Bool
    @State private var pin = ""
    let onSubmit: (String) -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 40))
                .foregroundStyle(.orange)
            Text("End session early?")
                .font(.title3.bold())
            Text("Enter your PIN to unlock.")
                .foregroundStyle(.secondary)

            SecureField("PIN", text: $pin)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal, 32)

            if wrongPin {
                Text("Incorrect PIN")
                    .foregroundStyle(.red)
                    .font(.caption)
            }

            Button("Confirm") { onSubmit(pin) }
                .buttonStyle(.borderedProminent)
                .tint(.red)
        }
        .padding(32)
    }
}

// MARK: - App selection card

private struct AppSelectionCard: View {
    @EnvironmentObject var manager: ScreenTimeManager
    @Binding var showPicker: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Blocked Apps")
                .font(.headline)

            let count = manager.currentSelection.applicationTokens.count
            if count == 0 {
                Text("No apps selected. Tap to choose which apps to block.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text("\(count) app\(count == 1 ? "" : "s") selected")
                    .font(.subheadline)
                    .foregroundStyle(.indigo)
            }

            Button {
                showPicker = true
            } label: {
                Label("Choose Apps", systemImage: "app.badge.checkmark")
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.indigo.opacity(0.1))
                    .foregroundStyle(.indigo)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}
