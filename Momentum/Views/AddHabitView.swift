import SwiftUI

/// A modal sheet for creating a new habit: name, icon, color, and the days
/// of the week it's scheduled for.
struct AddHabitView: View {
    @EnvironmentObject private var store: HabitStore
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var symbol = "star"
    @State private var colorKey = HabitColor.all[0].id
    @State private var targetWeekdays: Set<Int> = []

    private let symbols = [
        "star", "heart", "bolt", "flame", "drop", "leaf", "moon", "sun.max",
        "cloud", "bell", "book", "camera", "mic", "headphones", "gamecontroller",
        "palette", "airplane", "car", "bicycle", "fork.knife", "cup.and.saucer",
        "figure.run", "figure.walk", "brain",
    ]

    /// 1 = Sunday ... 7 = Saturday, matching Calendar's weekday numbering.
    private let weekdays: [(tag: String, weekday: Int)] = [
        ("Su", 1), ("Mo", 2), ("Tu", 3), ("We", 4), ("Th", 5), ("Fr", 6), ("Sa", 7),
    ]

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !targetWeekdays.isEmpty
    }

    private var effectiveSymbol: String {
        // Only use the chosen symbol if it's still a valid, known symbol.
        symbols.contains(symbol) ? symbol : "star"
    }

    var body: some View {
        NavigationStack {
            Form {
                section(header: "Name") {
                    TextField("e.g. Read a book", text: $title)
                        .textInputAutocapitalization(.words)
                }

                section(header: "Symbol") {
                    symbolGrid
                }

                section(header: "Color") {
                    colorGrid
                }

                section(header: "Schedule", footer: "Pick the days you want to get done. This helps us estimate your progress.") {
                    weekdaySelector
                }
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                }
            }
        }
        .tint(.accentColor)
    }

    private func section<Content: View>(
        header: String,
        footer: String? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        Section {
            content()
        } header: {
            Text(header)
        } footer: {
            if let footer {
                Text(footer)
            }
        }
    }

    private var symbolGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
            ForEach(symbols, id: \.self) { symbolName in
                Button {
                    symbol = symbolName
                } label: {
                    ZStack {
                        Circle()
                            .fill(symbolName == symbol ? Color.accentColor.opacity(0.2) : Color.clear)
                            .frame(width: 38, height: 38)

                        Image(systemName: symbolName)
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(symbolName == symbol ? Color.accentColor : Color.secondary)
                    }
                    .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }

    private var colorGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 12) {
            ForEach(HabitColor.all) { color in
                Button {
                    colorKey = color.id
                } label: {
                    Circle()
                        .fill(color.color)
                        .frame(width: 32, height: 32)
                        .overlay {
                            if color.id == colorKey {
                                Image(systemName: "checkmark")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(.white)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }

    private var weekdaySelector: some View {
        HStack {
            ForEach(weekdays.indices, id: \.self) { index in
                let entry = weekdays[index]
                Button {
                    if targetWeekdays.contains(entry.weekday) {
                        targetWeekdays.remove(entry.weekday)
                    } else {
                        targetWeekdays.insert(entry.weekday)
                    }
                } label: {
                    Text(entry.tag)
                        .font(.body.weight(.medium))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(
                            targetWeekdays.contains(entry.weekday)
                                ? AnyShapeStyle(Color.accentColor)
                                : AnyShapeStyle(Color(.systemGray5))
                        )
                        .foregroundStyle(
                            targetWeekdays.contains(entry.weekday)
                                ? AnyShapeStyle(.white)
                                : AnyShapeStyle(.primary)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }

    private func save() {
        store.add(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            symbol: effectiveSymbol,
            colorKey: colorKey,
            targetWeekdays: targetWeekdays
        )
        dismiss()
    }
}