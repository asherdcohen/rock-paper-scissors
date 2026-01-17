# Quick Start Guide

Get your Voice Journal app running in 5 minutes!

## Prerequisites

- Mac with Xcode 15.0+ installed
- iPhone or iPad with iOS 17.0+ (or simulator)
- Anthropic API key ([Get one here](https://console.anthropic.com/))

## Setup Steps

### 1. Create Xcode Project (2 minutes)

```bash
# Open Xcode and create a new iOS App project
# OR use command line:
```

1. Open Xcode
2. **File > New > Project**
3. Choose **iOS > App**
4. Settings:
   - Product Name: `VoiceJournal`
   - Team: Select your team
   - Organization Identifier: `com.yourname`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **SwiftData**
5. Click **Next** and choose a location

### 2. Import Source Files (1 minute)

1. In Xcode, delete the default `ContentView.swift` and `VoiceJournalApp.swift`
2. Open Finder and navigate to this `VoiceJournal/VoiceJournal` folder
3. Select all `.swift` files and drag them into your Xcode project
4. Check **"Copy items if needed"**
5. Replace the `Info.plist` with the one from this repo

### 3. Add Your API Key (1 minute)

**Easy Method:**
1. In Xcode: **Product > Scheme > Edit Scheme...**
2. Select **Run** > **Arguments** tab
3. Under "Environment Variables", click **+**
4. Add:
   - Name: `ANTHROPIC_API_KEY`
   - Value: `sk-ant-your-key-here`

**Alternative:** Edit `Services/LLMService.swift` line 11 to hardcode your key (not recommended for production)

### 4. Build & Run (1 minute)

1. Select your target device (iPhone 15 or later, or simulator)
2. Press **⌘ + R** (or click the Play button)
3. Allow microphone and speech recognition permissions when prompted

## First Recording

1. Tap the **+** button
2. Tap the blue microphone button
3. Say: "Today was a great day. I'm feeling happy and accomplished!"
4. Tap the red stop button
5. Wait a few seconds for processing
6. View your entry with mood analysis!

## Troubleshooting

**Build errors?**
- Make sure minimum deployment target is iOS 17.0
- Check that all files are added to your target

**Permission errors?**
- Grant microphone access in iOS Settings
- Grant speech recognition access

**API errors?**
- Verify your API key is correct
- Check internet connection
- Ensure you have Anthropic API credits

## File Organization in Xcode

After importing, your project should look like:

```
VoiceJournal/
├── VoiceJournalApp.swift
├── Models/
│   └── JournalEntry.swift
├── Services/
│   ├── AudioRecorderService.swift
│   ├── SpeechRecognitionService.swift
│   └── LLMService.swift
└── Views/
    ├── ContentView.swift
    ├── RecordingView.swift
    ├── JournalEntriesListView.swift
    ├── JournalEntryDetailView.swift
    └── MoodChartView.swift
```

## Next Steps

- Explore the **Mood** tab to see your emotional trends
- Record multiple entries to see charts populate
- Customize colors and UI in the view files
- Add your own features!

## Need Help?

See the full [README.md](README.md) for detailed documentation and customization options.
