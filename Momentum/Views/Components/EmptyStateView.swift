import SwiftUI

/// Shown when the user has no habits yet, with a call to action to add one.
struct EmptyStateView: View {
    var onAdd: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("No habits yet", systemImage: "seal")
                .font(.title2.weight(.semibold))
        } description: {
            Text("Track the routines you want to keep. Tap + to create your first habit.")
        } actions: {
            Button(action: onAdd) {
                Label("Add your first habit", systemImage: "plus")
                    .font(.body.weight(.semibold))
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}