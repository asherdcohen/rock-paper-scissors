import SwiftUI

struct JournalEntryDetailView: View {
    let entry: JournalEntry

    @State private var showingRawTranscription = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Date and time
                VStack(alignment: .leading, spacing: 5) {
                    Text(entry.timestamp, style: .date)
                        .font(.title2)
                        .fontWeight(.bold)

                    Text(entry.timestamp, style: .time)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Divider()

                // Mood section
                VStack(alignment: .leading, spacing: 10) {
                    Text("Mood")
                        .font(.headline)

                    HStack {
                        Text(entry.mood.emoji)
                            .font(.system(size: 40))

                        VStack(alignment: .leading) {
                            Text(entry.mood.rawValue)
                                .font(.title3)
                                .fontWeight(.medium)

                            // Mood score bar
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(height: 8)
                                        .cornerRadius(4)

                                    Rectangle()
                                        .fill(moodColor)
                                        .frame(width: geometry.size.width * CGFloat((entry.moodScore + 1) / 2), height: 8)
                                        .cornerRadius(4)
                                }
                            }
                            .frame(height: 8)
                        }
                    }
                }

                Divider()

                // Tags
                if !entry.tags.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Tags")
                            .font(.headline)

                        FlowLayout(spacing: 8) {
                            ForEach(entry.tags, id: \.self) { tag in
                                Text(tag)
                                    .font(.subheadline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.blue.opacity(0.1))
                                    .foregroundColor(.blue)
                                    .cornerRadius(12)
                            }
                        }
                    }

                    Divider()
                }

                // Processed notes
                VStack(alignment: .leading, spacing: 10) {
                    Text("Notes")
                        .font(.headline)

                    Text(entry.processedNotes)
                        .font(.body)
                        .lineSpacing(6)
                }

                // Raw transcription toggle
                VStack(alignment: .leading, spacing: 10) {
                    Button(action: {
                        withAnimation {
                            showingRawTranscription.toggle()
                        }
                    }) {
                        HStack {
                            Text("View Raw Transcription")
                                .font(.subheadline)
                                .foregroundColor(.blue)

                            Image(systemName: showingRawTranscription ? "chevron.up" : "chevron.down")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                    }

                    if showingRawTranscription {
                        Text(entry.rawTranscription)
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var moodColor: Color {
        switch entry.mood {
        case .veryPositive: return .green
        case .positive: return .mint
        case .neutral: return .gray
        case .negative: return .orange
        case .veryNegative: return .red
        }
    }
}

// Simple flow layout for tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.replacingUnspecifiedDimensions().width, subviews: subviews, spacing: spacing)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }

    struct FlowResult {
        var size: CGSize
        var positions: [CGPoint]

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var positions: [CGPoint] = []
            var size: CGSize = .zero
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0

            for subview in subviews {
                let subviewSize = subview.sizeThatFits(.unspecified)

                if currentX + subviewSize.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }

                positions.append(CGPoint(x: currentX, y: currentY))
                lineHeight = max(lineHeight, subviewSize.height)
                currentX += subviewSize.width + spacing
                size.width = max(size.width, currentX - spacing)
            }

            size.height = currentY + lineHeight
            self.size = size
            self.positions = positions
        }
    }
}

#Preview {
    let entry = JournalEntry(
        rawTranscription: "Today was a great day. I finished my project and felt really accomplished.",
        processedNotes: "Had a productive day completing a project, feeling accomplished and satisfied with the work done. The sense of achievement was overwhelming and motivating.",
        mood: .positive,
        moodScore: 0.7,
        tags: ["productivity", "accomplishment", "work"]
    )

    return NavigationStack {
        JournalEntryDetailView(entry: entry)
    }
}
