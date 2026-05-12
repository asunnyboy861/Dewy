import SwiftUI

struct CareHistoryCalendar: View {
    let events: [CareEvent]
    @State private var displayedMonth = Date()

    private var calendar: Calendar { Calendar.current }

    private var monthString: String {
        DateFormatters.monthYear.string(from: displayedMonth)
    }

    private var daysInMonth: [Date] {
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth) else { return [] }
        let components = calendar.dateComponents([.year, .month], from: displayedMonth)
        return range.compactMap { day -> Date? in
            var comp = components
            comp.day = day
            return calendar.date(from: comp)
        }
    }

    private var firstWeekday: Int {
        guard let firstDay = daysInMonth.first else { return 0 }
        return calendar.component(.weekday, from: firstDay) - 1
    }

    private func eventsForDay(_ date: Date) -> [CareEvent] {
        events.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Button {
                    withAnimation {
                        displayedMonth = calendar.date(byAdding: .month, value: -1, to: displayedMonth) ?? displayedMonth
                    }
                } label: {
                    Image(systemName: "chevron.left")
                }

                Spacer()

                Text(monthString)
                    .font(.headline)
                    .foregroundStyle(.textPrimary)

                Spacer()

                Button {
                    withAnimation {
                        displayedMonth = calendar.date(byAdding: .month, value: 1, to: displayedMonth) ?? displayedMonth
                    }
                } label: {
                    Image(systemName: "chevron.right")
                }
            }
            .padding(.horizontal, 4)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { day in
                    Text(day)
                        .font(.caption2)
                        .foregroundStyle(.textSecondary)
                        .frame(height: 20)
                }

                ForEach(0..<firstWeekday, id: \.self) { _ in
                    Color.clear.frame(height: 36)
                }

                ForEach(daysInMonth, id: \.self) { date in
                    let dayEvents = eventsForDay(date)
                    let isToday = calendar.isDateInToday(date)

                    VStack(spacing: 2) {
                        Text(DateFormatters.dayOnly.string(from: date))
                            .font(.caption)
                            .foregroundStyle(isToday ? .white : .textPrimary)
                            .frame(width: 24, height: 24)
                            .background(isToday ? Color.adaptiveBlue : Color.clear)
                            .clipShape(Circle())

                        HStack(spacing: 2) {
                            if dayEvents.contains(where: { $0.type == .water }) {
                                Image(systemName: "drop.fill")
                                    .font(.system(size: 6))
                                    .foregroundStyle(.adaptiveBlue)
                            }
                            if dayEvents.contains(where: { $0.type == .fertilize }) {
                                Image(systemName: "leaf.fill")
                                    .font(.system(size: 6))
                                    .foregroundStyle(.adaptiveGreen)
                            }
                        }
                        .frame(height: 8)
                    }
                    .frame(height: 36)
                }
            }
        }
        .padding()
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
