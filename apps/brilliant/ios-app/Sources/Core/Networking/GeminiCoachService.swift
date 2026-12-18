import Foundation

// MARK: - Gemini AI Configuration (Loaded from Brilliant-URL.plist / CI Secrets)
// Evidence: Adapted from ServerManager plist resolution (Brilliant-URL.plist) for iOS 16.0+ Swift 5.0
public struct GeminiConfig: Equatable, Sendable {
    public var apiKey: String
    public var model: String
    public var baseURLString: String

    public init(
        apiKey: String = "",
        model: String = "gemini-2.5-flash",
        baseURLString: String = "https://generativelanguage.googleapis.com"
    ) {
        self.apiKey = apiKey
        self.model = model.isEmpty ? "gemini-2.5-flash" : model
        self.baseURLString = baseURLString.isEmpty ? "https://generativelanguage.googleapis.com" : baseURLString
    }

    public var isDirectConfigured: Bool {
        !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    public static func loadFromBundle(_ bundle: Bundle = .main) -> GeminiConfig {
        guard let plistURL = bundle.url(forResource: "Brilliant-URL", withExtension: "plist"),
              let dict = NSDictionary(contentsOf: plistURL) as? [String: Any] else {
            return GeminiConfig()
        }
        let key = (dict["gemini_api_key"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let model = (dict["gemini_model"] as? String ?? "gemini-2.5-flash").trimmingCharacters(in: .whitespacesAndNewlines)
        let baseURL = (dict["gemini_base_url"] as? String ?? "https://generativelanguage.googleapis.com")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return GeminiConfig(
            apiKey: key,
            model: model.isEmpty ? "gemini-2.5-flash" : model,
            baseURLString: baseURL.isEmpty ? "https://generativelanguage.googleapis.com" : baseURL
        )
    }
}

public enum GeminiCoachError: LocalizedError {
    case unavailable
    case invalidResponse
    case httpStatus(Int, String?)

    public var errorDescription: String? {
        switch self {
        case .unavailable:
            return "Mèo Sakura AI đang nghỉ ngơi (chưa cấu hình Gemini trên bản build)."
        case .invalidResponse:
            return "Phản hồi từ Gemini không hợp lệ."
        case .httpStatus(let code, let detail):
            return detail ?? "Gemini trả về lỗi HTTP \(code)."
        }
    }
}

// MARK: - Gemini REST & Backend Proxy Client
public actor GeminiCoachService {
    public static let shared = GeminiCoachService()

    private let session: URLSession
    private let configOverride: GeminiConfig?

    public init(session: URLSession = .shared, configOverride: GeminiConfig? = nil) {
        self.session = session
        self.configOverride = configOverride
    }

    public func currentConfig() -> GeminiConfig {
        configOverride ?? GeminiConfig.loadFromBundle()
    }

    public func isAvailable(mongoConfig: MongoSyncConfig) -> Bool {
        currentConfig().isDirectConfigured || mongoConfig.isConfigured
    }

    public func explainStep(
        subject: NaturalScienceSubject,
        step: InteractiveLessonStep,
        selectedOptionText: String?,
        correctOptionText: String?,
        mongoConfig: MongoSyncConfig
    ) async throws -> String {
        let cfg = currentConfig()

        if cfg.isDirectConfigured {
            let promptLines = [
                "Bạn là Mèo Sakura — gia sư luyện trí não Toán Lý Hoá Sinh thân thiện, ngắn gọn bằng tiếng Việt.",
                "Môn: \(subject.title). Bài: \(step.title).",
                "Câu hỏi: \(step.prompt)",
                selectedOptionText.map { "Đáp án học viên chọn: \($0)" } ?? "",
                correctOptionText.map { "Đáp án đúng: \($0)" } ?? "",
                "Giải thích có sẵn: \(step.explanation)",
                "Hãy giải thích từng bước thật dễ hiểu trong 3-5 câu, có một lời khích lệ dễ thương ở cuối."
            ].filter { !$0.isEmpty }.joined(separator: "\n")

            return try await callDirectGemini(prompt: promptLines, expectJSON: false, config: cfg)
        }

        if mongoConfig.isConfigured, let baseURL = mongoConfig.trimmedServerURL {
            return try await callBackendExplain(
                baseURL: baseURL,
                mongoConfig: mongoConfig,
                subject: subject.title,
                step: step,
                userAnswer: selectedOptionText ?? "",
                correctAnswer: correctOptionText ?? ""
            )
        }

        throw GeminiCoachError.unavailable
    }

    public func generateQuizSteps(
        subjectLabel: String = "Tổng hợp Toán, Vật lý, Hoá học, Sinh học",
        count: Int = 4,
        mongoConfig: MongoSyncConfig
    ) async throws -> [InteractiveLessonStep] {
        let cfg = currentConfig()
        let clampedCount = min(6, max(1, count))

        if cfg.isDirectConfigured {
            let prompt = """
            Tạo đúng \(clampedCount) câu hỏi trắc nghiệm luyện trí não ngắn gọn bằng tiếng Việt cho chủ đề: \(subjectLabel).
            Bắt buộc bắt đầu trường title bằng đúng 1 trong 4 nhãn: [Toán], [Lý], [Hoá], hoặc [Sinh].
            Trả về JSON array hợp lệ theo đúng cấu trúc:
            [{"id":"ai-1","title":"[Toán] Tiêu đề ngắn","prompt":"Nội dung câu hỏi","visualDiagramText":null,"hint":"Gợi ý ngắn","explanation":"Giải thích đáp án đúng","options":[{"id":"a","text":"Lựa chọn A","isCorrect":false},{"id":"b","text":"Lựa chọn B","isCorrect":true},{"id":"c","text":"Lựa chọn C","isCorrect":false},{"id":"d","text":"Lựa chọn D","isCorrect":false}]}]
            Mỗi câu bắt buộc có đúng 4 options và đúng 1 option có isCorrect=true.
            """
            let jsonText = try await callDirectGemini(prompt: prompt, expectJSON: true, config: cfg)
            return try decodeQuizSteps(fromJSONText: jsonText)
        }

        if mongoConfig.isConfigured, let baseURL = mongoConfig.trimmedServerURL {
            return try await callBackendGenerateQuiz(
                baseURL: baseURL,
                mongoConfig: mongoConfig,
                subject: subjectLabel,
                count: clampedCount
            )
        }

        throw GeminiCoachError.unavailable
    }

    private func callDirectGemini(
        prompt: String,
        expectJSON: Bool,
        config: GeminiConfig
    ) async throws -> String {
        let cleanBase = config.baseURLString.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let encodedModel = config.model.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? "gemini-2.5-flash"
        let encodedKey = config.apiKey.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? config.apiKey
        guard let url = URL(string: "\(cleanBase)/v1beta/models/\(encodedModel):generateContent?key=\(encodedKey)") else {
            throw GeminiCoachError.invalidResponse
        }

        var generationConfig: [String: Any] = [
            "temperature": expectJSON ? 0.7 : 0.6
        ]
        if expectJSON {
            generationConfig["responseMimeType"] = "application/json"
        } else {
            generationConfig["maxOutputTokens"] = 600
        }

        let payload: [String: Any] = [
            "contents": [
                [
                    "role": "user",
                    "parts": [["text": prompt]]
                ]
            ],
            "generationConfig": generationConfig
        ]

        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw GeminiCoachError.invalidResponse
        }
        guard (200...299).contains(http.statusCode) else {
            let detail = String(data: data, encoding: .utf8)
            throw GeminiCoachError.httpStatus(http.statusCode, detail)
        }

        struct GeminiGenerateResponse: Decodable {
            struct Candidate: Decodable {
                struct Content: Decodable {
                    struct Part: Decodable {
                        let text: String?
                    }
                    let parts: [Part]?
                }
                let content: Content?
            }
            let candidates: [Candidate]?
        }

        let decoded = try JSONDecoder().decode(GeminiGenerateResponse.self, from: data)
        let text = decoded.candidates?.first?.content?.parts?
            .compactMap(\.text)
            .joined()
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !text.isEmpty else {
            throw GeminiCoachError.invalidResponse
        }
        return text
    }

    private func callBackendExplain(
        baseURL: URL,
        mongoConfig: MongoSyncConfig,
        subject: String,
        step: InteractiveLessonStep,
        userAnswer: String,
        correctAnswer: String
    ) async throws -> String {
        let cleanBase = baseURL.absoluteString.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let url = URL(string: cleanBase + "/api/v1/ai/explain") else {
            throw GeminiCoachError.invalidResponse
        }
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        applyBackendAuth(to: &request, config: mongoConfig)

        let body: [String: Any] = [
            "subject": subject,
            "title": step.title,
            "prompt": step.prompt,
            "explanation": step.explanation,
            "userAnswer": userAnswer,
            "correctAnswer": correctAnswer
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw GeminiCoachError.invalidResponse
        }
        guard (200...299).contains(http.statusCode) else {
            throw GeminiCoachError.httpStatus(http.statusCode, String(data: data, encoding: .utf8))
        }
        struct ExplainResp: Decodable {
            let answer: String
        }
        return try JSONDecoder().decode(ExplainResp.self, from: data).answer
    }

    private func callBackendGenerateQuiz(
        baseURL: URL,
        mongoConfig: MongoSyncConfig,
        subject: String,
        count: Int
    ) async throws -> [InteractiveLessonStep] {
        let cleanBase = baseURL.absoluteString.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let url = URL(string: cleanBase + "/api/v1/ai/generate-quiz") else {
            throw GeminiCoachError.invalidResponse
        }
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 25)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        applyBackendAuth(to: &request, config: mongoConfig)

        let body: [String: Any] = [
            "subject": subject,
            "count": count
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw GeminiCoachError.invalidResponse
        }
        guard (200...299).contains(http.statusCode) else {
            throw GeminiCoachError.httpStatus(http.statusCode, String(data: data, encoding: .utf8))
        }
        struct QuizResp: Decodable {
            let steps: [InteractiveLessonStep]
        }
        let decoded = try JSONDecoder().decode(QuizResp.self, from: data)
        let valid = sanitizeSteps(decoded.steps)
        guard !valid.isEmpty else {
            throw GeminiCoachError.invalidResponse
        }
        return valid
    }

    private func decodeQuizSteps(fromJSONText rawText: String) throws -> [InteractiveLessonStep] {
        var cleaned = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("```") {
            cleaned = cleaned
                .replacingOccurrences(of: "```json", with: "")
                .replacingOccurrences(of: "```", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        guard let data = cleaned.data(using: .utf8) else {
            throw GeminiCoachError.invalidResponse
        }
        let decoded = try JSONDecoder().decode([InteractiveLessonStep].self, from: data)
        let valid = sanitizeSteps(decoded)
        guard !valid.isEmpty else {
            throw GeminiCoachError.invalidResponse
        }
        return valid
    }

    private func sanitizeSteps(_ steps: [InteractiveLessonStep]) -> [InteractiveLessonStep] {
        steps.enumerated().compactMap { idx, step in
            guard !step.prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  step.options.count >= 2,
                  step.options.contains(where: \.isCorrect) else {
                return nil
            }
            return InteractiveLessonStep(
                id: step.id.isEmpty ? "ai-step-\(idx + 1)" : step.id,
                title: step.title.isEmpty ? "Thử thách AI #\(idx + 1)" : step.title,
                prompt: step.prompt,
                visualDiagramText: step.visualDiagramText,
                hint: step.hint.isEmpty ? "Đọc kỹ dữ kiện đề bài nhé!" : step.hint,
                explanation: step.explanation.isEmpty ? "Xem lại đáp án đúng ở trên nhé!" : step.explanation,
                options: step.options
            )
        }
    }

    private func applyBackendAuth(to request: inout URLRequest, config: MongoSyncConfig) {
        let key = config.apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        if !key.isEmpty {
            request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
            request.setValue(key, forHTTPHeaderField: "X-API-Key")
        }
    }
}
