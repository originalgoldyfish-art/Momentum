import Foundation

/// A single habit the user is trying to build, plus its completion history.
struct Habit: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    /// SF Symbol used as the habit's icon.
    var symbol: String
    /// Key into `HabitColor` used for the habit's accent color.
    var colorKey: String
    /// Weekdays (1 = Sunday ... 7 = Saturday) the habit is scheduled for.
    var targetWeekdays: Set<Int>
    var createdAt: Date
    /// Days on which the habit was marked complete, normalized to start of day.
    var completedDays: Set<Date>

    init(
        id: UUID = UUID(),
        title: String,
        symbol: String,
        colorKey: String,
        targetWeekdays: Set<Int>,
        createdAt: Date = Date(),
        completedDays: Set<Date> = []
    ) {
        self.id = id
        self.title = title
        self.symbol = symbol
        self.colorKey = colorKey
        self.targetWeekdays = targetWeekdays
        self.createdAt = createdAt
        self.completedDays = completedDays
    }
}

extension Habit {
    /// The habit's accent color, resolved from its stored key.
    var color: HabitColor { HabitColor.named(colorKey) }

    /// Number of weekdays the habit is scheduled for each week.
    var daysPerWeek: Int { targetWeekdays.count }

    /// Whether the habit is marked done on a given day (normalized to start of day).
    func isDone(on day: Date, calendar: Calendar) -> Bool {
        completedDays.contains(calendar.startOfDay(for: day))
    }
}