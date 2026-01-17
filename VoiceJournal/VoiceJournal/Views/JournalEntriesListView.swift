import SwiftUI
import SwiftData

struct JournalEntriesListView: View {
    let entries: [JournalEntry]

    var body: some View {
        Group {
            if entries.isEmpty {
                emptyState
            } else {
                List {
                    ForEach(entries) { entry in
                        NavigationLink(destination: JournalEntryDetailView(entry: entry)) {
                            JournalEntryRow(entry: entry)
                        }
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "book.closed")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            Text("No journal entries yet")
                .font(.title2)
                .foregroundColor(.secondary)

            Text("Tap the + button to record your first entry")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

struct JournalEntryRow: View {
    let entry: JournalEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(entry.mood.emoji)
                    .font(.title2)

                Text(entry.timestamp, style: .date)
                    .font(.headline)

                Spacer()

                Text(entry.timestamp, style: .time)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text(entry.processedNotes)
                .font(.body)
                .lineLimit(2)
                .foregroundColor(.secondary)

            if !entry.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(entry.tags, id: \.self) { tag in
                            Text(tag)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(8)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: JournalEntry.self, configurations: config)

    let sampleEntry = JournalEntry(
        rawTranscription: "Today was a great day. I finished my project and felt really accomplished.",
        processedNotes: "Had a productive day completing a project, feeling accomplished and satisfied with the work done.",
        mood: .positive,
        moodScore: 0.7,
        tags: ["productivity", "accomplishment", "work"]
    )

    container.mainContext.insert(sampleEntry)

    return NavigationStack {
        JournalEntriesListView(entries: [sampleEntry])
            .modelContainer(container)
    }
}
