import SwiftUI

/// The app's main screen: a list of all habits with a summary header,
/// swipe-to-delete, and an "add habit" sheet.
struct HabitListView: View {
    @EnvironmentObject private var store: HabitStore
    @State private var showingAdd = false
    @State private var path: [HabitRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if store.habits.isEmpty {
                    EmptyStateView { showingAdd = true }
                } else {
                    habitList
                }
            }
            .navigationTitle("Momentum")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .accessibilityLabel("Add habit")
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddHabitView()
                    .environmentObject(store)
            }
            .navigationDestination(for: HabitRoute.self) { route in
                switch route {
                case .detail(let id):
                    HabitDetailView(habitID: id)
                        .environmentObject(store)
                }
            }
        }
        .tint(.accentColor)
    }

    private var habitList: some View {
        List {
            Section {
                ForEach(store.habits) { habit in
                    NavigationLink(value: HabitRoute.detail(id: habit.id)) {
                        HabitRow(habit: habit)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            withAnimation {
                                store.delete(habit)
                            }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
                .onDelete(perform: delete)
                .onMove(perform: move)
            } header: {
                Text("All habits")
            } footer: {
                Text("Swipe left to delete. Tap a habit to see its history.")
                    .font(.caption)
            }
        }
        .listStyle(.insetGrouped)
    }

    private func delete(at offsets: IndexSet) {
        withAnimation {
            store.delete(at: offsets)
        }
    }

    private func move(source: IndexSet, destination: Int) {
        store.move(from: source, to: destination)
    }
}

/// Navigation destinations for the app. Using a dedicated route type keeps
/// `NavigationStack`'s path type-safe and avoids passing whole models around.
enum HabitRoute: Hashable {
    case detail(id: UUID)
}

#Preview {
    HabitListView()
        .environmentObject(HabitStore(defaults: UserDefaults(suiteName: "preview")!))
}