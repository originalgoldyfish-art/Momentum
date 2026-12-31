import Foundation
import Combine

/// Owns the list of habits, exposes mutations, and persists them to
/// UserDefaults as JSON. Kept as an `ObservableObject` so views refresh
/// automatically when the underlying data changes.
@MainActor
final class HabitStore: ObservableObject {
    @Published private(set) var habits: [Habit] = []

    private let defaults: UserDefaults
    private let storageKey = "momentum.habits.v1"
    private let calendar: Calendar

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.calendar = Calendar.current

        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([Habit].self, from: data) {
            self.habits = decoded
        }
    }

    // MARK: - Calendar helpers

    /// Today's date normalized to the start of the day, in the current calendar.
    var today: Date {
        calendar.startOfDay(for: Date())
    }

    /// The first day of the week containing `date` (per the calendar's first weekday).
    func startOfWeek(containing date: Date) -> Date {
        let interval = calendar.dateInterval(of: .weekOfYear, for: date)
        return interval?.start ?? calendar.startOfDay(for: date)
    }

    // MARK: - CRUD

    func add(title: String, symbol: String, colorKey: String, targetWeekdays: Set<Int>) {
        let habit = Habit(
            title: title,
            symbol: symbol,
            colorKey: colorKey,
            targetWeekdays: targetWeekdays
        )
        habits.append(habit)
        save()
    }

    func delete(at offsets: IndexSet) {
        habits.remove(atOffsets: offsets)
        save()
    }

    func delete(_ habit: Habit) {
        habits.removeAll { $0.id == habit.id }
        save()
    }

    func move(from source: IndexSet, to destination: Int) {
        habits.move(fromOffsets: source, toOffset: destination)
        save()
    }

    /// Toggle a habit's completion for a given day.
    func toggle(_ habitID: UUID, on day: Date) {
        guard let index = habits.firstIndex(where: { $0.id == habitID }) else { return }
        let normalizedDay = calendar.startOfDay(for: day)

        if habits[index].completedDays.contains(normalizedDay) {
            habits[index].completedDays.remove(normalizedDay)
        } else {
            habits[index].completedDays.insert(normalizedDay)
        }
        save()
    }

    /// Set a habit's completion state for a given day explicitly.
    func setDone(_ done: Bool, for habitID: UUID, on day: Date) {
        guard let index = habits.firstIndex(where: { $0.id == habitID }) else { return }
        let normalizedDay = calendar.startOfDay(for: day)

        if done {
            habits[index].completedDays.insert(normalizedDay)
        } else {
            habits[index].completedDays.remove(normalizedDay)
        }
        save()
    }

    // MARK: - Lookup

    func habit(_ id: UUID) -> Habit? {
        habits.first { $0.id == id }
    }

    // MARK: - Stats

    func isDone(_ habit: Habit, on day: Date) -> Bool {
        habit.completedDays.contains(calendar.startOfDay(for: day))
    }

    /// Number of the habit's scheduled days that have been completed so far this week.
    func scheduledDaysCompletedThisWeek(for habit: Habit) -> Int {
        var day = startOfWeek(containing: Date())
        let today = calendar.startOfDay(for: Date())
        var count = 0

        while day <= today {
            let weekday = calendar.component(.weekday, from: day)
            if habit.targetWeekdays.contains(weekday),
               habit.completedDays.contains(calendar.startOfDay(for: day)) {
                count += 1
            }
            day = calendar.date(byAdding: .day, value: 1, to: day) ?? day
        }
        return count
    }

    /// Whether a given weekday is part of the habit's schedule.
    func isScheduled(_ habit: Habit, on day: Date) -> Bool {
        let weekday = calendar.component(.weekday, from: day)
        return habit.targetWeekdays.contains(weekday)
    }

    /// Consecutive-day streak ending today (or yesterday, if today is not done yet).
    func currentStreak(for habit: Habit) -> Int {
        var cursor = today

        // If today isn't done yet, start counting from yesterday so an
        // in-progress day doesn't immediately break the streak.
        if !habit.completedDays.contains(cursor) {
            cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor
        }

        var streak = 0
        while habit.completedDays.contains(cursor) {
            streak += 1
            cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor
        }
        return streak
    }

    /// The longest run of consecutive completed days in the habit's history.
    func bestStreak(for habit: Habit) -> Int {
        let days = habit.completedDays.map { calendar.startOfDay(for: $0) }.sorted()
        guard !days.isEmpty else { return 0 }

        var best = 1
        var run = 1

        for index in 1..<days.count {
            if calendar.date(byAdding: .day, value: 1, to: days[index - 1]) == days[index] {
                run += 1
                best = max(best, run)
            } else {
                run = 1
            }
        }
        return best
    }

    /// Total number of days the habit has been completed at all.
    func totalCompletedDays(for habit: Habit) -> Int {
        habit.completedDays.count
    }

    // MARK: - Persistence

    private func save() {
        guard let encoded = try? JSONEncoder().encode(habits) else { return }
        defaults.set(encoded, forKey: storageKey)
    }
}