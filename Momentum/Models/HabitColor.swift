import SwiftUI

/// A named accent color the user can assign to a habit.
struct HabitColor: Identifiable, Hashable {
    let id: String      // stable key, stored on the habit
    let name: String
    let hex: String

    var color: Color {
        Color(hex: hex)
    }

    static let all: [HabitColor] = [
        HabitColor(id: "indigo", name: "Indigo", hex: "5E5CE6"),
        HabitColor(id: "blue", name: "Blue", hex: "0A84FF"),
        HabitColor(id: "teal", name: "Teal", hex: "32ADE6"),
        HabitColor(id: "green", name: "Green", hex: "30D158"),
        HabitColor(id: "orange", name: "Orange", hex: "FF9F0A"),
        HabitColor(id: "red", name: "Red", hex: "FF453A"),
        HabitColor(id: "pink", name: "Pink", hex: "FF375F"),
        HabitColor(id: "purple", name: "Purple", hex: "BF5AF2"),
    ]

    static func named(_ key: String) -> HabitColor {
        all.first { $0.id == key } ?? all[0]
    }
}

extension Color {
    /// Create a Color from a hex string like "30D158" (with or without a leading #).
    init(hex: String) {
        var text = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("#") { text.removeFirst() }

        var value: UInt64 = 0
        Scanner(string: text).scanHexInt64(&value)

        let red = Double((value >> 16) & 0xFF) / 255.0
        let green = Double((value >> 8) & 0xFF) / 255.0
        let blue = Double(value & 0xFF) / 255.0

        self.init(.sRGB, red: red, green: green, blue: blue, opacity: 1)
    }
}