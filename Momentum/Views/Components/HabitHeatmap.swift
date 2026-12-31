import SwiftUI

/// A 4-week completion grid (7 day-columns x 4 week-rows) where each day can
/// be tapped to toggle the habit. Future days are dimmed and disabled.
struct HabitHeatmap: View {
    let habit: Habit
    @EnvironmentObject private var store: HabitStore

    private let columns = 7
    private let rows = 4
    private let calendar = Calendar.current

    /// Fixed weekday abbreviations, indexed so 0 = Sunday (Calendar.weekday is 1-based).
    private let weekdaySymbols = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]

    /// The 28 days shown: the three previous weeks plus the current week.
    private var gridDays: [Date] {
        let thisWeek = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        guard let firstDay = calendar.date(byAdding: .weekOfYear, value: -(rows - 1), to: thisWeek) else {
            return []
        }
        return (0..<(columns * rows)).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: firstDay)
        }
    }

    private var today: Date {
        calendar.startOfDay(for: Date())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            headerRow

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: columns), spacing: 6) {
                ForEach(gridDays, id: \.self) { day in
                    dayCell(for: day)
                        .onTapGesture {
                            guard day <= today else { return }
                            store.toggle(habit.id, on: day)
                        }
                }
            }
        }
    }

    private var headerRow: some View {
        // Column headers taken from the first row so they always line up with
        // the calendar's first weekday, whatever the user's locale is.
        let firstRow = gridDays.prefix(columns)
        return HStack(spacing: 6) {
            ForEach(firstRow, id: \.self) { day in
                Text(symbol(for: day))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func symbol(for day: Date) -> String {
        let weekday = calendar.component(.weekday, from: day)
        guard weekday >= 1, weekday <= 7 else { return "" }
        return weekdaySymbols[weekday - 1]
    }

    @ViewBuilder
    private func dayCell(for day: Date) -> some View {
        let state = cellState(for: day)
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(fillColor(for: state))
            .frame(height: 32)
            .overlay {
                if state == .future {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(Color.secondary.opacity(0.3), lineWidth: 1)
                }
            }
            .overlay {
                if isToday(day) {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.6), lineWidth: 1.5)
                }
            }
            .opacity(state == .future ? 0.4 : 1)
            .accessibilityLabel(accessibilityText(for: day))
    }

    private enum CellState {
        case future, notScheduled, incomplete, complete
    }

    private func cellState(for day: Date) -> CellState {
        if day > today { return .future }
        if store.isScheduled(habit, on: day) {
            return store.isDone(habit, on: day) ? .complete : .incomplete
        }
        return .notScheduled
    }

    private func isToday(_ day: Date) -> Bool {
        calendar.isDateInToday(day)
    }

    private func fillColor(for state: CellState) -> Color {
        switch state {
        case .future:
            return Color(.systemGray5)
        case .notScheduled:
            return Color(.systemGray6)
        case .incomplete:
            return habit.color.color.opacity(0.25)
        case .complete:
            return habit.color.color
        }
    }

    private func accessibilityText(for day: Date) -> String {
        let state = cellState(for: day)
        let dayText = day.formatted(date: .abbreviated, time: .omitted)
        switch state {
        case .future:
            return "\(dayText), in the future"
        case .notScheduled:
            return "\(dayText), not scheduled"
        case .incomplete:
            return "\(dayText), not completed, tap to toggle"
        case .complete:
            return "\(dayText), completed, tap to toggle"
        }
    }
}