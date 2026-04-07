import SwiftUI

private let ideasStoreKey = "Ideax.ideas.v1"

private func loadSavedIdeas() -> [IdeaRecord] {
    guard let data = UserDefaults.standard.data(forKey: ideasStoreKey) else {
        return []
    }
    return (try? JSONDecoder().decode([IdeaRecord].self, from: data)) ?? []
}

private func isoWeekBounds(for date: Date = Date()) -> (start: Date, end: Date)
{
    let cal = Calendar(identifier: .iso8601)
    let start =
        cal.date(
            from: cal.dateComponents(
                [.yearForWeekOfYear, .weekOfYear],
                from: date
            )
        ) ?? date
    let end = cal.date(byAdding: .day, value: 6, to: start) ?? date
    return (start, end)
}

private func isoWeekdayIndex(for date: Date) -> Int {

    let apple = Calendar.current.component(.weekday, from: date)
    return ((apple + 5) % 7) + 1
}

struct DayIdea: Identifiable {
    enum Kind {
        case idea(title: String, subtitle: String, isDone: Bool, recordID: UUID)
        case addable
        case empty
    }
    let id: UUID
    let index: Int
    let kind: Kind

    init(id: UUID = UUID(), index: Int, kind: Kind) {
        self.id = id
        self.index = index
        self.kind = kind
    }
}

struct MainView: View {

    var onHistory: () -> Void = {}
    var onSettings: () -> Void = {}
    var onAddIdea: () -> Void = {}
    var onIdeaDetails: (UUID) -> Void = { _ in }

    @State private var days: [DayIdea] = [
        .init(
            index: 1,
            kind: .addable
        ),
        .init(
            index: 2,
            kind: .empty
        ),
        .init(index: 3, kind: .empty),
        .init(index: 4, kind: .empty),
        .init(index: 5, kind: .empty),
        .init(index: 6, kind: .empty),
        .init(index: 7, kind: .empty),
    ]

    private var completedCount: Int {
        days.reduce(0) { acc, d in
            if case .idea = d.kind { return acc + 1 }
            return acc
        }
    }

    private var thisWeekRange: String {
        let cal = Calendar(identifier: .iso8601)
        let now = Date()

        let startOfWeek =
            cal.date(
                from: cal.dateComponents(
                    [.yearForWeekOfYear, .weekOfYear],
                    from: now
                )
            ) ?? now

        let endOfWeek =
            cal.date(byAdding: .day, value: 6, to: startOfWeek) ?? now
        let fmt = DateFormatter()
        fmt.timeZone = .current
        fmt.locale = Locale(identifier: "uk_UA")
        fmt.dateFormat = "dd.MM.yyyy"
        return
            "\(fmt.string(from: startOfWeek)) - \(fmt.string(from: endOfWeek))"
    }

    private var currentDayIndex: Int {
        let cal = Calendar(identifier: .iso8601)
        let weekday = cal.component(.weekday, from: Date())

        return ((weekday + 5) % 7) + 1
    }

    private func normalizeDaysForCurrentDay() {
        days = days.enumerated().map { (offset, d) in
            let dayIndex = offset + 1
            switch d.kind {
            case .idea:
                return d
            case .addable, .empty:
                if dayIndex == currentDayIndex {
                    return DayIdea(id: d.id, index: d.index, kind: .addable)
                } else {
                    return DayIdea(id: d.id, index: d.index, kind: .empty)
                }
            }
        }
    }

    private func applySavedIdeasForThisWeek() {
        let bounds = isoWeekBounds()
        let saved = loadSavedIdeas().filter { rec in
            (bounds.start...bounds.end).contains(rec.createdAt)
        }
        guard !saved.isEmpty else { return }

        var byWeekday: [Int: IdeaRecord] = [:]
        for r in saved {
            byWeekday[isoWeekdayIndex(for: r.createdAt)] = r
        }

        days = days.map { d in
            if let rec = byWeekday[d.index] {
                return DayIdea(
                    id: d.id,
                    index: d.index,
                    kind: .idea(
                        title: rec.title,
                        subtitle: rec.details,
                        isDone: false,
                        recordID: rec.id
                    )
                )
            } else {
                return d
            }
        }
    }

    var body: some View {
        ZStack(alignment: .top) {

            VStack(spacing: 0) {

                VStack {
                    HStack {

                        Button(action: { onHistory() }) {
                            Image("app_btn_history")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                        }

                        Spacer()

                        Button(action: { onSettings() }) {
                            Image("app_ic_settings")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                        }

                    }
                    .padding(.horizontal, 30)

                    .frame(height: 30, alignment: .bottom)

                    VStack {
                        Text("YOUR WEEK OF IDEAS –")
                            .foregroundColor(Color(hex: "1295F5"))
                            .font(.system(size: 24, weight: .black))
                            .textCase(.uppercase)
                            .italic()

                        Text("PROGRESS YOU CAN SEE")
                            .foregroundColor(.white)
                            .font(.system(size: 24, weight: .black))
                            .textCase(.uppercase)
                            .italic()

                    }
                    .padding(.bottom)

                }.background(
                    Color(hex: "003365").ignoresSafeArea()
                )

                Divider()
                    .frame(height: 1)
                    .background(Color(hex: "276AA5"))
                    .padding(.bottom, 15)

                Text(thisWeekRange)
                    .foregroundColor(.white)
                    .font(.system(size: 14, weight: .regular))
                    .padding(.bottom)

                ScrollView(.vertical, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) {

                        VStack(spacing: 0) {

                            HStack(spacing: 6) {

                                Text("\(completedCount)/\(days.count)")
                                    .foregroundColor(Color(hex: "1295F5"))
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .padding(.bottom)
                            TimelineRail(days: days)
                                .frame(width: 48)

                        }

                        VStack(spacing: 16) {
                            ForEach(days) { day in
                                DayCard(
                                    day: day,
                                    isEditable: day.index == currentDayIndex,
                                    onAdd: { index in
                                        if index == currentDayIndex {
                                            onAddIdea()
                                        }
                                    },
                                    onOpen: { _ in
                                        if case .idea(_, _, _, let rid) = day
                                            .kind
                                        {
                                            onIdeaDetails(rid)
                                        }
                                    }
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 32)
                }

                Spacer()

            }
            .onAppear {
                normalizeDaysForCurrentDay()
                applySavedIdeasForThisWeek()
            }
            .onReceive(
                NotificationCenter.default.publisher(
                    for: Notification.Name("Ideax.refreshIdeas")
                )
            ) { _ in
                normalizeDaysForCurrentDay()
                applySavedIdeasForThisWeek()
            }

        }
        .background(
            ZStack {
                Color(hex: "002F5E")
                    .ignoresSafeArea()
                LinearGradient(
                    colors: [
                        Color(hex: "002F5E"),
                        Color(hex: "0062C4"),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            }

        )

    }

}

private struct TimelineRail: View {
    let days: [DayIdea]

    var body: some View {
        GeometryReader { geo in
            let totalH = geo.size.height
            let gap: CGFloat = 80
            ZStack(alignment: .top) {

                Rectangle()
                    .fill(Color.init(hex: "003365"))
                    .frame(width: 2)
                    .cornerRadius(1.5)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 16)

                VStack(spacing: gap) {
                    ForEach(0..<days.count, id: \.self) { i in
                        marker(for: days[i])
                            .frame(width: 24, height: 24)
                    }
                }
                .padding(.top, 0)
            }
        }
    }

    @ViewBuilder
    private func marker(for day: DayIdea) -> some View {
        switch day.kind {
        case .idea:
            ZStack {
                Circle().fill(Color(hex: "1295F5"))
                Circle().stroke(Color.white, lineWidth: 2)
                Image(systemName: "checkmark")
                    .foregroundColor(.white)
                    .font(.system(size: 12, weight: .bold))
            }
        case .addable:
            ZStack {
                Circle().stroke(Color.white, lineWidth: 4)
                Circle().fill(Color.init(hex: "003365"))
            }
        case .empty:
            ZStack {
                Circle().stroke(Color.init(hex: "003365"), lineWidth: 3)
                Circle().fill(Color.init(hex: "003365"))
            }
        }
    }
}

private struct DayCard: View {
    let day: DayIdea
    let isEditable: Bool
    var onAdd: (Int) -> Void
    var onOpen: (Int) -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(0.20))

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    switch day.kind {
                    case .idea(let title, let subtitle, _, _):
                        VStack(alignment: .leading, spacing: 6) {
                            Text(title)
                                .foregroundColor(.white)
                                .font(.system(size: 16, weight: .semibold))
                                .lineLimit(1)

                            Text(subtitle)
                                .foregroundColor(.white.opacity(0.9))
                                .font(.system(size: 14, weight: .regular))
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.trailing)

                    case .addable:
                        Spacer()
                        Button(action: { onAdd(day.index) }) {
                            HStack {
                                Spacer()
                                Text("Add new idea")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "plus")
                                    .foregroundColor(.white)
                                    .padding(.trailing)
                            }
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(Color(hex: "1295F5"))
                            )
                        }
                        .disabled(!isEditable)
                        .opacity(isEditable ? 1.0 : 0.4)

                    case .empty:
                        EmptyView()
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .frame(maxWidth: .infinity, minHeight: 88, maxHeight: 88)
        .overlay(alignment: .topTrailing) {
            VStack(alignment: .trailing, spacing: 4) {
                Text("Day \(day.index)")
                    .foregroundColor(Color(hex: "003365"))
                    .font(.system(size: 14, weight: .semibold))

                Image(systemName: "chevron.right")
                    .foregroundColor(.white)
                    .font(.system(size: 16, weight: .semibold))
                    .padding(.top, 10)
                    .opacity(day.kindIsIdea ? 1 : 0)
                    .allowsHitTesting(false)
            }
            .padding(.top, 10)
            .padding(.trailing, 15)
        }
        .contentShape(Rectangle())
        .onTapGesture {

            if day.kindIsIdea {
                onOpen(day.index)
            }
        }
        .allowsHitTesting(day.kindIsIdea || isEditable)
    }
}

extension DayIdea {
    var kindIsIdea: Bool {
        if case .idea = self.kind { return true }
        return false
    }
}

#Preview {
    MainView()
}
