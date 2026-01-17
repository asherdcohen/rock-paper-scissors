import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \JournalEntry.timestamp, order: .reverse) private var entries: [JournalEntry]

    @State private var showingRecordingView = false
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            // Journal Entries Tab
            NavigationStack {
                JournalEntriesListView(entries: entries)
                    .navigationTitle("Journal")
                    .toolbar {
                        ToolbarItem(placement: .primaryAction) {
                            Button(action: {
                                showingRecordingView = true
                            }) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                            }
                        }
                    }
            }
            .tabItem {
                Label("Entries", systemImage: "book.fill")
            }
            .tag(0)

            // Mood Tracking Tab
            NavigationStack {
                MoodChartView(entries: entries)
                    .navigationTitle("Mood Tracker")
            }
            .tabItem {
                Label("Mood", systemImage: "chart.line.uptrend.xyaxis")
            }
            .tag(1)
        }
        .sheet(isPresented: $showingRecordingView) {
            RecordingView(modelContext: modelContext)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: JournalEntry.self, inMemory: true)
}
