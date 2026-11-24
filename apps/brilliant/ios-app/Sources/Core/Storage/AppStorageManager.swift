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
            activeProductIdentifier: activeProductIdentifier
        )
        if let encoded = try? JSONEncoder().encode(snapshot) {
            defaults.setData(encoded, forKey: .persistedSessionState)
        }
    }

    public func completeOnboarding(with choices: NuxUserChoices, firstName: String, email: String, isProvisional: Bool) {
        nuxChoices = choices
        user.firstName = firstName.isEmpty ? "Learner" : firstName
        user.email = email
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
        user.isPremium = false
        activeProductIdentifier = nil
        selectedTabIndex = 0
        persist()
        showToast("Signed out of Brilliant", isError: false)
    }

    public func enrollInLearningPath(slug: String) {
        nuxChoices.recommendedLearningPathSlug = slug
        for i in learningPaths.indices {
            learningPaths[i].isEnrolled = (learningPaths[i].slug == slug)
        }
        persist()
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
        showToast("Course progress reset", isError: false)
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
