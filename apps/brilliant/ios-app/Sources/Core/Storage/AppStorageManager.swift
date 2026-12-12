import Foundation
import Combine

// MARK: - Exact UserDefaults Persistence Client
// Port of UserDefaultsClient.swift (0x10155e730) & recovered keys (0x10155edd0..0x10155bde0)
public enum BrilliantDefaultsKey: String, CaseIterable {
    case deviceId = "brilliant_device_id"
    case lastTabBarItem = "lastTabBarItem"
    case enableSoundEffects = "enable_sound_effects"
    case enableHaptics = "enable_haptics"
    case highlightLeaguesTab = "highlight_leagues_tab"
    case recentServerAddress = "RecentServerAddress"
    case recentServerList = "RecentServerList"
    case recentServerSelected = "RecentServerSelected"
    case numberOfAppLaunches = "numberOfAppLaunches"
    case cacheInvalidations = "kCacheInvalidations"
    case loginPushOptInTimestamp = "loginPushOptInPresentedTimestampKey"
    case eventDebuggingEnabled = "event_debugging_enabled"
    case streakReminderEnabled = "streak_reminder_enabled"
    case streakAlertEnabled = "streak_alert_enabled"
    case leaguesUpdatesEnabled = "leagues_updates_enabled"
    case leaguesAlertsEnabled = "leagues_alerts_enabled"
    case streakGoalLength = "streak_goal_length"
    case mostRecentTabKey = "mostRecentTabKey"
    case persistedSessionState = "brilliant_rebuild_session_state_v1"
}

public final class UserDefaultsClient {
    public static let shared = UserDefaultsClient()
    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if defaults.object(forKey: BrilliantDefaultsKey.enableSoundEffects.rawValue) == nil {
            defaults.set(true, forKey: BrilliantDefaultsKey.enableSoundEffects.rawValue)
        }
        if defaults.object(forKey: BrilliantDefaultsKey.enableHaptics.rawValue) == nil {
            defaults.set(true, forKey: BrilliantDefaultsKey.enableHaptics.rawValue)
        }
        if defaults.string(forKey: BrilliantDefaultsKey.deviceId.rawValue) == nil {
            defaults.set(UUID().uuidString.lowercased(), forKey: BrilliantDefaultsKey.deviceId.rawValue)
        }
    }

    public var deviceId: String {
        if let existing = defaults.string(forKey: BrilliantDefaultsKey.deviceId.rawValue), !existing.isEmpty {
            return existing
        }
        let generated = UUID().uuidString.lowercased()
        defaults.set(generated, forKey: BrilliantDefaultsKey.deviceId.rawValue)
        return generated
    }

    public var enableSoundEffects: Bool {
        get { defaults.bool(forKey: BrilliantDefaultsKey.enableSoundEffects.rawValue) }
        set { defaults.set(newValue, forKey: BrilliantDefaultsKey.enableSoundEffects.rawValue) }
    }

    public var enableHaptics: Bool {
        get { defaults.bool(forKey: BrilliantDefaultsKey.enableHaptics.rawValue) }
        set { defaults.set(newValue, forKey: BrilliantDefaultsKey.enableHaptics.rawValue) }
    }

    public var lastTabBarItem: Int {
        get { defaults.integer(forKey: BrilliantDefaultsKey.lastTabBarItem.rawValue) }
        set { defaults.set(newValue, forKey: BrilliantDefaultsKey.lastTabBarItem.rawValue) }
    }

    public var numberOfAppLaunches: Int {
        get { defaults.integer(forKey: BrilliantDefaultsKey.numberOfAppLaunches.rawValue) }
        set { defaults.set(newValue, forKey: BrilliantDefaultsKey.numberOfAppLaunches.rawValue) }
    }

    public var highlightLeaguesTab: Bool {
        get { defaults.bool(forKey: BrilliantDefaultsKey.highlightLeaguesTab.rawValue) }
        set { defaults.set(newValue, forKey: BrilliantDefaultsKey.highlightLeaguesTab.rawValue) }
    }

    public var recentServerAddress: String? {
        get { defaults.string(forKey: BrilliantDefaultsKey.recentServerAddress.rawValue) }
        set { defaults.set(newValue, forKey: BrilliantDefaultsKey.recentServerAddress.rawValue) }
    }

    public var recentServerList: [String] {
        get { defaults.stringArray(forKey: BrilliantDefaultsKey.recentServerList.rawValue) ?? [] }
        set { defaults.set(newValue, forKey: BrilliantDefaultsKey.recentServerList.rawValue) }
    }

    public var streakGoalLength: Int {
        get {
            let v = defaults.integer(forKey: BrilliantDefaultsKey.streakGoalLength.rawValue)
            return v > 0 ? v : 3
        }
        set { defaults.set(newValue, forKey: BrilliantDefaultsKey.streakGoalLength.rawValue) }
    }

    public func data(forKey key: BrilliantDefaultsKey) -> Data? {
        defaults.data(forKey: key.rawValue)
    }

    public func setData(_ data: Data?, forKey key: BrilliantDefaultsKey) {
        if let data {
            defaults.set(data, forKey: key.rawValue)
        } else {
            defaults.removeObject(forKey: key.rawValue)
        }
    }
}

// MARK: - Server Manager
// Port of ServerManager.swift (0x10155e4a0) & Brilliant-URL.plist
public final class ServerManager: ObservableObject {
    public static let shared = ServerManager()

    public static let productionBaseURL = "https://brilliant.org"
    public static let defaultPresetServers: [(name: String, url: String)] = [
        ("Production", "https://brilliant.org"),
        ("Staging", "https://staging.brilliant.org"),
        ("Local Dev", "https://localhost")
    ]

    @Published public private(set) var currentBaseURLString: String

    private let defaults: UserDefaultsClient

    public init(defaults: UserDefaultsClient = .shared, bundle: Bundle = .main) {
        self.defaults = defaults
        if let override = defaults.recentServerAddress, !override.isEmpty {
            self.currentBaseURLString = override
        } else if let plistURL = bundle.url(forResource: "Brilliant-URL", withExtension: "plist"),
                  let dict = NSDictionary(contentsOf: plistURL) as? [String: Any],
                  let base = dict["base_url"] as? String, !base.isEmpty {
            self.currentBaseURLString = base
        } else {
            self.currentBaseURLString = Self.productionBaseURL
        }
    }

    public var baseURL: URL {
        URL(string: currentBaseURLString) ?? URL(string: Self.productionBaseURL)!
    }

    public var graphqlURL: URL {
        baseURL.appendingPathComponent("graphql")
    }

    public func setServer(urlString: String) {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, URL(string: trimmed) != nil else { return }
        currentBaseURLString = trimmed
        defaults.recentServerAddress = trimmed
        var list = defaults.recentServerList.filter { $0 != trimmed }
        list.insert(trimmed, at: 0)
        defaults.recentServerList = Array(list.prefix(8))
    }

    public func resetToProduction() {
        currentBaseURLString = Self.productionBaseURL
        defaults.recentServerAddress = nil
    }
}

// MARK: - Central App & Learning Session Store (iOS 16 ObservableObject)
// Port of Session.swift + AppDelegate root coordination
public struct PersistedSessionSnapshot: Codable, Equatable {
    public var isAuthenticated: Bool
    public var hasCompletedOnboarding: Bool
    public var user: BrilliantUser
    public var nuxChoices: NuxUserChoices
    public var streakStats: StreakStats
    public var meteringState: ContentMeteringState
    public var courses: [CourseSummary]
    public var learningPaths: [LearningPath]
    public var leagueSummary: LeagueWeekSummary
    public var notificationPreferences: NotificationPreferences
    public var completedLessonsCount: Int
    public var activeProductIdentifier: String?
    public var subjectStats: [String: SubjectPracticeStats]
    public var bestCombo: Int

    public init(
        isAuthenticated: Bool,
        hasCompletedOnboarding: Bool,
        user: BrilliantUser,
        nuxChoices: NuxUserChoices,
        streakStats: StreakStats,
        meteringState: ContentMeteringState,
        courses: [CourseSummary],
        learningPaths: [LearningPath],
        leagueSummary: LeagueWeekSummary,
        notificationPreferences: NotificationPreferences,
        completedLessonsCount: Int,
        activeProductIdentifier: String?,
        subjectStats: [String: SubjectPracticeStats] = [:],
        bestCombo: Int = 0
    ) {
        self.isAuthenticated = isAuthenticated
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.user = user
        self.nuxChoices = nuxChoices
        self.streakStats = streakStats
        self.meteringState = meteringState
        self.courses = courses
        self.learningPaths = learningPaths
        self.leagueSummary = leagueSummary
        self.notificationPreferences = notificationPreferences
        self.completedLessonsCount = completedLessonsCount
        self.activeProductIdentifier = activeProductIdentifier
        self.subjectStats = subjectStats
        self.bestCombo = bestCombo
    }

    private enum CodingKeys: String, CodingKey {
        case isAuthenticated
        case hasCompletedOnboarding
        case user
        case nuxChoices
        case streakStats
        case meteringState
        case courses
        case learningPaths
        case leagueSummary
        case notificationPreferences
        case completedLessonsCount
        case activeProductIdentifier
        case subjectStats
        case bestCombo
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.isAuthenticated = try c.decode(Bool.self, forKey: .isAuthenticated)
        self.hasCompletedOnboarding = try c.decode(Bool.self, forKey: .hasCompletedOnboarding)
        self.user = try c.decode(BrilliantUser.self, forKey: .user)
        self.nuxChoices = try c.decode(NuxUserChoices.self, forKey: .nuxChoices)
        self.streakStats = try c.decode(StreakStats.self, forKey: .streakStats)
        self.meteringState = try c.decode(ContentMeteringState.self, forKey: .meteringState)
        self.courses = try c.decode([CourseSummary].self, forKey: .courses)
        self.learningPaths = try c.decode([LearningPath].self, forKey: .learningPaths)
        self.leagueSummary = try c.decode(LeagueWeekSummary.self, forKey: .leagueSummary)
        self.notificationPreferences = try c.decode(NotificationPreferences.self, forKey: .notificationPreferences)
        self.completedLessonsCount = try c.decode(Int.self, forKey: .completedLessonsCount)
        self.activeProductIdentifier = try c.decodeIfPresent(String.self, forKey: .activeProductIdentifier)
        self.subjectStats = try c.decodeIfPresent([String: SubjectPracticeStats].self, forKey: .subjectStats) ?? [:]
        self.bestCombo = try c.decodeIfPresent(Int.self, forKey: .bestCombo) ?? 0
    }
}

@MainActor
public final class SessionStore: ObservableObject {
    public static let shared = SessionStore()

    @Published public var isAuthenticated: Bool
    @Published public var hasCompletedOnboarding: Bool
    @Published public var user: BrilliantUser
    @Published public var nuxChoices: NuxUserChoices
    @Published public var streakStats: StreakStats
    @Published public var meteringState: ContentMeteringState
    @Published public var courses: [CourseSummary]
    @Published public var learningPaths: [LearningPath]
    @Published public var leagueSummary: LeagueWeekSummary
    @Published public var notificationPreferences: NotificationPreferences
    @Published public var completedLessonsCount: Int
    @Published public var activeProductIdentifier: String?
    @Published public var subjectStats: [String: SubjectPracticeStats]
    @Published public var bestCombo: Int
    @Published public var activeToast: (message: String, isError: Bool)?
    @Published public var selectedTabIndex: Int = 0
    @Published public var pendingDeepLinkCourseSlug: String?
    @Published public var shouldPresentPaywallSheet: Bool = false

    private let defaults: UserDefaultsClient

    public init(defaults: UserDefaultsClient = .shared) {
        self.defaults = defaults
        if let data = defaults.data(forKey: .persistedSessionState),
           let decoded = try? JSONDecoder().decode(PersistedSessionSnapshot.self, from: data) {
            self.isAuthenticated = decoded.isAuthenticated
            self.hasCompletedOnboarding = decoded.hasCompletedOnboarding
            self.user = decoded.user
            self.nuxChoices = decoded.nuxChoices
            self.streakStats = decoded.streakStats
            self.meteringState = decoded.meteringState
            self.courses = decoded.courses
            self.learningPaths = decoded.learningPaths
            self.leagueSummary = decoded.leagueSummary
            self.notificationPreferences = decoded.notificationPreferences
            self.completedLessonsCount = decoded.completedLessonsCount
            self.activeProductIdentifier = decoded.activeProductIdentifier
            self.subjectStats = decoded.subjectStats
            self.bestCombo = decoded.bestCombo
        } else {
            let seed = OfflineFixtures.makeInitialSnapshot(defaults: defaults)
            self.isAuthenticated = seed.isAuthenticated
            self.hasCompletedOnboarding = seed.hasCompletedOnboarding
            self.user = seed.user
            self.nuxChoices = seed.nuxChoices
            self.streakStats = seed.streakStats
            self.meteringState = seed.meteringState
            self.courses = seed.courses
            self.learningPaths = seed.learningPaths
            self.leagueSummary = seed.leagueSummary
            self.notificationPreferences = seed.notificationPreferences
            self.completedLessonsCount = seed.completedLessonsCount
            self.activeProductIdentifier = seed.activeProductIdentifier
            self.subjectStats = seed.subjectStats
            self.bestCombo = seed.bestCombo
        }
    }

    public func persist() {
        let snapshot = PersistedSessionSnapshot(
            isAuthenticated: isAuthenticated,
            hasCompletedOnboarding: hasCompletedOnboarding,
            user: user,
            nuxChoices: nuxChoices,
            streakStats: streakStats,
            meteringState: meteringState,
            courses: courses,
            learningPaths: learningPaths,
            leagueSummary: leagueSummary,
            notificationPreferences: notificationPreferences,
            completedLessonsCount: completedLessonsCount,
            activeProductIdentifier: activeProductIdentifier,
            subjectStats: subjectStats,
            bestCombo: bestCombo
        )
        if let encoded = try? JSONEncoder().encode(snapshot) {
            defaults.setData(encoded, forKey: .persistedSessionState)
        }
    }

    public func completeOnboarding(with choices: NuxUserChoices, firstName: String, email: String, isProvisional: Bool) {
        nuxChoices = choices
        let trimmed = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        user.firstName = trimmed.isEmpty ? "Mèo Con" : trimmed
        user.email = email.isEmpty ? "meocon@sakura.brain" : email
        user.isProvisional = isProvisional
        isAuthenticated = true
        hasCompletedOnboarding = true

        for i in learningPaths.indices {
            learningPaths[i].isEnrolled = (learningPaths[i].slug == choices.recommendedLearningPathSlug)
        }
        persist()
    }

    public func signInDemoOrRemote(email: String, name: String) {
        user.email = email
        if !name.isEmpty { user.firstName = name }
        user.isProvisional = false
        isAuthenticated = true
        hasCompletedOnboarding = true
        persist()
    }

    public func logOut() {
        isAuthenticated = false
        hasCompletedOnboarding = false
        user.isProvisional = true
        user.isPremium = true
        activeProductIdentifier = nil
        selectedTabIndex = 0
        persist()
        showToast("Đã quay về màn hình chào mừng", isError: false)
    }

    public func enrollInLearningPath(slug: String) {
        nuxChoices.recommendedLearningPathSlug = slug
        for i in learningPaths.indices {
            learningPaths[i].isEnrolled = (learningPaths[i].slug == slug)
        }
        persist()
    }

    public func recordSubjectAnswer(subject: NaturalScienceSubject, isCorrect: Bool) {
        var current = subjectStats[subject.rawValue] ?? SubjectPracticeStats()
        current.totalAnswered += 1
        if isCorrect {
            current.correctCount += 1
        }
        subjectStats[subject.rawValue] = current
        persist()
    }

    public func updateBestCombo(_ combo: Int) {
        if combo > bestCombo {
            bestCombo = combo
            persist()
        }
    }

    public func updateLearnerName(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        user.firstName = trimmed
        user.lastName = ""
        if let meIdx = leagueSummary.competitors.firstIndex(where: { $0.isCurrentUser }) {
            let old = leagueSummary.competitors[meIdx]
            leagueSummary.competitors[meIdx] = LeagueCompetitor(
                id: old.id,
                rank: old.rank,
                displayName: user.displayName,
                weeklyXP: old.weeklyXP,
                avatarColorScheme: old.avatarColorScheme,
                isCurrentUser: true,
                streakDays: old.streakDays
            )
        }
        persist()
        showToast("Đã đổi tên thành \(trimmed)!", isError: false)
    }

    public func resetAllProgress() {
        let fresh = OfflineFixtures.makeInitialSnapshot(defaults: defaults)
        isAuthenticated = true
        hasCompletedOnboarding = true
        user = fresh.user
        nuxChoices = fresh.nuxChoices
        streakStats = fresh.streakStats
        meteringState = fresh.meteringState
        courses = fresh.courses
        learningPaths = fresh.learningPaths
        leagueSummary = fresh.leagueSummary
        notificationPreferences = fresh.notificationPreferences
        completedLessonsCount = 0
        activeProductIdentifier = nil
        subjectStats = [:]
        bestCombo = 0
        persist()
        showToast("Đã đặt lại dữ liệu luyện tập", isError: false)
    }

    public func makeQuickBrainMixCourse() -> (course: CourseSummary, chapterSlug: String, node: ICPLessonNode) {
        let sourceCourses = courses.isEmpty ? OfflineFixtures.makeSeededCourses() : courses
        var pickedSteps: [InteractiveLessonStep] = []

        // Pick 1 question from each of the 4 Natural Science subjects first
        var poolBySubject: [NaturalScienceSubject: [InteractiveLessonStep]] = [:]
        for subject in NaturalScienceSubject.allCases {
            let steps = sourceCourses
                .filter { $0.naturalSubject == subject }
                .flatMap { $0.chapters }
                .flatMap { $0.nodes }
                .flatMap { $0.interactiveSteps }
            poolBySubject[subject] = steps
            if let chosen = steps.randomElement() {
                let labeled = InteractiveLessonStep(
                    id: "mix-\(pickedSteps.count + 1)-\(chosen.id)",
                    title: "[\(subject.shortName)] \(chosen.title)",
                    prompt: chosen.prompt,
                    visualDiagramText: chosen.visualDiagramText,
                    hint: chosen.hint,
                    explanation: chosen.explanation,
                    options: chosen.options
                )
                pickedSteps.append(labeled)
            }
        }

        // Add 2 more varied questions from rotating subjects for a 6-question mix
        let subjects = NaturalScienceSubject.allCases
        let offset = completedLessonsCount % max(1, subjects.count)
        for i in 0..<2 {
            let extraSubject = subjects[(offset + i) % subjects.count]
            let candidates = (poolBySubject[extraSubject] ?? []).filter { step in
                !pickedSteps.contains(where: { $0.prompt == step.prompt })
            }
            if let extra = candidates.randomElement() ?? poolBySubject[extraSubject]?.first {
                let labeled = InteractiveLessonStep(
                    id: "mix-\(pickedSteps.count + 1)-\(extra.id)",
                    title: "[\(extraSubject.shortName)] \(extra.title)",
                    prompt: extra.prompt,
                    visualDiagramText: extra.visualDiagramText,
                    hint: extra.hint,
                    explanation: extra.explanation,
                    options: extra.options
                )
                pickedSteps.append(labeled)
            }
        }

        let node = ICPLessonNode(
            id: "quick-mix-node",
            slug: "quick-mix-round",
            title: "Luyện trí não tổng hợp",
            subtitle: "6 câu hỏi nhanh Toán · Lý · Hoá · Sinh",
            type: .practice,
            state: .current,
            isPremiumOnly: false,
            xpReward: 60,
            horizontalOffset: 0.0,
            interactiveSteps: pickedSteps
        )

        let chapterSlug = "quick-mix-chapter"
        let chapter = ICPChapter(
            id: "quick-mix-ch",
            number: 1,
            slug: chapterSlug,
            title: "Thử thách tổng hợp",
            description: "Tổng hợp nhanh 4 môn Khoa học Tự nhiên",
            nodes: [node]
        )

        let course = CourseSummary(
            id: "course-quick-brain-mix",
            slug: "quick-brain-mix",
            title: "Luyện trí não tổng hợp",
            subtitle: "6 câu hỏi nhanh Toán · Lý · Hoá · Sinh cùng Mèo Sakura",
            category: "Toán học",
            difficultyAndCategoryName: "Tổng hợp · 4 môn Tự nhiên",
            colorScheme: .pink,
            imageName: "sparkles",
            percentComplete: 0.0,
            courseLengthDescription: "\(pickedSteps.count) câu hỏi tổng hợp",
            isPremium: false,
            isNew: true,
            isPopular: true,
            isFeatured: true,
            isElective: false,
            chapters: [chapter]
        )

        return (course: course, chapterSlug: chapterSlug, node: node)
    }

    public func recordLessonCompletion(
        courseSlug: String,
        chapterSlug: String,
        lessonSlug: String,
        lessonTitle: String,
        earnedXP: Int,
        accuracyPercent: Int,
        durationSeconds: Int
    ) -> CompletedLessonResult {
        var courseTitle = courseSlug
        var completedChapter = false
        var unlockedNext = false

        if let cIdx = courses.firstIndex(where: { $0.slug == courseSlug }) {
            courseTitle = courses[cIdx].title
            var totalNodes = 0
            var completedNodes = 0

            for chIdx in courses[cIdx].chapters.indices {
                var nodes = courses[cIdx].chapters[chIdx].nodes
                for nIdx in nodes.indices {
                    if unlockedNext && nodes[nIdx].state == .available {
                        let old = nodes[nIdx]
                        nodes[nIdx] = ICPLessonNode(
                            id: old.id, slug: old.slug, title: old.title, subtitle: old.subtitle,
                            type: old.type, state: .current, isPremiumOnly: old.isPremiumOnly,
                            xpReward: old.xpReward, horizontalOffset: old.horizontalOffset,
                            interactiveSteps: old.interactiveSteps
                        )
                        unlockedNext = false
                    }
                    if nodes[nIdx].slug == lessonSlug {
                        let old = nodes[nIdx]
                        nodes[nIdx] = ICPLessonNode(
                            id: old.id, slug: old.slug, title: old.title, subtitle: old.subtitle,
                            type: old.type, state: .completed, isPremiumOnly: old.isPremiumOnly,
                            xpReward: old.xpReward, horizontalOffset: old.horizontalOffset,
                            interactiveSteps: old.interactiveSteps
                        )
                        unlockedNext = true
                    }
                }
                courses[cIdx].chapters[chIdx].nodes = nodes
                if courses[cIdx].chapters[chIdx].slug == chapterSlug &&
                    nodes.allSatisfy({ $0.state == .completed }) {
                    completedChapter = true
                }
                totalNodes += nodes.count
                completedNodes += nodes.filter { $0.state == .completed }.count
            }
            if totalNodes > 0 {
                courses[cIdx].percentComplete = Double(completedNodes) / Double(totalNodes)
            }
        }

        // Update streak if eligible today
        if streakStats.canIncreaseStreak {
            streakStats.currentStreakLength += 1
            streakStats.longestStreakDays = max(streakStats.longestStreakDays, streakStats.currentStreakLength)
            streakStats.historicLongestStreakDays = max(streakStats.historicLongestStreakDays, streakStats.longestStreakDays)
            streakStats.canIncreaseStreak = false
            streakStats.canShowStreakAnimation = true
            if let todayIdx = streakStats.recentDays.lastIndex(where: { $0.isToday }) {
                streakStats.recentDays[todayIdx].completed = true
            }
        }
        streakStats.problemsAttemptedToday += 4
        completedLessonsCount += 1

        // Update XP & league placement
        user.totalXP += earnedXP
        if completedLessonsCount >= 1 {
            user.hasUnlockedLeagues = true
            user.xpNeededToJoinLeagues = 0
        }

        var rankBefore = 1
        var rankAfter = 1
        if let meIdx = leagueSummary.competitors.firstIndex(where: { $0.isCurrentUser }) {
            rankBefore = leagueSummary.competitors[meIdx].rank
            leagueSummary.competitors[meIdx].weeklyXP += earnedXP
            let sorted = leagueSummary.competitors.sorted { $0.weeklyXP > $1.weeklyXP }
            leagueSummary.competitors = sorted.enumerated().map { idx, comp in
                var updated = comp
                updated.rank = idx + 1
                return updated
            }
            rankAfter = leagueSummary.competitors.first(where: { $0.isCurrentUser })?.rank ?? rankBefore
        }

        // Content metering decrement for non-premium
        if !user.isPremium && meteringState.quotaRemaining > 0 {
            meteringState.quotaRemaining -= 1
        }

        persist()
        return CompletedLessonResult(
            courseSlug: courseSlug,
            courseTitle: courseTitle,
            chapterSlug: chapterSlug,
            lessonSlug: lessonSlug,
            lessonTitle: lessonTitle,
            earnedXP: earnedXP,
            accuracyPercent: accuracyPercent,
            durationSeconds: durationSeconds,
            newStreakLength: streakStats.currentStreakLength,
            leagueRankBefore: rankBefore,
            leagueRankAfter: rankAfter,
            unlockedStreakCharge: streakStats.currentStreakLength >= 2 && streakStats.numAvailableStreakCharges < streakStats.maxNumStreakCharges,
            completedChapter: completedChapter,
            isFirstLessonInNUX: completedLessonsCount == 1
        )
    }

    public func restartCourse(slug: String) {
        guard let cIdx = courses.firstIndex(where: { $0.slug == slug }) else { return }
        for chIdx in courses[cIdx].chapters.indices {
            courses[cIdx].chapters[chIdx].nodes = courses[cIdx].chapters[chIdx].nodes.enumerated().map { nIdx, node in
                let resetState: ICPNodeState = (chIdx == 0 && nIdx == 0) ? .current : .available
                return ICPLessonNode(
                    id: node.id, slug: node.slug, title: node.title, subtitle: node.subtitle,
                    type: node.type, state: resetState, isPremiumOnly: node.isPremiumOnly,
                    xpReward: node.xpReward, horizontalOffset: node.horizontalOffset,
                    interactiveSteps: node.interactiveSteps
                )
            }
        }
        courses[cIdx].percentComplete = 0
        persist()
        showToast("Đã đặt lại tiến độ chủ đề", isError: false)
    }

    public func toggleSoundEffects(_ enabled: Bool) {
        user.enableSoundEffects = enabled
        defaults.enableSoundEffects = enabled
        SoundEngine.shared.play(enabled ? .toggleOn : .toggleOff)
        persist()
    }

    public func toggleHaptics(_ enabled: Bool) {
        user.enableHaptics = enabled
        defaults.enableHaptics = enabled
        if enabled { HapticClient.shared.play(.tabControlToggle) }
        persist()
    }

    public func showToast(_ message: String, isError: Bool = false) {
        activeToast = (message, isError)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) { [weak self] in
            if self?.activeToast?.message == message {
                self?.activeToast = nil
            }
        }
    }
}
