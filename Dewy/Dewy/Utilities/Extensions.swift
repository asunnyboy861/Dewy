import SwiftUI

extension Color {
    static let dewyBlue = Color(red: 0.176, green: 0.612, blue: 0.859)
    static let dewyBlueDark = Color(red: 0.310, green: 0.706, blue: 0.969)
    static let dewyGreen = Color(red: 0.153, green: 0.663, blue: 0.376)
    static let dewyGreenDark = Color(red: 0.298, green: 0.851, blue: 0.392)
    static let warmYellow = Color(red: 0.949, green: 0.788, blue: 0.298)
    static let alertRed = Color(red: 0.922, green: 0.341, blue: 0.341)
    static let cardBackground = Color(.systemBackground)
    static let textPrimary = Color(.label)
    static let textSecondary = Color(.secondaryLabel)

    static var adaptiveBlue: Color {
        Color(light: .dewyBlue, dark: .dewyBlueDark)
    }

    static var adaptiveGreen: Color {
        Color(light: .dewyGreen, dark: .dewyGreenDark)
    }

    init(light: Color, dark: Color) {
        self.init(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}

extension ShapeStyle where Self == Color {
    static var adaptiveBlue: Color { Color.adaptiveBlue }
    static var adaptiveGreen: Color { Color.adaptiveGreen }
    static var textPrimary: Color { Color.textPrimary }
    static var textSecondary: Color { Color.textSecondary }
    static var alertRed: Color { Color.alertRed }
    static var warmYellow: Color { Color.warmYellow }
}

extension View {
    func cardStyle() -> some View {
        self
            .background(Color.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }

    func frameMaxWidth720() -> some View {
        self.frame(maxWidth: 720).frame(maxWidth: .infinity)
    }
}

extension Date {
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    func adding(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }

    func adding(hours: Int) -> Date {
        Calendar.current.date(byAdding: .hour, value: hours, to: self) ?? self
    }

    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    var daysFromNow: Int {
        let calendar = Calendar.current
        let now = calendar.startOfDay(for: Date())
        let target = calendar.startOfDay(for: self)
        return calendar.dateComponents([.day], from: now, to: target).day ?? 0
    }
}

extension Int {
    var daysText: String {
        switch self {
        case ..<0: "Overdue"
        case 0: "Today"
        case 1: "Tomorrow"
        default: "\(self) days"
        }
    }
}
