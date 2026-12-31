import SwiftUI

/// A single row in the habits list: icon, title, weekly progress, streak,
/// and a quick "mark done today" toggle.
struct HabitRow: View {
    let habit: Habit
    @EnvironmentObject private var store: HabitStore

    private var doneToday: Bool {
        store.isDone(habit, on: store.today)
    }

    private var streak: Int {
        store.currentStreak(for: habit)
    }

    var body: some View {
        HStack(spacing: 12) {
            iconBadge

            VStack(alignment: .leading, spacing: 2) {
                Text(habit.title)
                    .font(.body.weight(.medium))

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if streak > 0 {
                streakBadge
            }

            toggleButton
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }

    private var iconBadge: some View {
        ZStack {
            Circle()
                .fill(habit.color.color.opacity(0.2))
                .frame(width: 38, height: 38)

            Image(systemName: habit.symbol)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(habit.color.color)
        }
        .accessibilityHidden(true)
    }

    private var subtitle: String {
        let done = store.scheduledDaysCompletedThisWeek(for: habit)
        let target = max(habit.daysPerWeek, 1)
        return "\(done) of \(target) days this week"
    }

    private var streakBadge: some View {
        VStack(spacing: 2) {
            Image(systemName: "flame.fill")
                .font(.caption)
                .foregroundStyle(.orange)

            Text("\(streak)")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(minWidth: 24)
    }

    private var toggleButton: some View {
        Button {
            store.toggle(habit.id, on: store.today)
        } label: {
            Image(systemName: doneToday ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 24))
                .foregroundStyle(doneToday ? habit.color.color : Color.secondary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(doneToday ? "Mark \(habit.title) as not done today" : "Mark \(habit.title) as done today")
    }
}