import SwiftUI

struct DateStripView: View {
    @Environment(WellnessStore.self) private var store

    private let pastDays = 30
    private let calendar = Calendar.current

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(dates, id: \.self) { date in
                        let isFuture = date > calendar.startOfDay(for: Date())
                        DateCell(
                            date: date,
                            isSelected: calendar.isDate(date, inSameDayAs: store.selectedDate),
                            isToday: calendar.isDateInToday(date),
                            hasData: store.hasEntry(for: date),
                            isFuture: isFuture
                        )
                        .id(calendar.startOfDay(for: date))
                        .onTapGesture {
                            guard !isFuture else { return }
                            withAnimation(.spring(duration: 0.25)) {
                                store.selectedDate = date
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
            .onAppear {
                proxy.scrollTo(calendar.startOfDay(for: store.selectedDate), anchor: .center)
            }
            .onChange(of: store.selectedDate) { _, newDate in
                withAnimation {
                    proxy.scrollTo(calendar.startOfDay(for: newDate), anchor: .center)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var dates: [Date] {
        let today = calendar.startOfDay(for: Date())
        return (-pastDays...0).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: today)
        }
    }
}

private struct DateCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let hasData: Bool
    let isFuture: Bool

    private let calendar = Calendar.current

    var body: some View {
        VStack(spacing: 4) {
            Text(dayOfWeek)
                .font(.system(.caption2, design: .rounded).bold())
                .foregroundStyle(textColor)

            Text(dayNumber)
                .font(.system(.callout, design: .rounded).bold())
                .foregroundStyle(isSelected ? .white : isFuture ? NibiTheme.textSecondary.opacity(0.35) : NibiTheme.textPrimary)

            Circle()
                .fill(dotColor)
                .frame(width: 5, height: 5)
                .opacity(hasData || isToday ? 1 : 0)
        }
        .frame(width: 44, height: 64)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(backgroundColor)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(isToday && !isSelected ? NibiTheme.primary.opacity(0.4) : .clear, lineWidth: 1.5)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(dayOfWeek) \(dayNumber)\(isToday ? ", today" : "")\(hasData ? ", has data" : "")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var textColor: Color {
        if isSelected { return .white }
        if isFuture { return NibiTheme.textSecondary.opacity(0.35) }
        return NibiTheme.textSecondary
    }

    private static let dayOfWeekFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f
    }()

    private var dayOfWeek: String {
        Self.dayOfWeekFormatter.string(from: date).uppercased()
    }

    private var dayNumber: String {
        "\(calendar.component(.day, from: date))"
    }

    private var backgroundColor: Color {
        if isSelected {
            return NibiTheme.primary
        }
        return .clear
    }

    private var dotColor: Color {
        if isSelected {
            return .white.opacity(0.7)
        }
        if isToday {
            return NibiTheme.primary
        }
        return NibiTheme.accent.opacity(0.5)
    }
}
