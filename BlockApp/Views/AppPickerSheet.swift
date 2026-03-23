import SwiftUI
import FamilyControls

/// Wraps Apple's FamilyActivityPicker so the user can choose
/// which apps (and website categories) to block.
struct AppPickerSheet: View {
    @EnvironmentObject var manager: ScreenTimeManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            FamilyActivityPicker(selection: $manager.currentSelection)
                .navigationTitle("Choose Apps to Block")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            SharedDefaults.saveSelection(manager.currentSelection)
                            dismiss()
                        }
                        .bold()
                    }
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                }
        }
    }
}
