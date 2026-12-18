import Foundation

// MARK: - MongoDB Sync Configuration & Status
// Evidence: Ported alongside BrilliantNetworkClient & AppStorageManager for iOS 16.0+ Swift 5.0
public struct MongoSyncConfig: Codable, Equatable, Sendable {
    public var serverURLString: String
    public var apiKey: String
    public var syncUserId: String
    public var autoSyncEnabled: Bool

    public init(
        serverURLString: String = "",
        apiKey: String = "",
        syncUserId: String = "",
        autoSyncEnabled: Bool = true
    ) {
        self.serverURLString = serverURLString
        self.apiKey = apiKey
        self.syncUserId = syncUserId
        self.autoSyncEnabled = autoSyncEnabled
    }

    public var trimmedServerURL: URL? {
        let trimmed = serverURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let url = URL(string: trimmed),
              let scheme = url.scheme?.lowercased(),
              (scheme == "http" || scheme == "https"),
              url.host != nil else {
            return nil
        }
        return url
    }

    public var isConfigured: Bool {
        trimmedServerURL != nil && !syncUserId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

public enum MongoSyncStatus: Equatable, Sendable {
    case unconfigured
    case idle
    case syncing
    case synced(Date)
    case pendingOffline(String)
    case error(String)

    public var label: String {
        switch self {
        case .unconfigured:
            return "Chưa cấu hình máy chủ MongoDB"
        case .idle:
            return "Sẵn sàng đồng bộ"
        case .syncing:
            return "Đang đồng bộ với MongoDB..."
        case .synced(let date):
            let fmt = DateFormatter()
            fmt.dateFormat = "HH:mm"
            return "Đã đồng bộ lúc \(fmt.string(from: date))"
        case .pendingOffline(let reason):
            return "Chờ kết nối mạng (\(reason))"
        case .error(let msg):
            return "Lỗi đồng bộ: \(msg)"
        }
    }
}

// MARK: - MongoDB Wire DTOs
public struct MongoCourseProgressRecord: Codable, Equatable, Sendable {
    public var percentComplete: Double
    public var completedNodeSlugs: [String]

    public init(percentComplete: Double = 0, completedNodeSlugs: [String] = []) {
        self.percentComplete = percentComplete
        self.completedNodeSlugs = completedNodeSlugs
    }
}

public struct MongoUserSyncPayload: Codable, Equatable, Sendable {
    public var syncUserId: String
    public var deviceId: String
    public var user: BrilliantUser
    public var nuxChoices: NuxUserChoices
    public var streakStats: StreakStats
    public var completedLessonsCount: Int
    public var completedNodeKeys: [String]
    public var courseProgress: [String: MongoCourseProgressRecord]
    public var enrolledLearningPathSlug: String
    public var subjectStats: [String: SubjectPracticeStats]
    public var bestCombo: Int
    public var notificationPreferences: NotificationPreferences
    public var clientUpdatedAt: String
    public var serverUpdatedAt: String?
    public var revision: Int?
    public var forceReset: Bool?

    public init(
        syncUserId: String,
        deviceId: String,
        user: BrilliantUser,
        nuxChoices: NuxUserChoices,
        streakStats: StreakStats,
        completedLessonsCount: Int,
        completedNodeKeys: [String],
        courseProgress: [String: MongoCourseProgressRecord],
        enrolledLearningPathSlug: String,
        subjectStats: [String: SubjectPracticeStats],
        bestCombo: Int,
        notificationPreferences: NotificationPreferences,
        clientUpdatedAt: String,
        serverUpdatedAt: String? = nil,
        revision: Int? = nil,
        forceReset: Bool? = nil
    ) {
        self.syncUserId = syncUserId
        self.deviceId = deviceId
        self.user = user
        self.nuxChoices = nuxChoices
        self.streakStats = streakStats
        self.completedLessonsCount = completedLessonsCount
        self.completedNodeKeys = completedNodeKeys
        self.courseProgress = courseProgress
        self.enrolledLearningPathSlug = enrolledLearningPathSlug
        self.subjectStats = subjectStats
        self.bestCombo = bestCombo
        self.notificationPreferences = notificationPreferences
        self.clientUpdatedAt = clientUpdatedAt
        self.serverUpdatedAt = serverUpdatedAt
        self.revision = revision
        self.forceReset = forceReset
    }
}

public struct MongoHealthResponse: Codable, Equatable, Sendable {
    public let ok: Bool
    public let backend: String?
    public let database: String?
    public let courses: Int?
    public let users: Int?
}

public struct MongoLessonsSyncResponse: Codable, Equatable, Sendable {
    public let ok: Bool?
    public let courses: [CourseSummary]
    public let total: Int?
    public let updatedAt: String?
}

public struct MongoLessonsSeedResponse: Codable, Equatable, Sendable {
    public let ok: Bool?
    public let upsertedCount: Int?
    public let totalCourses: Int?
    public let updatedAt: String?
}

public struct MongoUserSyncResponse: Codable, Equatable, Sendable {
    public let ok: Bool?
    public let found: Bool?
    public let merged: Bool?
    public let record: MongoUserSyncPayload?
}

// MARK: - Conflict-Safe Merge Engine
// Evidence: Deterministic client-side merge companion to apps/brilliant/mongodb-sync/src/merge.js
public enum MongoSyncMergeEngine {
    public static func isoTimestamp(from date: Date = Date()) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.string(from: date)
    }

    public static func parseIsoDate(_ string: String?) -> Date? {
        guard let string, !string.isEmpty else { return nil }
        let withFrac = ISO8601DateFormatter()
        withFrac.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = withFrac.date(from: string) { return d }
        let plain = ISO8601DateFormatter()
        plain.formatOptions = [.withInternetDateTime]
        return plain.date(from: string)
    }

    public static func nodeKey(courseSlug: String, chapterSlug: String, nodeSlug: String) -> String {
        "\(courseSlug)/\(chapterSlug)/\(nodeSlug)"
    }

    public static func extractCompletedNodeKeys(from courses: [CourseSummary]) -> [String] {
        var keys = Set<String>()
        for course in courses {
            for chapter in course.chapters {
                for node in chapter.nodes where node.state == .completed {
                    keys.insert(nodeKey(courseSlug: course.slug, chapterSlug: chapter.slug, nodeSlug: node.slug))
                }
            }
        }
        return keys.sorted()
    }

    public static func extractCourseProgress(from courses: [CourseSummary]) -> [String: MongoCourseProgressRecord] {
        var result: [String: MongoCourseProgressRecord] = [:]
        for course in courses {
            let completedSlugs = course.chapters
                .flatMap { $0.nodes }
                .filter { $0.state == .completed }
                .map(\.slug)
            result[course.slug] = MongoCourseProgressRecord(
                percentComplete: course.percentComplete,
                completedNodeSlugs: Array(Set(completedSlugs)).sorted()
            )
        }
        return result
    }

    public static func makeUserSyncPayload(
        from snapshot: PersistedSessionSnapshot,
        syncUserId: String,
        deviceId: String,
        clientUpdatedAt: String = isoTimestamp(),
        forceReset: Bool? = nil
    ) -> MongoUserSyncPayload {
        let enrolledSlug = snapshot.learningPaths.first(where: \.isEnrolled)?.slug
            ?? snapshot.nuxChoices.recommendedLearningPathSlug
        return MongoUserSyncPayload(
            syncUserId: syncUserId,
            deviceId: deviceId,
            user: snapshot.user,
            nuxChoices: snapshot.nuxChoices,
            streakStats: snapshot.streakStats,
            completedLessonsCount: snapshot.completedLessonsCount,
            completedNodeKeys: extractCompletedNodeKeys(from: snapshot.courses),
            courseProgress: extractCourseProgress(from: snapshot.courses),
            enrolledLearningPathSlug: enrolledSlug,
            subjectStats: snapshot.subjectStats,
            bestCombo: snapshot.bestCombo,
            notificationPreferences: snapshot.notificationPreferences,
            clientUpdatedAt: clientUpdatedAt,
            forceReset: forceReset
        )
    }

    /// Merges remote MongoDB lesson definitions with existing local node completion states.
    public static func applySyncedCourses(
        _ remoteCourses: [CourseSummary],
        preservingProgressFrom localCourses: [CourseSummary],
        completedNodeKeys: Set<String>,
        remoteProgress: [String: MongoCourseProgressRecord] = [:]
    ) -> [CourseSummary] {
        guard !remoteCourses.isEmpty else { return localCourses }

        let localCompletedKeys = Set(extractCompletedNodeKeys(from: localCourses))
        let allCompletedKeys = localCompletedKeys.union(completedNodeKeys)

        var mergedCourses: [CourseSummary] = remoteCourses.map { remoteCourse in
            var course = remoteCourse
            let remoteSlugsForCourse = Set(remoteProgress[course.slug]?.completedNodeSlugs ?? [])
            let localCourse = localCourses.first(where: { $0.slug == course.slug })
            let localCompletedSlugs = Set(
                localCourse?.chapters.flatMap { $0.nodes }.filter { $0.state == .completed }.map(\.slug) ?? []
            )
            let combinedCompletedSlugs = remoteSlugsForCourse.union(localCompletedSlugs)

            var totalNodes = 0
            var completedNodes = 0
            var assignedCurrent = false

            for chIdx in course.chapters.indices {
                let chapter = course.chapters[chIdx]
                var updatedNodes: [ICPLessonNode] = []
                for node in chapter.nodes {
                    let key = nodeKey(courseSlug: course.slug, chapterSlug: chapter.slug, nodeSlug: node.slug)
                    let isDone = allCompletedKeys.contains(key) || combinedCompletedSlugs.contains(node.slug)
                    let newState: ICPNodeState
                    if isDone {
                        newState = .completed
                        completedNodes += 1
                    } else if !assignedCurrent {
                        newState = .current
                        assignedCurrent = true
                    } else {
                        newState = .available
                    }
                    totalNodes += 1
                    updatedNodes.append(
                        ICPLessonNode(
                            id: node.id,
                            slug: node.slug,
                            title: node.title,
                            subtitle: node.subtitle,
                            type: node.type,
                            state: newState,
                            isPremiumOnly: node.isPremiumOnly,
                            xpReward: node.xpReward,
                            horizontalOffset: node.horizontalOffset,
                            interactiveSteps: node.interactiveSteps
                        )
                    )
                }
                course.chapters[chIdx].nodes = updatedNodes
            }

            if totalNodes > 0 {
                course.percentComplete = Double(completedNodes) / Double(totalNodes)
            } else {
                course.percentComplete = max(
                    localCourse?.percentComplete ?? 0,
                    remoteProgress[course.slug]?.percentComplete ?? 0
                )
            }
            return course
        }

        // Retain any local-only courses not yet seeded on the server
        let remoteSlugs = Set(mergedCourses.map(\.slug))
        for local in localCourses where !remoteSlugs.contains(local.slug) {
            mergedCourses.append(local)
        }
        return mergedCourses
    }

    /// Merges a MongoDB user record into the local session snapshot without losing progress.
    public static func applySyncedUserRecord(
        _ remote: MongoUserSyncPayload,
        to local: PersistedSessionSnapshot,
        localUpdatedAt: String?
    ) -> PersistedSessionSnapshot {
        var merged = local

        let remoteDate = parseIsoDate(remote.clientUpdatedAt) ?? .distantPast
        let localDate = parseIsoDate(localUpdatedAt) ?? .distantPast
        let remoteIsNewer = remoteDate >= localDate

        if remoteIsNewer {
            merged.user = remote.user
            merged.nuxChoices = remote.nuxChoices
            merged.notificationPreferences = remote.notificationPreferences
        }
        // Monotonic max for XP & league unlock flags
        merged.user.totalXP = max(local.user.totalXP, remote.user.totalXP)
        merged.user.hasUnlockedLeagues = local.user.hasUnlockedLeagues || remote.user.hasUnlockedLeagues
        merged.user.xpNeededToJoinLeagues = min(local.user.xpNeededToJoinLeagues, remote.user.xpNeededToJoinLeagues)

        merged.completedLessonsCount = max(local.completedLessonsCount, remote.completedLessonsCount)
        merged.bestCombo = max(local.bestCombo, remote.bestCombo)

        merged.streakStats = mergeStreakStats(local: local.streakStats, remote: remote.streakStats)

        // Merge subject stats
        var mergedSubjects = local.subjectStats
        for (subject, rStats) in remote.subjectStats {
            let lStats = mergedSubjects[subject] ?? SubjectPracticeStats()
            let total = max(lStats.totalAnswered, rStats.totalAnswered)
            let correct = min(total, max(lStats.correctCount, rStats.correctCount))
            mergedSubjects[subject] = SubjectPracticeStats(correctCount: correct, totalAnswered: total)
        }
        merged.subjectStats = mergedSubjects

        // Merge enrolled learning path
        let targetPathSlug = remoteIsNewer && !remote.enrolledLearningPathSlug.isEmpty
            ? remote.enrolledLearningPathSlug
            : (merged.learningPaths.first(where: \.isEnrolled)?.slug ?? remote.enrolledLearningPathSlug)
        if !targetPathSlug.isEmpty {
            merged.nuxChoices.recommendedLearningPathSlug = targetPathSlug
            for i in merged.learningPaths.indices {
                merged.learningPaths[i].isEnrolled = (merged.learningPaths[i].slug == targetPathSlug)
            }
        }

        // Apply completed node keys across courses
        merged.courses = applySyncedCourses(
            merged.courses,
            preservingProgressFrom: local.courses,
            completedNodeKeys: Set(remote.completedNodeKeys),
            remoteProgress: remote.courseProgress
        )

        // Update current user entry on league leaderboard
        if let meIdx = merged.leagueSummary.competitors.firstIndex(where: { $0.isCurrentUser }) {
            let old = merged.leagueSummary.competitors[meIdx]
            merged.leagueSummary.competitors[meIdx] = LeagueCompetitor(
                id: old.id,
                rank: old.rank,
                displayName: merged.user.displayName,
                weeklyXP: max(old.weeklyXP, merged.user.totalXP),
                avatarColorScheme: old.avatarColorScheme,
                isCurrentUser: true,
                streakDays: max(old.streakDays, merged.streakStats.currentStreakLength)
            )
        }

        return merged
    }

    public static func mergeStreakStats(local: StreakStats, remote: StreakStats) -> StreakStats {
        let lRoll = local.lastRolloverDay ?? ""
        let rRoll = remote.lastRolloverDay ?? ""
        let sameRolloverDay = (lRoll == rRoll)

        let remoteHasNewerRollover = rRoll > lRoll
        let newer = remoteHasNewerRollover ? remote : local
        let older = remoteHasNewerRollover ? local : remote

        let sameWeek: Bool = {
            if sameRolloverDay { return true }
            guard let nWeek = mondayWeekStartKey(newer.lastRolloverDay),
                  let oWeek = mondayWeekStartKey(older.lastRolloverDay) else {
                return false
            }
            return nWeek == oWeek
        }()

        let olderDaysById = Dictionary(uniqueKeysWithValues: older.recentDays.map { ($0.id, $0) })
        var mergedDays: [StreakDay] = newer.recentDays
        if sameWeek {
            let newerIds = Set(newer.recentDays.map(\.id))
            mergedDays = newer.recentDays.map { day in
                var updated = day
                if let oDay = olderDaysById[day.id] {
                    updated.completed = day.completed || oDay.completed
                    updated.isFreezeUsed = day.isFreezeUsed || oDay.isFreezeUsed
                }
                return updated
            }
            for oDay in older.recentDays where !newerIds.contains(oDay.id) {
                mergedDays.append(oDay)
            }
        }

        let lLesson = local.lastLessonDay ?? ""
        let rLesson = remote.lastLessonDay ?? ""
        let latestLesson = [lLesson, rLesson].filter { !$0.isEmpty }.max()

        if sameRolloverDay {
            var streak = newer
            streak.currentStreakLength = max(local.currentStreakLength, remote.currentStreakLength)
            streak.longestStreakDays = max(local.longestStreakDays, remote.longestStreakDays)
            streak.historicLongestStreakDays = max(local.historicLongestStreakDays, remote.historicLongestStreakDays)
            streak.problemsAttemptedToday = max(local.problemsAttemptedToday, remote.problemsAttemptedToday)
            if lLesson != rLesson {
                streak.numAvailableStreakCharges = lLesson > rLesson
                    ? local.numAvailableStreakCharges
                    : remote.numAvailableStreakCharges
            } else if local.currentStreakLength != remote.currentStreakLength {
                streak.numAvailableStreakCharges = local.currentStreakLength > remote.currentStreakLength
                    ? local.numAvailableStreakCharges
                    : remote.numAvailableStreakCharges
            } else {
                streak.numAvailableStreakCharges = max(local.numAvailableStreakCharges, remote.numAvailableStreakCharges)
            }
            streak.canIncreaseStreak = local.canIncreaseStreak && remote.canIncreaseStreak
            streak.lastLessonDay = latestLesson
            streak.lastRolloverDay = newer.lastRolloverDay
            streak.recentDays = mergedDays
            return streak
        }

        let olderIsLegacyPreRollover = (older.lastRolloverDay ?? "").isEmpty
        let olderLessonSameAsNewerRoll = (older.lastLessonDay != nil && older.lastLessonDay == newer.lastRolloverDay)
        let olderLessonDeltaSeconds: TimeInterval? = {
            guard let nDate = parseDayKeyUTC(newer.lastRolloverDay),
                  let oDate = parseDayKeyUTC(older.lastLessonDay) else {
                return nil
            }
            return nDate.timeIntervalSince(oDate)
        }()
        let olderLessonGreater = (older.lastLessonDay ?? "") > (newer.lastLessonDay ?? "")
        let olderHasNewerActiveLesson = olderLessonGreater && (olderLessonDeltaSeconds.map { $0 <= 86_400 } ?? false)
        let olderHasFreezeProtectedStreak = olderLessonGreater
            && olderLessonDeltaSeconds == 172_800
            && older.currentStreakLength > 0
            && older.numAvailableStreakCharges > 0

        var streak = newer
        if olderIsLegacyPreRollover {
            streak.currentStreakLength = max(newer.currentStreakLength, older.currentStreakLength)
            streak.numAvailableStreakCharges = max(newer.numAvailableStreakCharges, older.numAvailableStreakCharges)
        } else if olderHasNewerActiveLesson {
            streak.currentStreakLength = older.currentStreakLength
            streak.numAvailableStreakCharges = older.numAvailableStreakCharges
        } else if olderHasFreezeProtectedStreak {
            streak.currentStreakLength = older.currentStreakLength
            streak.numAvailableStreakCharges = older.numAvailableStreakCharges - 1
        } else {
            streak.currentStreakLength = newer.currentStreakLength
            streak.numAvailableStreakCharges = newer.numAvailableStreakCharges
        }
        streak.longestStreakDays = max(local.longestStreakDays, remote.longestStreakDays)
        streak.historicLongestStreakDays = max(local.historicLongestStreakDays, remote.historicLongestStreakDays)
        streak.problemsAttemptedToday = olderLessonSameAsNewerRoll
            ? max(newer.problemsAttemptedToday, older.problemsAttemptedToday)
            : newer.problemsAttemptedToday
        streak.canIncreaseStreak = olderLessonSameAsNewerRoll
            ? (newer.canIncreaseStreak && older.canIncreaseStreak)
            : newer.canIncreaseStreak
        streak.lastLessonDay = latestLesson
        streak.lastRolloverDay = newer.lastRolloverDay
        streak.recentDays = mergedDays
        return streak
    }

    private static func parseDayKeyUTC(_ dayKey: String?) -> Date? {
        guard let dayKey, !dayKey.isEmpty else { return nil }
        let parts = dayKey.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }

    private static func mondayWeekStartKey(_ dayKey: String?) -> String? {
        guard let date = parseDayKeyUTC(dayKey) else { return nil }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        let weekdayMon0 = (cal.component(.weekday, from: date) + 5) % 7
        guard let monday = cal.date(byAdding: .day, value: -weekdayMon0, to: date) else { return nil }
        let comps = cal.dateComponents([.year, .month, .day], from: monday)
        return String(format: "%04d-%02d-%02d", comps.year ?? 2026, comps.month ?? 1, comps.day ?? 1)
    }
}

// MARK: - MongoDB HTTP Sync Client
public enum MongoSyncError: LocalizedError {
    case notConfigured
    case invalidEndpoint
    case httpStatus(Int, String?)
    case decodingFailed(String)

    public var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "Chưa cấu hình URL máy chủ MongoDB."
        case .invalidEndpoint:
            return "URL máy chủ MongoDB không hợp lệ."
        case .httpStatus(let code, let detail):
            return detail ?? "Máy chủ trả về mã lỗi HTTP \(code)."
        case .decodingFailed(let detail):
            return "Không thể đọc dữ liệu đồng bộ: \(detail)"
        }
    }
}

public actor MongoSyncAPIClient {
    public static let shared = MongoSyncAPIClient()

    private let session: URLSession
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(session: URLSession = .shared) {
        self.session = session
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
    }

    public func testHealth(config: MongoSyncConfig) async throws -> MongoHealthResponse {
        let request = try makeRequest(path: "/health", method: "GET", config: config)
        let (data, _) = try await perform(request)
        return try decode(MongoHealthResponse.self, from: data)
    }

    public func pullLessons(config: MongoSyncConfig) async throws -> MongoLessonsSyncResponse {
        let request = try makeRequest(path: "/api/v1/lessons/sync", method: "GET", config: config)
        let (data, _) = try await perform(request)
        return try decode(MongoLessonsSyncResponse.self, from: data)
    }

    public func pushLessons(_ courses: [CourseSummary], config: MongoSyncConfig) async throws -> MongoLessonsSeedResponse {
        struct SeedBody: Encodable {
            let courses: [CourseSummary]
        }
        var request = try makeRequest(path: "/api/v1/lessons/sync", method: "POST", config: config)
        request.httpBody = try encoder.encode(SeedBody(courses: courses))
        let (data, _) = try await perform(request)
        return try decode(MongoLessonsSeedResponse.self, from: data)
    }

    public func pullUser(syncUserId: String, config: MongoSyncConfig) async throws -> MongoUserSyncPayload? {
        let encodedId = syncUserId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? syncUserId
        let request = try makeRequest(path: "/api/v1/users/\(encodedId)/sync", method: "GET", config: config)
        do {
            let (data, _) = try await perform(request)
            let response = try decode(MongoUserSyncResponse.self, from: data)
            return response.record
        } catch MongoSyncError.httpStatus(404, _) {
            return nil
        }
    }

    public func pushUser(_ payload: MongoUserSyncPayload, config: MongoSyncConfig) async throws -> MongoUserSyncPayload {
        let encodedId = payload.syncUserId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? payload.syncUserId
        var request = try makeRequest(path: "/api/v1/users/\(encodedId)/sync", method: "PUT", config: config)
        request.httpBody = try encoder.encode(payload)
        let (data, _) = try await perform(request)
        let response = try decode(MongoUserSyncResponse.self, from: data)
        if let record = response.record {
            return record
        }
        return payload
    }

    public func deleteUser(syncUserId: String, config: MongoSyncConfig) async throws {
        let encodedId = syncUserId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? syncUserId
        let request = try makeRequest(path: "/api/v1/users/\(encodedId)/sync", method: "DELETE", config: config)
        _ = try await perform(request)
    }

    private func makeRequest(path: String, method: String, config: MongoSyncConfig) throws -> URLRequest {
        guard let baseURL = config.trimmedServerURL else {
            throw MongoSyncError.notConfigured
        }
        let cleanBase = baseURL.absoluteString.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let fullURL = URL(string: cleanBase + path) else {
            throw MongoSyncError.invalidEndpoint
        }
        var request = URLRequest(url: fullURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let key = config.apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        if !key.isEmpty {
            request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
            request.setValue(key, forHTTPHeaderField: "X-API-Key")
        }
        return request
    }

    private func perform(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw MongoSyncError.invalidEndpoint
        }
        guard (200...299).contains(http.statusCode) else {
            let detail = String(data: data, encoding: .utf8)
            throw MongoSyncError.httpStatus(http.statusCode, detail)
        }
        return (data, http)
    }

    private func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw MongoSyncError.decodingFailed(error.localizedDescription)
        }
    }
}
