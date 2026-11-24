import AVFoundation
import CoreHaptics
import UIKit

// MARK: - Sound Engine
// Port of Sounds.swift & SoundClient.swift (0x10155e540)
// Evidence: 39 bundled .m4a files in Sources/Resources/Media/
public enum Sounds {
    public enum Event: String, CaseIterable, Sendable {
        case missedScore = "3xMaCge4dG-missed_score-230705"
        case hint = "4uTDcn51Ad-hint-230705"
        case lightweightChoice = "7QwpW6bIhD-lightweight_choice-230705"
        case continueStep = "IWuPt7S2CI-continue-230712"
        case toggleOn = "NJ1XV5XWXu-toggle-on-230705"
        case toggleOff = "kyce3o98yR-toggle-off-230705"
        case continueTrimmed = "continue-trimmed"
        case courseComplete = "course-complete_v1_071224"
        case dragReleased = "gypPsJQcV8-drag_released-230705"
        case dragStarted = "myshwvLNSl-drag_started-230705"
        case startLesson = "onb11TYnF2-start-lesson-230705"
        case skipStep = "vFpSytyvIj-skip-230705"
        case lessonPassed = "lesson-passed"
        case lessonPassedShorter = "lesson-passed_shorter_v2_070124"
        case lessonPassedModern = "x3423bYXDc-lesson-passed-230713"
        case gainScoreSmall = "xClG7Tyd4F-gain-score-small-230705"
        case leaguesDropdown = "leagues-dropdown_v1_071124"
        case leaguesPlacementLong = "leagues-placement-long_v1_071124"
        case leaguesPlacementMedium = "leagues-placement-medium_v1_071124"
        case leaguesPlacementShort = "leagues-placement-short_v1_071124"
        case leaguesPlacementSingle = "leagues-placement-single_v1_071124"
        case leaguesPlacementTop3 = "leagues-placement-top3_v1_071124"
        case leaguesUnlockedComplete = "leagues-unlocked-complete_v1_071124"
        case leaguesUnlockedPartOne = "leagues-unlocked-partone_v1_071124"
        case leaguesUnlockedPartTwo = "leagues-unlocked-parttwo_v1_071124"
        case welcomeToLeaguesEarnXp = "welcome-to-leagues-earn-xp-to-get-ahead_v1_071124"
        case welcomeToLeaguesLevelUp = "welcome-to-leagues-level-up-each-week_v1_071124"
        case welcomeToLeagues = "welcome_to_leagues_v1_071124"
        case streakCelebration = "streak-celebration_v3_071124"
        case streakCharge = "streak-charge_v3_071124"
        case streakInlesson = "streak-inlesson-v3-medium_071124"
        case whatIsAStreakDropdown = "what-is-a-streak-dropdown_v1_071124"
        case xpTally1 = "xp-tally-1_v2a_070224"
        case xpTally2 = "xp-tally-2_v2a_070224"
        case xpTally3 = "xp-tally-3_v2a_070224"
        case xpTally4 = "xp-tally-4_v2a_070224"
        case xpTally5 = "xp-tally-5_v2a_070224"
        case xpTallyFinal = "xp-tally-final_v2a_070224"
        case xpTallyLifetime = "xp-tally-lifetime_v2_070124"

        public func resourceURL(in bundle: Bundle = .main) -> URL? {
            bundle.url(forResource: rawValue, withExtension: "m4a")
                ?? bundle.url(forResource: rawValue, withExtension: "m4a", subdirectory: "Media")
        }
    }
}

public final class SoundEngine {
    public static let shared = SoundEngine()
    private var players: [Sounds.Event: AVAudioPlayer] = [:]
    private let queue = DispatchQueue(label: "com.rebuild.brilliant.soundengine", qos: .userInitiated)

    private init() {}

    public func preload(_ events: [Sounds.Event] = [.continueTrimmed, .gainScoreSmall, .startLesson, .lessonPassedModern]) {
        queue.async { [weak self] in
            for event in events {
                _ = self?.player(for: event)
            }
        }
    }

    public func play(_ event: Sounds.Event) {
        guard UserDefaultsClient.shared.enableSoundEffects else { return }
        queue.async { [weak self] in
            guard let player = self?.player(for: event) else { return }
            player.currentTime = 0
            player.play()
        }
    }

    private func player(for event: Sounds.Event) -> AVAudioPlayer? {
        if let cached = players[event] {
            return cached
        }
        guard let url = event.resourceURL(in: .main),
              let player = try? AVAudioPlayer(contentsOf: url) else {
            return nil
        }
        player.prepareToPlay()
        players[event] = player
        return player
    }
}

// MARK: - Haptic Client
// Port of Haptics.swift (0x1002258d4) & HapticClient.swift (0x10155d5d0)
public enum HapticEvent: String, CaseIterable, Sendable {
    case systemImpactLight
    case genericButtonTapped
    case tabControlButton
    case tabControlToggle
    case gameboardICPScroll = "gameboardICP_scroll"
    case gameboardICPBlorbArrives = "gameboardICP_blorbArrives"
    case gameboardICPBlorbMoves = "gameboardICP_blorbMoves"
    case gameboardICPBlorbIdle = "gameboardICP_blorbIdle"
    case gameboardICPLineAnimation = "gameboardICP_lineAnimation"
    case gameboardICPBlorbStartLesson = "gameboardICP_blorbStartLesson"
    case gameICPUnitComplete1 = "gameICPUnitComplete_1_2"
    case gameICPUnitComplete2 = "gameICPUnitComplete_2_2"
    case streakCalendarDayOne
    case streakCalendarMilestone
    case lessonSuccess
    case lessonError
}

public final class HapticClient {
    public static let shared = HapticClient()
    private var engine: CHHapticEngine?

    private init() {}

    public func startup() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        if engine == nil {
            engine = try? CHHapticEngine()
            engine?.isAutoShutdownEnabled = true
        }
        try? engine?.start()
    }

    public func play(_ event: HapticEvent) {
        guard UserDefaultsClient.shared.enableHaptics else { return }
        DispatchQueue.main.async {
            switch event {
            case .systemImpactLight, .tabControlButton, .gameboardICPScroll, .gameboardICPBlorbIdle:
                let gen = UIImpactFeedbackGenerator(style: .light)
                gen.impactOccurred()
            case .genericButtonTapped, .tabControlToggle, .gameboardICPBlorbMoves, .gameboardICPLineAnimation:
                let gen = UIImpactFeedbackGenerator(style: .medium)
                gen.impactOccurred()
            case .gameboardICPBlorbStartLesson, .gameboardICPBlorbArrives, .streakCalendarDayOne:
                let gen = UIImpactFeedbackGenerator(style: .rigid)
                gen.impactOccurred()
            case .gameICPUnitComplete1, .gameICPUnitComplete2, .streakCalendarMilestone, .lessonSuccess:
                let gen = UINotificationFeedbackGenerator()
                gen.notificationOccurred(.success)
            case .lessonError:
                let gen = UINotificationFeedbackGenerator()
                gen.notificationOccurred(.warning)
            }
        }
    }
}
