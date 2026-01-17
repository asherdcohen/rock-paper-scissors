import SwiftUI
import Charts

struct MoodChartView: View {
    let entries: [JournalEntry]

    @State private var selectedTimeRange: TimeRange = .week

    enum TimeRange: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case threeMonths = "3 Months"
        case year = "Year"

        var days: Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .threeMonths: return 90
            case .year: return 365
            }
        }
    }

    var filteredEntries: [JournalEntry] {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -selectedTimeRange.days, to: Date()) ?? Date()
        return entries.filter { $0.timestamp >= cutoffDate }
    }

    var moodDistribution: [(Mood, Int)] {
        let distribution = Dictionary(grouping: filteredEntries, by: { $0.mood })
        return Mood.allCases.map { mood in
            (mood, distribution[mood]?.count ?? 0)
        }
    }

    var averageMood: Double {
        guard !filteredEntries.isEmpty else { return 0 }
        let sum = filteredEntries.reduce(0.0) { $0 + $1.moodScore }
        return sum / Double(filteredEntries.count)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                // Time range picker
                Picker("Time Range", selection: $selectedTimeRange) {
                    ForEach(TimeRange.allCases, id: \.self) { range in
                        Text(range.rawValue).tag(range)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                if filteredEntries.isEmpty {
                    emptyState
                } else {
                    // Average mood card
                    VStack(spacing: 10) {
                        Text("Average Mood")
                            .font(.headline)

                        HStack {
                            Text(Mood.from(score: averageMood).emoji)
                                .font(.system(size: 50))

                            VStack(alignment: .leading) {
                                Text(Mood.from(score: averageMood).rawValue)
                                    .font(.title3)
                                    .fontWeight(.medium)

                                Text(String(format: "Score: %.2f", averageMood))
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal)

                    // Mood over time chart
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Mood Over Time")
                            .font(.headline)
                            .padding(.horizontal)

                        Chart(filteredEntries) { entry in
                            LineMark(
                                x: .value("Date", entry.timestamp),
                                y: .value("Mood", entry.moodScore)
                            )
                            .foregroundStyle(Color.blue)

                            PointMark(
                                x: .value("Date", entry.timestamp),
                                y: .value("Mood", entry.moodScore)
                            )
                            .foregroundStyle(moodColor(for: entry.mood))
                        }
                        .chartYScale(domain: -1...1)
                        .chartYAxis {
                            AxisMarks(position: .leading, values: [-1, -0.5, 0, 0.5, 1]) { value in
                                AxisGridLine()
                                AxisValueLabel {
                                    if let doubleValue = value.as(Double.self) {
                                        Text(moodLabel(for: doubleValue))
                                            .font(.caption)
                                    }
                                }
                            }
                        }
                        .frame(height: 250)
                        .padding()
                    }

                    // Mood distribution chart
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Mood Distribution")
                            .font(.headline)
                            .padding(.horizontal)

                        Chart(moodDistribution, id: \.0) { mood, count in
                            BarMark(
                                x: .value("Count", count),
                                y: .value("Mood", mood.rawValue)
                            )
                            .foregroundStyle(moodColor(for: mood))
                        }
                        .frame(height: 200)
                        .padding()
                    }

                    // Stats summary
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Summary")
                            .font(.headline)

                        HStack {
                            StatCard(
                                title: "Total Entries",
                                value: "\(filteredEntries.count)",
                                icon: "book.fill",
                                color: .blue
                            )

                            StatCard(
                                title: "Best Day",
                                value: bestMoodEntry?.mood.emoji ?? "-",
                                icon: "hand.thumbsup.fill",
                                color: .green
                            )

                            StatCard(
                                title: "Consistency",
                                value: "\(consecutiveDays)",
                                icon: "flame.fill",
                                color: .orange
                            )
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            Text("No mood data yet")
                .font(.title2)
                .foregroundColor(.secondary)

            Text("Start journaling to track your mood over time")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var bestMoodEntry: JournalEntry? {
        filteredEntries.max(by: { $0.moodScore < $1.moodScore })
    }

    private var consecutiveDays: Int {
        guard !entries.isEmpty else { return 0 }

        let sortedEntries = entries.sorted(by: { $0.timestamp > $1.timestamp })
        let calendar = Calendar.current
        var consecutive = 0
        var currentDate = calendar.startOfDay(for: Date())

        for entry in sortedEntries {
            let entryDate = calendar.startOfDay(for: entry.timestamp)
            if entryDate == currentDate {
                consecutive += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            } else if entryDate < currentDate {
                break
            }
        }

        return consecutive
    }

    private func moodColor(for mood: Mood) -> Color {
        switch mood {
        case .veryPositive: return .green
        case .positive: return .mint
        case .neutral: return .gray
        case .negative: return .orange
        case .veryNegative: return .red
        }
    }

    private func moodLabel(for score: Double) -> String {
        Mood.from(score: score).rawValue
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            Text(value)
                .font(.title3)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: JournalEntry.self, configurations: config)

    // Create sample entries
    let entries = [
        JournalEntry(timestamp: Date().addingTimeInterval(-86400 * 0), processedNotes: "Great day", mood: .veryPositive, moodScore: 0.9, tags: ["happy"]),
        JournalEntry(timestamp: Date().addingTimeInterval(-86400 * 1), processedNotes: "Good day", mood: .positive, moodScore: 0.5, tags: ["work"]),
        JournalEntry(timestamp: Date().addingTimeInterval(-86400 * 2), processedNotes: "Okay day", mood: .neutral, moodScore: 0.0, tags: ["normal"]),
        JournalEntry(timestamp: Date().addingTimeInterval(-86400 * 3), processedNotes: "Rough day", mood: .negative, moodScore: -0.4, tags: ["stress"]),
        JournalEntry(timestamp: Date().addingTimeInterval(-86400 * 4), processedNotes: "Better day", mood: .positive, moodScore: 0.6, tags: ["progress"])
    ]

    entries.forEach { container.mainContext.insert($0) }

    return NavigationStack {
        MoodChartView(entries: entries)
            .modelContainer(container)
    }
}
