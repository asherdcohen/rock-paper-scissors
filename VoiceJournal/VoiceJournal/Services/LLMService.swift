import Foundation

struct ProcessedJournalContent {
    let processedNotes: String
    let mood: Mood
    let moodScore: Double
    let tags: [String]
}

@MainActor
class LLMService: ObservableObject {
    // You'll need to add your API key here or load from a config file
    private let apiKey: String
    private let baseURL = "https://api.anthropic.com/v1/messages"

    init(apiKey: String = "") {
        // In production, load this from a secure location
        self.apiKey = apiKey.isEmpty ? ProcessInfo.processInfo.environment["ANTHROPIC_API_KEY"] ?? "" : apiKey
    }

    func processJournalEntry(transcription: String) async throws -> ProcessedJournalContent {
        let prompt = """
        You are a helpful assistant that processes voice journal entries.

        Analyze this journal transcription and provide:
        1. A cleaned up, digestible version of the notes (fix grammar, organize thoughts, but keep the personal voice)
        2. The overall mood/emotional tone on a scale from -1.0 (very negative) to 1.0 (very positive)
        3. 2-5 relevant tags or themes from the entry

        Transcription:
        \(transcription)

        Respond in JSON format:
        {
            "processedNotes": "cleaned up notes here",
            "moodScore": 0.5,
            "tags": ["tag1", "tag2", "tag3"]
        }
        """

        let requestBody: [String: Any] = [
            "model": "claude-3-5-sonnet-20241022",
            "max_tokens": 1024,
            "messages": [
                [
                    "role": "user",
                    "content": prompt
                ]
            ]
        ]

        guard let url = URL(string: baseURL) else {
            throw LLMError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw LLMError.requestFailed
        }

        // Parse the Anthropic API response
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let firstContent = content.first,
              let text = firstContent["text"] as? String else {
            throw LLMError.invalidResponse
        }

        // Extract JSON from the response text
        let jsonData = text.data(using: .utf8)!
        guard let resultJSON = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
              let processedNotes = resultJSON["processedNotes"] as? String,
              let moodScore = resultJSON["moodScore"] as? Double,
              let tags = resultJSON["tags"] as? [String] else {
            throw LLMError.invalidResponse
        }

        let mood = Mood.from(score: moodScore)

        return ProcessedJournalContent(
            processedNotes: processedNotes,
            mood: mood,
            moodScore: moodScore,
            tags: tags
        )
    }
}

enum LLMError: Error {
    case invalidURL
    case requestFailed
    case invalidResponse
    case noAPIKey
}
