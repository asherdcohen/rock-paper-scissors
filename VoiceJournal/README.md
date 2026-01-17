# Voice Journal - iOS App

A native iOS voice journaling app that uses AI to transform your audio recordings into organized, digestible notes with automatic mood tracking.

## Features

- **Voice Recording**: Tap to record journal entries with a simple, intuitive interface
- **Automatic Transcription**: Uses iOS Speech Recognition to convert your voice to text
- **AI-Powered Note Processing**: Leverages Claude AI to:
  - Clean up and organize your raw transcriptions
  - Detect and analyze your emotional mood
  - Extract relevant tags and themes
- **Mood Tracking**: Track your emotional state over time with:
  - Mood score (-1.0 to 1.0)
  - Visual mood indicators (emojis and colors)
  - Mood charts and trends
  - Mood distribution analytics
- **Persistent Storage**: All entries saved locally using SwiftData
- **Beautiful UI**: Modern SwiftUI interface with:
  - Tab-based navigation
  - Detailed entry views
  - Interactive mood charts
  - Streak tracking

## Project Structure

```
VoiceJournal/
├── VoiceJournal/
│   ├── VoiceJournalApp.swift          # App entry point
│   ├── Models/
│   │   └── JournalEntry.swift         # Data model with mood tracking
│   ├── Services/
│   │   ├── AudioRecorderService.swift # Audio recording with AVFoundation
│   │   ├── SpeechRecognitionService.swift # Speech-to-text transcription
│   │   └── LLMService.swift          # AI processing with Claude API
│   ├── Views/
│   │   ├── ContentView.swift         # Main tab view
│   │   ├── RecordingView.swift       # Recording interface
│   │   ├── JournalEntriesListView.swift # List of all entries
│   │   ├── JournalEntryDetailView.swift # Detailed entry view
│   │   └── MoodChartView.swift       # Mood tracking visualizations
│   └── Info.plist                    # Required permissions
└── README.md
```

## Setup Instructions

### 1. Create Xcode Project

1. Open Xcode
2. Create a new project: **File > New > Project**
3. Select **iOS > App**
4. Configure your project:
   - Product Name: `VoiceJournal`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **SwiftData**
   - Minimum iOS Version: **iOS 17.0+**

### 2. Add Source Files

1. Delete the default `ContentView.swift` and `VoiceJournalApp.swift` files Xcode created
2. Drag all the Swift files from this repository into your Xcode project
3. Make sure to check "Copy items if needed"
4. Replace the default `Info.plist` with the one provided

### 3. Configure API Key

The app uses the Anthropic Claude API for AI processing. You need to configure your API key:

**Option 1: Environment Variable (Recommended for Development)**
1. Edit your Xcode scheme: **Product > Scheme > Edit Scheme**
2. Select **Run** in the left sidebar
3. Go to **Arguments** tab
4. Add an Environment Variable:
   - Name: `ANTHROPIC_API_KEY`
   - Value: `your-api-key-here`

**Option 2: Hardcode (Not recommended for production)**
1. Open `Services/LLMService.swift`
2. Modify the `init` method:
```swift
init(apiKey: String = "your-api-key-here") {
    self.apiKey = apiKey
}
```

### 4. Configure Permissions

The `Info.plist` file already includes the required privacy descriptions:
- `NSMicrophoneUsageDescription`: For recording audio
- `NSSpeechRecognitionUsageDescription`: For transcribing speech

Make sure these are present in your project's Info.plist.

### 5. Build and Run

1. Select a target device or simulator (iPhone with iOS 17.0+)
2. Press **Cmd + R** to build and run
3. Grant microphone and speech recognition permissions when prompted

## Usage

### Recording a Journal Entry

1. Tap the **+** button in the top right of the Entries tab
2. Tap the microphone button to start recording
3. Speak your journal entry naturally
4. Tap the stop button when finished
5. Wait while the app:
   - Transcribes your audio
   - Processes it with AI
   - Analyzes your mood
   - Saves the entry

### Viewing Entries

1. Browse all entries in the **Entries** tab
2. Tap any entry to see:
   - Full processed notes
   - Mood indicator and score
   - Tags extracted from your entry
   - Raw transcription (expandable)
   - Date and time

### Tracking Mood

1. Go to the **Mood** tab to see:
   - Average mood over selected time period
   - Mood trends over time (line chart)
   - Mood distribution (bar chart)
   - Statistics: total entries, best day, consecutive days streak

2. Adjust the time range: Week, Month, 3 Months, or Year

## Technical Details

### Data Model

Each `JournalEntry` contains:
- `id`: Unique identifier
- `timestamp`: When the entry was recorded
- `rawTranscription`: Original speech-to-text output
- `processedNotes`: AI-cleaned and organized notes
- `mood`: Enum (Very Positive, Positive, Neutral, Negative, Very Negative)
- `moodScore`: Double from -1.0 to 1.0
- `tags`: Array of extracted themes/topics
- `audioFileName`: Reference to saved audio file

### Technologies Used

- **SwiftUI**: Modern declarative UI framework
- **SwiftData**: Apple's new persistence framework
- **AVFoundation**: Audio recording and playback
- **Speech Framework**: On-device speech recognition
- **Swift Charts**: Native charting framework
- **Anthropic Claude API**: AI-powered note processing and mood analysis

### Mood Detection

The app uses Claude AI to analyze the emotional content of your journal entries and assigns:
1. A numerical score from -1.0 (very negative) to 1.0 (very positive)
2. A categorical mood (Very Positive, Positive, Neutral, Negative, Very Negative)
3. Visual indicators (emojis and colors) for quick reference

## Customization

### Change AI Model

Edit `Services/LLMService.swift` and modify the `model` parameter:
```swift
"model": "claude-3-5-sonnet-20241022", // or another Claude model
```

### Adjust Mood Thresholds

Edit `Models/JournalEntry.swift` in the `Mood.from(score:)` method to customize mood ranges.

### Modify UI Colors

Update the color schemes in the views to match your preferred aesthetic.

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+
- Active internet connection (for AI processing)
- Anthropic API key

## Privacy & Security

- All audio recordings and journal entries are stored **locally** on your device
- Transcriptions are processed using on-device speech recognition
- Only the text transcription is sent to the Claude API for processing
- No data is stored on external servers (except the API processing)
- Consider the privacy implications of using a cloud AI service for personal journal entries

## Future Enhancements

Potential features to add:
- Export entries (PDF, text, CSV)
- Search and filter capabilities
- Custom tags and categories
- Reminders and notifications
- iCloud sync across devices
- Audio playback of original recordings
- Dark mode customization
- Widget for quick recording
- Share entries securely

## Troubleshooting

### "Microphone permission denied"
- Go to Settings > Privacy & Security > Microphone
- Enable permission for Voice Journal

### "Speech recognition not available"
- Ensure you have an internet connection
- Check Settings > Privacy & Security > Speech Recognition
- Verify language is set to English

### "API request failed"
- Verify your Anthropic API key is correct
- Check your internet connection
- Ensure you have API credits available

### "No speech detected"
- Speak clearly and at a normal volume
- Ensure microphone is not blocked
- Try recording in a quieter environment

## License

This project is provided as-is for personal use.

## Acknowledgments

- Built with Apple's native frameworks
- AI processing powered by Anthropic's Claude
- Inspired by the journaling and mental wellness community
