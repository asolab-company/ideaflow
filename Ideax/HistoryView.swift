import SwiftUI

private let ideasStoreKey = "Ideax.ideas.v1"

private func loadSavedIdeas() -> [IdeaRecord] {
    guard let data = UserDefaults.standard.data(forKey: ideasStoreKey) else {
        return []
    }
    return (try? JSONDecoder().decode([IdeaRecord].self, from: data)) ?? []
}

private func isoWeekBounds(for date: Date) -> (start: Date, end: Date) {
    let cal = Calendar(identifier: .iso8601)
    let start =
        cal.date(
            from: cal.dateComponents(
                [.yearForWeekOfYear, .weekOfYear],
                from: date
            )
        ) ?? date
    let end = cal.date(byAdding: .day, value: 6, to: start) ?? start
    return (start, end)
}

private func weekTitle(_ start: Date, _ end: Date) -> String {
    let fmt = DateFormatter()
    fmt.locale = .current
    fmt.timeZone = .current
    fmt.dateFormat = "dd.MM.yyyy"
    return "\(fmt.string(from: start)) - \(fmt.string(from: end))"
}

private func isCurrentWeek(_ start: Date) -> Bool {
    isoWeekBounds(for: Date()).start == start
}

struct WeekSummary: Identifiable {
    let id = UUID()
    let start: Date
    let end: Date
    let ideasCount: Int

    var statusText: String {
        if isCurrentWeek(start) {
            return "\(ideasCount)/7 - current week"
        }
        if ideasCount >= 7 {
            return "7/7 - Success!"
        }
        return "\(ideasCount)/7 - closed week"
    }
    var statusColor: Color {
        if isCurrentWeek(start) { return Color.white.opacity(0.9) }
        if ideasCount >= 7 { return Color.green }
        return Color.white.opacity(0.9)
    }
}

private func buildHistorySummaries() -> [WeekSummary] {
    let all = loadSavedIdeas()

    let grouped = Dictionary(grouping: all) { rec in
        isoWeekBounds(for: rec.createdAt).start
    }

    var summaries: [WeekSummary] = grouped.map { (weekStart, items) in
        let end = isoWeekBounds(for: weekStart).end
        return WeekSummary(
            start: weekStart,
            end: end,
            ideasCount: min(items.count, 7)
        )
    }

    summaries = summaries.filter { !isCurrentWeek($0.start) }
    summaries.sort { $0.start > $1.start }
    return summaries
}

struct HistoryView: View {
    var onBack: () -> Void

    @State private var weeks: [WeekSummary] = []

    init(onBack: @escaping () -> Void, initialWeeks: [WeekSummary]? = nil) {
        self.onBack = onBack
        _weeks = State(initialValue: initialWeeks ?? [])
    }

    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {

                HStack {
                    Button(action: { onBack() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    Spacer()
                }
                .padding(.horizontal, 30)
                .padding(.bottom)
                .frame(height: 50, alignment: .bottom)
                .background(Color(hex: "003365").ignoresSafeArea())
                .overlay(alignment: .center) {
                    Text("History")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .allowsHitTesting(false)
                }

                Divider()
                    .frame(height: 1)
                    .background(Color(hex: "276AA5"))
                    .padding(.bottom, 16)

                ScrollView {
                    if weeks.isEmpty {
                        VStack(spacing: 20) {
                            Image("app_bg_empty")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 220)

                            Text("Your list is empty")
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: UIScreen.main.bounds.height * 0.7)
                    } else {
                        VStack(spacing: 7) {
                            ForEach(weeks) { w in
                                HistoryRow(summary: w)
                                    .padding(.horizontal, 16)
                            }
                        }
                    }
                }

                Spacer()
            }
        }
        .background(
            ZStack {
                Color(hex: "002F5E").ignoresSafeArea()
                LinearGradient(
                    colors: [Color(hex: "002F5E"), Color(hex: "0062C4")],
                    startPoint: .top,
                    endPoint: .bottom
                ).ignoresSafeArea()
            }
        )
        .onAppear {
            if weeks.isEmpty { weeks = buildHistorySummaries() }
        }

        .onReceive(
            NotificationCenter.default.publisher(
                for: Notification.Name("Ideax.refreshIdeas")
            )
        ) { _ in
            weeks = buildHistorySummaries()
        }
    }
}

private struct HistoryRow: View {
    let summary: WeekSummary

    var body: some View {
        ZStack {

            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.18))

            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(weekTitle(summary.start, summary.end))
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .semibold))
                        .lineLimit(1)

                    Text(summary.statusText)
                        .foregroundColor(summary.statusColor)
                        .font(.system(size: 14, weight: .regular))
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.white)
                    .font(.system(size: 18, weight: .semibold))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .frame(maxWidth: .infinity, minHeight: 66)
    }
}

#Preview {
    let now = Date()
    let cal = Calendar(identifier: .iso8601)
    let w1Start = isoWeekBounds(
        for: cal.date(byAdding: .day, value: -7, to: now)!
    ).start
    let w1End = isoWeekBounds(for: w1Start).end
    let w2Start = isoWeekBounds(
        for: cal.date(byAdding: .day, value: -14, to: now)!
    ).start
    let w2End = isoWeekBounds(for: w2Start).end
    let w3Start = isoWeekBounds(
        for: cal.date(byAdding: .day, value: -21, to: now)!
    ).start
    let w3End = isoWeekBounds(for: w3Start).end

    return HistoryView(onBack: {}, initialWeeks: [])
}
