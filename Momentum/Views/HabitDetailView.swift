import SwiftUI

/// The habit detail screen: a summary header, a "mark done today" button,
/// key stats, and a 4-week completion heatmap.
struct HabitDetailView: View {
    let habitID: UUID
    @EnvironmentObject private var store: HabitStore
    @Environment(\.dismiss) private var dismiss

    private var habit: Habit? {
        store.habit(habitID)
    }

    var body: some View {
        Group {
            if let habit {
                detailContent(for: habit)
            } else {
                ContentUnavailableView(
                    "Habit not found",
                    systemImage: "questionmark.circle",
                    description: Text("The habit you're looking for could not be found.")
                )
            }
        }
        .navigationTitle("Habit")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func detailContent(for habit: Habit) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header(for: habit)
                toggleSection(for: habit)
                statsSection(for: habit)
                heatmapSection(for: habit)
            }
            .padding()
        }
        .tint(habit.color.color)
    }

    private func header(for habit: Habit) -> some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(habit.color.color.opacity(0.2))
                    .frame(width: 64, height: 64)

                Image(systemName: habit.symbol)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(habit.color.color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(habit.title)
                    .font(.title2.weight(.semibold))

                Text("\(habit.daysPerWeek) days per week")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    private func toggleSection(for habit: Habit) -> some View {
        Button {
            store.toggle(habit.id, on: store.today)
        } label: {
            HStack {
                Image(systemName: doneToday ? "checkmark.circle.fill" : "circle")
                    .font(.title3)

                Text(doneToday ? "Done today" : "Mark as done today")
                    .font(.headline)

                Spacer()
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(doneToday ? habit.color.color.opacity(0.15) : Color(.systemGray6))
            .foregroundStyle(doneToday ? habit.color.color : Color.primary)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func statsSection(for habit: Habit) -> some View {
        HStack(spacing: 12) {
            statCard(
                value: store.currentStreak(for: habit),
                caption: "Current streak",
                symbol: "flame.fill",
                color: .orange
            )

            statCard(
                value: store.bestStreak(for: habit),
                caption: "Best streak",
                symbol: "trophy.fill",
                color: .yellow
            )

            statCard(
                value: totalDone,
                caption: "All-time",
                symbol: "checkmark.seal.fill",
                color: .green
            )
        }
    }

    private func heatmapSection(for habit: Habit) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Last 4 weeks")
                .font(.headline)

            HabitHeatmap(habit: habit)
        }
    }

    private var doneToday: Bool {
        guard let habit else { return false }
        return store.isDone(habit, on: store.today)
    }

    private var totalDone: Int {
        guard let habit else { return 0 }
        return store.totalCompletedDays(for: habit)
    }

    private func statCard(value: Int, caption: String, symbol: String, color: Color) -> some View {
        VStack(spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: symbol)
                Text("\(value)")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(color)
            }

            Text(caption)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}