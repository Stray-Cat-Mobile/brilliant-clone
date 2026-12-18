import Foundation

// MARK: - NUX Models
// Port of Brilliant.NuxPage, NuxScreenFeature & KojiNUX assets (__swift5_types)
public enum NuxPage: String, Codable, CaseIterable, Identifiable, Sendable {
    case preSignupTourIntro
    case kojiIntro
    case persona
    case interest
    case goalSlide
    case topic
    case comfortLevel
    case skillsSlide
    case dailyLearningGoal
    case habitTime
    case pushNotificationFirst
    case prop3
    case testimonialSlide
    case tryLol
    case lolLessonChoice
    case signUp
    case paywall
    case learningPath

    public var id: String { rawValue }
}

public enum NuxPersona: String, Codable, CaseIterable, Identifiable, Sendable {
    case student = "student-persona"
    case professional = "professional-persona"
    case lifelongLearner = "lifelong-learner-persona"
    case parent = "parent-persona"
    case teacher = "teacher-persona"
    case other = "other-persona"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .student: return "Student"
        case .professional: return "Professional"
        case .lifelongLearner: return "Lifelong learner"
        case .parent: return "Parent"
        case .teacher: return "Teacher"
        case .other: return "Something else"
        }
    }

    public var assetName: String {
        switch self {
        case .student: return "KojiNUX_Persona_Target"
        case .professional: return "KojiNUX_Persona_Graph"
        case .lifelongLearner: return "KojiNUX_Persona_Rocket"
        case .parent: return "KojiNUX_Persona_Apple"
        case .teacher: return "KojiNUX_Persona_Journal"
        case .other: return "KojiNUX_Persona_Unicorn"
        }
    }
}

public enum NuxInterest: String, Codable, CaseIterable, Identifiable, Sendable {
    case problemSolving = "problem_solving"
    case coding = "coding"
    case dataAI = "data_ai"
    case mathFoundations = "math_foundations"
    case scienceUnderstanding = "science"
    case curious = "curious"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .problemSolving: return "Sharpening problem-solving skills"
        case .coding: return "Learning to code"
        case .dataAI: return "Mastering AI & data analysis"
        case .mathFoundations: return "Refreshing my math foundations"
        case .scienceUnderstanding: return "Understanding how the world works"
        case .curious: return "Exercising my brain daily"
        }
    }

    public var assetName: String {
        switch self {
        case .problemSolving: return "KojiNUXInterestRubixCube"
        case .coding: return "KojiNUXInterestComputer"
        case .dataAI: return "KojiNUXInterestTools"
        case .mathFoundations: return "KojiNUXInterestPencil"
        case .scienceUnderstanding: return "KojiNUXInterestEarth"
        case .curious: return "KojiNUXInterestLooking"
        }
    }
}

public enum NuxTopic: String, Codable, CaseIterable, Identifiable, Sendable {
    case math = "topic-math"
    case dataScience = "topic-data-science-analysis"
    case computerScience = "topic-computer-science"
    case science = "topic-science"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .math: return "Math"
        case .dataScience: return "Data & AI"
        case .computerScience: return "Computer Science & Programming"
        case .science: return "Science"
        }
    }

    public var assetName: String {
        "KojiNUX_Topic_\(rawValue)"
    }

    public var colorScheme: BrilliantColorScheme {
        switch self {
        case .math: return .blue
        case .dataScience: return .purple
        case .computerScience: return .green
        case .science: return .orange
        }
    }
}

public enum NuxComfortLevel: String, Codable, CaseIterable, Identifiable, Sendable {
    case arithmetic = "arithmetic"
    case basicAlgebra = "basic-algebra"
    case algebra = "algebra"
    case calculus = "calculus"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .arithmetic: return "Arithmetic & Percentages"
        case .basicAlgebra: return "Pre-Algebra & Equations"
        case .algebra: return "Functions, Algebra & Geometry"
        case .calculus: return "Calculus & Higher Math"
        }
    }

    public var assetName: String {
        "KojiNUX_Math_\(rawValue)"
    }
}

public enum NuxDailyGoal: Int, Codable, CaseIterable, Identifiable, Sendable {
    case five = 5
    case ten = 10
    case fifteen = 15
    case twenty = 20

    public var id: Int { rawValue }

    public var title: String { "\(rawValue) min / day" }

    public var subtitle: String {
        switch self {
        case .five: return "Casual"
        case .ten: return "Regular"
        case .fifteen: return "Serious"
        case .twenty: return "Intense"
        }
    }

    public var assetName: String { "KojiNUX_DailyGoal_Clock-\(rawValue)" }
}

public enum NuxHabitTime: String, Codable, CaseIterable, Identifiable, Sendable {
    case morning = "Morning"
    case quickBreak = "QuickBreak"
    case nightlyRitual = "NightlyRitual"
    case anotherTime = "AnotherTime"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .morning: return "With my morning coffee"
        case .quickBreak: return "During a quick break"
        case .nightlyRitual: return "As my nightly unwind"
        case .anotherTime: return "At another time"
        }
    }

    public var assetName: String { "KojiNUX_HabitTime_\(rawValue)" }

    public var defaultHour: Int {
        switch self {
        case .morning: return 8
        case .quickBreak: return 13
        case .nightlyRitual: return 20
        case .anotherTime: return 18
        }
    }
}

public struct NuxUserChoices: Codable, Equatable, Sendable {
    public var persona: NuxPersona?
    public var interests: [NuxInterest] = []
    public var topic: NuxTopic = .math
    public var comfortLevel: NuxComfortLevel = .basicAlgebra
    public var dailyGoalMinutes: NuxDailyGoal = .ten
    public var habitTime: NuxHabitTime = .morning
    public var recommendedLearningPathSlug: String = "foundational-math"
    public var notificationsEnabled: Bool = false

    public init() {}
}

// MARK: - User & Account Models
// Port of SettingsUser & MeQuery response (brilliant-app-swift5.txt & brilliant-apis.txt)
public struct BrilliantUser: Codable, Equatable, Sendable {
    public var id: String
    public var username: String
    public var firstName: String
    public var lastName: String
    public var email: String
    public var age: Int
    public var avatarColorScheme: BrilliantColorScheme
    public var isPremium: Bool
    public var isProvisional: Bool
    public var isStaff: Bool
    public var enableSoundEffects: Bool
    public var enableHaptics: Bool
    public var hasUnlockedLeagues: Bool
    public var xpNeededToJoinLeagues: Int
    public var welcomeToLeaguesDismissed: Bool
    public var totalXP: Int

    public var displayName: String {
        let full = [firstName, lastName].filter { !$0.isEmpty }.joined(separator: " ")
        return full.isEmpty ? (username.isEmpty ? "Mèo Con" : username) : full
    }

    public var initials: String {
        let f = firstName.first.map(String.init) ?? ""
        let l = lastName.first.map(String.init) ?? ""
        let combined = (f + l).uppercased()
        return combined.isEmpty ? String(displayName.prefix(1)).uppercased() : combined
    }
}

public struct NotificationPreferences: Codable, Equatable, Sendable {
    public var streakReminderEnabled: Bool = true
    public var streakAlertEnabled: Bool = true
    public var leaguesUpdatesEnabled: Bool = true
    public var leaguesAlertsEnabled: Bool = true
    public var weeklyUpdatesEnabled: Bool = true
    public var reminderHour: Int = 19
    public var reminderMinute: Int = 0
}

// MARK: - Streaks & Content Metering
// Port of StreakStats / ContentMetering keys (0x101559200..0x101559300, 0x10155ee30..0x10155ef70)
public struct StreakDay: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let shortLabel: String
    public var completed: Bool
    public var isFreezeUsed: Bool
    public var isToday: Bool
}

public struct StreakStats: Codable, Equatable, Sendable {
    public var currentStreakLength: Int
    public var longestStreakDays: Int
    public var historicLongestStreakDays: Int
    public var canIncreaseStreak: Bool
    public var canShowStreakAnimation: Bool
    public var numAvailableStreakCharges: Int
    public var maxNumStreakCharges: Int
    public var streakGoalLength: Int
    public var problemsAttemptedToday: Int
    public var problemsRequiredToday: Int
    public var streakChargeEndstateDisplay: Bool
    public var recentDays: [StreakDay]
    public var lastLessonDay: String?
    public var lastRolloverDay: String?

    public init(
        currentStreakLength: Int,
        longestStreakDays: Int,
        historicLongestStreakDays: Int,
        canIncreaseStreak: Bool,
        canShowStreakAnimation: Bool,
        numAvailableStreakCharges: Int,
        maxNumStreakCharges: Int,
        streakGoalLength: Int,
        problemsAttemptedToday: Int,
        problemsRequiredToday: Int,
        streakChargeEndstateDisplay: Bool,
        recentDays: [StreakDay],
        lastLessonDay: String? = nil,
        lastRolloverDay: String? = nil
    ) {
        self.currentStreakLength = currentStreakLength
        self.longestStreakDays = longestStreakDays
        self.historicLongestStreakDays = historicLongestStreakDays
        self.canIncreaseStreak = canIncreaseStreak
        self.canShowStreakAnimation = canShowStreakAnimation
        self.numAvailableStreakCharges = numAvailableStreakCharges
        self.maxNumStreakCharges = maxNumStreakCharges
        self.streakGoalLength = streakGoalLength
        self.problemsAttemptedToday = problemsAttemptedToday
        self.problemsRequiredToday = problemsRequiredToday
        self.streakChargeEndstateDisplay = streakChargeEndstateDisplay
        self.recentDays = recentDays
        self.lastLessonDay = lastLessonDay
        self.lastRolloverDay = lastRolloverDay
    }
}

public struct ContentMeteringState: Codable, Equatable, Sendable {
    public var quota: Int
    public var quotaRemaining: Int
    public var quotaResetsAt: Date?

    public var isExhausted: Bool {
        quota > 0 && quotaRemaining <= 0
    }
}

// MARK: - Courses, Learning Paths & ICP Gameboard
// Port of LearningPathInfo, CourseBrief, GameICP, ICPLessonNode
public struct InteractiveQuestionOption: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let text: String
    public let isCorrect: Bool
}

public struct InteractiveLessonStep: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let prompt: String
    public let visualDiagramText: String?
    public let hint: String
    public let explanation: String
    public let options: [InteractiveQuestionOption]
}

public enum ICPNodeState: String, Codable, Equatable, Sendable {
    case completed
    case current
    case available
    case meterLocked
    case premiumLocked
}

public enum ICPNodeType: String, Codable, Equatable, Sendable {
    case lesson
    case practice
    case checkpoint
}

public struct ICPLessonNode: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let slug: String
    public let title: String
    public let subtitle: String
    public let type: ICPNodeType
    public let state: ICPNodeState
    public let isPremiumOnly: Bool
    public let xpReward: Int
    public let horizontalOffset: Double // -1.0 .. 1.0 serpentine curve on GameBoard
    public let interactiveSteps: [InteractiveLessonStep]
}

public struct ICPChapter: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let number: Int
    public let slug: String
    public let title: String
    public let description: String
    public var nodes: [ICPLessonNode]

    public var completedCount: Int {
        nodes.filter { $0.state == .completed }.count
    }

    public var progress: Double {
        guard !nodes.isEmpty else { return 0 }
        return Double(completedCount) / Double(nodes.count)
    }
}

public struct CourseSummary: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let slug: String
    public let title: String
    public let subtitle: String
    public let category: String
    public let difficultyAndCategoryName: String
    public let colorScheme: BrilliantColorScheme
    public let imageName: String
    public var percentComplete: Double
    public let courseLengthDescription: String
    public let isPremium: Bool
    public let isNew: Bool
    public let isPopular: Bool
    public let isFeatured: Bool
    public let isElective: Bool
    public var chapters: [ICPChapter]

    public var isInProgress: Bool { percentComplete > 0 && percentComplete < 1.0 }
    public var isCompleted: Bool { percentComplete >= 1.0 }
    public var firstIncompleteNode: ICPLessonNode? {
        for ch in chapters {
            if let current = ch.nodes.first(where: { $0.state == .current || $0.state == .available }) {
                return current
            }
        }
        return chapters.first?.nodes.first
    }
}

public struct LearningPath: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let slug: String
    public let title: String
    public let subtitle: String
    public let description: String
    public let colorScheme: BrilliantColorScheme
    public let iconName: String
    public let courseSlugs: [String]
    public var isEnrolled: Bool
}

// MARK: - Lesson Endstate Steps
// Port of Brilliant.EndstateScreen (__swift5_types)
public enum EndstateScreen: String, Codable, CaseIterable, Identifiable, Sendable {
    case lessonComplete
    case gamefeelStreak
    case gamefeelLeague
    case streakCharge
    case streakGoal
    case dailyHabit
    case pushOptIn
    case appStoreReview
    case chapterCelebration
    case premiumNudgeVideoAd
    case premiumNudgeMetering
    case premiumNudgeComparison

    public var id: String { rawValue }
}

public struct CompletedLessonResult: Equatable, Sendable {
    public let courseSlug: String
    public let courseTitle: String
    public let chapterSlug: String
    public let lessonSlug: String
    public let lessonTitle: String
    public let earnedXP: Int
    public let accuracyPercent: Int
    public let durationSeconds: Int
    public let newStreakLength: Int
    public let leagueRankBefore: Int
    public let leagueRankAfter: Int
    public let unlockedStreakCharge: Bool
    public let completedChapter: Bool
    public let isFirstLessonInNUX: Bool
}

// MARK: - Leagues / Leaderboard Models
// Port of Leagues, LeaguesActive, LeaguesPlayer (__swift5_types & 0x101559030)
public enum LeagueTier: String, Codable, CaseIterable, Sendable {
    case bronze = "Bronze"
    case silver = "Silver"
    case gold = "Gold"
    case sapphire = "Sapphire"
    case ruby = "Ruby"
    case emerald = "Emerald"
    case diamond = "Diamond"
    case obsidian = "Obsidian"
    case pearl = "Pearl"

    public var accentColor: BrilliantColorScheme {
        switch self {
        case .bronze: return .orange
        case .silver: return .gray
        case .gold: return .yellow
        case .sapphire: return .blue
        case .ruby: return .red
        case .emerald: return .green
        case .diamond, .obsidian, .pearl: return .purple
        }
    }
}

public struct LeagueCompetitor: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public var rank: Int
    public let displayName: String
    public var weeklyXP: Int
    public let avatarColorScheme: BrilliantColorScheme
    public let isCurrentUser: Bool
    public let streakDays: Int
}

public struct LeagueWeekSummary: Codable, Equatable, Sendable {
    public var tier: LeagueTier
    public var cohortName: String
    public var daysRemaining: Int
    public var hoursRemaining: Int
    public var promotionCutoffRank: Int
    public var demotionStartRank: Int
    public var competitors: [LeagueCompetitor]
}

// MARK: - StoreKit Paywall Catalog
// Evidence: extracted/Payload/Brilliant.app/Brilliant: Learn interactively.storekit
public struct BrilliantSubscriptionProduct: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let displayName: String
    public let subtitle: String
    public let priceDisplay: String
    public let monthlyEquivalentDisplay: String
    public let billingPeriodLabel: String
    public let discountBadge: String?
    public let trialDescription: String?
    public let isAnnual: Bool
}

// MARK: - Natural Sciences Brain-Training Models
// Port of Brilliant NaturalSciences domain adaptation (iOS 16.0+ / Swift 5.0)
public enum NaturalScienceSubject: String, Codable, CaseIterable, Identifiable, Sendable {
    case math = "Toán học"
    case physics = "Vật lý"
    case chemistry = "Hoá học"
    case biology = "Sinh học"

    public var id: String { rawValue }

    public var shortName: String {
        switch self {
        case .math: return "Toán"
        case .physics: return "Lý"
        case .chemistry: return "Hoá"
        case .biology: return "Sinh"
        }
    }

    public var title: String {
        rawValue
    }

    public var tagline: String {
        switch self {
        case .math: return "Số học, hình học & tư duy logic sắc bén"
        case .physics: return "Lực, chuyển động, ánh sáng & điện năng"
        case .chemistry: return "Nguyên tử, phân tử & phản ứng kỳ thú"
        case .biology: return "Tế bào, di truyền & thế giới tự nhiên"
        }
    }

    public var systemIcon: String {
        switch self {
        case .math: return "x.squareroot"
        case .physics: return "atom"
        case .chemistry: return "flask.fill"
        case .biology: return "leaf.fill"
        }
    }

    public var colorScheme: BrilliantColorScheme {
        switch self {
        case .math: return .pink
        case .physics: return .blue
        case .chemistry: return .orange
        case .biology: return .green
        }
    }

    public var accentHex: String {
        switch self {
        case .math: return "#E66C95"
        case .physics: return "#5B9BD5"
        case .chemistry: return "#F09B45"
        case .biology: return "#5EB582"
        }
    }
}

public struct SubjectPracticeStats: Codable, Equatable, Sendable {
    public var correctCount: Int
    public var totalAnswered: Int

    public init(correctCount: Int = 0, totalAnswered: Int = 0) {
        self.correctCount = correctCount
        self.totalAnswered = totalAnswered
    }

    public var accuracyPercent: Int {
        guard totalAnswered > 0 else { return 0 }
        return Int((Double(correctCount) / Double(totalAnswered) * 100.0).rounded())
    }
}

public extension CourseSummary {
    var naturalSubject: NaturalScienceSubject {
        let cat = category.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        let sl = slug.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)

        if cat.contains("vat ly") || sl.contains("vat-ly") || sl.contains("physics") {
            return .physics
        }
        if cat.contains("hoa hoc") || sl.contains("hoa-hoc") || sl.contains("chemistry") {
            return .chemistry
        }
        if cat.contains("sinh hoc") || sl.contains("sinh-hoc") || sl.contains("biology") {
            return .biology
        }
        return .math
    }
}

