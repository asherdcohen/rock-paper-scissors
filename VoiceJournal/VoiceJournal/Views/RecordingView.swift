import SwiftUI
import SwiftData

struct RecordingView: View {
    @Environment(\.dismiss) private var dismiss
    let modelContext: ModelContext

    @StateObject private var audioRecorder = AudioRecorderService()
    @StateObject private var speechRecognizer = SpeechRecognitionService()
    @StateObject private var llmService = LLMService()

    @State private var recordingURL: URL?
    @State private var isProcessing = false
    @State private var processingStep = ""
    @State private var errorMessage: String?
    @State private var hasRequestedPermissions = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Spacer()

                // Status indicator
                if isProcessing {
                    VStack(spacing: 15) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text(processingStep)
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                } else if audioRecorder.isRecording {
                    VStack(spacing: 15) {
                        // Recording animation
                        Circle()
                            .fill(Color.red)
                            .frame(width: 20, height: 20)
                            .overlay(
                                Circle()
                                    .stroke(Color.red.opacity(0.3), lineWidth: 4)
                                    .scaleEffect(1.5)
                            )

                        Text("Recording...")
                            .font(.headline)

                        Text(timeString(from: audioRecorder.recordingTime))
                            .font(.system(.title, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                } else {
                    VStack(spacing: 15) {
                        Image(systemName: "mic.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)

                        Text("Tap to record your journal entry")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                // Record button
                Button(action: toggleRecording) {
                    Circle()
                        .fill(audioRecorder.isRecording ? Color.red : Color.blue)
                        .frame(width: 80, height: 80)
                        .overlay(
                            Image(systemName: audioRecorder.isRecording ? "stop.fill" : "mic.fill")
                                .font(.system(size: 35))
                                .foregroundColor(.white)
                        )
                        .shadow(radius: 10)
                }
                .disabled(isProcessing)
                .padding(.bottom, 50)

                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            }
            .padding()
            .navigationTitle("New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if let url = recordingURL {
                            audioRecorder.deleteRecording(at: url)
                        }
                        dismiss()
                    }
                    .disabled(isProcessing)
                }
            }
            .task {
                if !hasRequestedPermissions {
                    await requestPermissions()
                    hasRequestedPermissions = true
                }
            }
        }
    }

    private func requestPermissions() async {
        let audioGranted = await audioRecorder.requestPermission()
        let speechGranted = await speechRecognizer.requestAuthorization()

        if !audioGranted || !speechGranted {
            errorMessage = "Microphone and Speech Recognition permissions are required"
        }
    }

    private func toggleRecording() {
        if audioRecorder.isRecording {
            stopAndProcessRecording()
        } else {
            startRecording()
        }
    }

    private func startRecording() {
        do {
            recordingURL = try audioRecorder.startRecording()
            errorMessage = nil
        } catch {
            errorMessage = "Failed to start recording: \(error.localizedDescription)"
        }
    }

    private func stopAndProcessRecording() {
        guard let url = audioRecorder.stopRecording() else {
            errorMessage = "No recording found"
            return
        }

        recordingURL = url
        Task {
            await processRecording(url: url)
        }
    }

    private func processRecording(url: URL) async {
        isProcessing = true
        errorMessage = nil

        do {
            // Step 1: Transcribe
            processingStep = "Transcribing audio..."
            let transcription = try await speechRecognizer.transcribe(audioURL: url)

            guard !transcription.isEmpty else {
                errorMessage = "No speech detected in recording"
                isProcessing = false
                return
            }

            // Step 2: Process with LLM
            processingStep = "Processing with AI..."
            let processed = try await llmService.processJournalEntry(transcription: transcription)

            // Step 3: Save to database
            processingStep = "Saving entry..."
            let entry = JournalEntry(
                rawTranscription: transcription,
                processedNotes: processed.processedNotes,
                mood: processed.mood,
                moodScore: processed.moodScore,
                tags: processed.tags,
                audioFileName: url.lastPathComponent
            )

            modelContext.insert(entry)
            try modelContext.save()

            // Success - dismiss the view
            dismiss()
        } catch {
            errorMessage = "Error: \(error.localizedDescription)"
            isProcessing = false
        }
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    RecordingView(modelContext: ModelContext(try! ModelContainer(for: JournalEntry.self)))
}
