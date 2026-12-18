import Foundation

// MARK: - Gemini AI Backend Proxy Client
// Evidence: Routes AI coach/quiz calls through apps/brilliant/mongodb-sync (/api/v1/ai/*)
// so GEMINI_API_KEY is never bundled inside the published .ipa.
public enum GeminiCoachError: LocalizedError {
    case unavailable
    case invalidResponse
    case httpStatus(Int, String?)

    public var errorDescription: String? {
        switch self {
        case .unavailable:
            return "Mèo Sakura AI đang nghỉ ngơi (chưa cấu hình máy chủ MongoDB Sync)."
        case .invalidResponse:
            return "Phản hồi từ Gemini không hợp lệ."
        case .httpStatus(let code, let detail):
            return detail ?? "Gemini trả về lỗi HTTP \(code)."
        }
    }
}

public actor GeminiCoachService {
    public static let shared = GeminiCoachService()

    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func isAvailable(mongoConfig: MongoSyncConfig) -> Bool {
        mongoConfig.isConfigured
    }

    public func explainStep(
        subject: NaturalScienceSubject,
        step: InteractiveLessonStep,
        selectedOptionText: String?,
        correctOptionText: String?,
        mongoConfig: MongoSyncConfig
    ) async throws -> String {
        guard mongoConfig.isConfigured, let baseURL = mongoConfig.trimmedServerURL else {
            throw GeminiCoachError.unavailable
        }
        return try await callBackendExplain(
            baseURL: baseURL,
            mongoConfig: mongoConfig,
            subject: subject.title,
            step: step,
            userAnswer: selectedOptionText ?? "",
            correctAnswer: correctOptionText ?? ""
        )
    }

    public func generateQuizSteps(
        subjectLabel: String = "Tổng hợp Toán, Vật lý, Hoá học, Sinh học",
        count: Int = 4,
        mongoConfig: MongoSyncConfig
    ) async throws -> [InteractiveLessonStep] {
        guard mongoConfig.isConfigured, let baseURL = mongoConfig.trimmedServerURL else {
            throw GeminiCoachError.unavailable
        }
        let clampedCount = min(6, max(1, count))
        return try await callBackendGenerateQuiz(
            baseURL: baseURL,
            mongoConfig: mongoConfig,
            subject: subjectLabel,
            count: clampedCount
        )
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
