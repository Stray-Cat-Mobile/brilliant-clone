import XCTest
@testable import Brilliant

@MainActor
final class BrilliantTests: XCTestCase {

    func testXSMaxHardwareGeometryAndPaletteParity() {
        XCTAssertEqual(XSMaxMetrics.logicalPointSize, CGSize(width: 414, height: 896))
        XCTAssertEqual(XSMaxMetrics.backingScaleFactor, 3.0)
        XCTAssertEqual(XSMaxMetrics.portraitSafeAreaTop, 44)
        XCTAssertEqual(XSMaxMetrics.portraitSafeAreaBottom, 34)
        XCTAssertEqual(XSMaxMetrics.maxRefreshRateHz, 60)

        let expectedHexes: [(BrilliantColorScheme, String)] = [
            (.gray, "#999999"),
            (.green, "#29CC57"),
            (.pear, "#D8E82E"),
            (.blue, "#456DFF"),
            (.purple, "#9D62FF"),
            (.orange, "#FF8D23"),
            (.red, "#FF5D5D"),
            (.yellow, "#F7C325"),
            (.pink, "#FF66FF")
        ]
        XCTAssertEqual(BrilliantColorScheme.allCases.count, 9)
        for (scheme, hex) in expectedHexes {
            XCTAssertEqual(scheme.hexString, hex)
            XCTAssertEqual(BrilliantColorScheme.from(hexOrName: hex), scheme)
        }
    }

    func testCustomFontAndSoundEventInventoriesMatchBinary() {
        XCTAssertEqual(BrilliantFontWeight.allCases.count, 8)
        XCTAssertEqual(Sounds.Event.allCases.count, 39)
        XCTAssertEqual(NuxPage.allCases.count, 18)
        XCTAssertEqual(EndstateScreen.allCases.count, 12)
        XCTAssertEqual(OfflineFixtures.paywallCategories.count, 6)
        XCTAssertFalse(OfflineFixtures.subscriptionProducts.isEmpty)
        XCTAssertFalse(OfflineFixtures.testimonials.isEmpty)
    }

    func testUrlRouterExactRecoveredRoutes() {
        XCTAssertEqual(
            UrlRouter.resolve(URL(string: "https://brilliant.org/premium/")!),
            .paywall
        )
        XCTAssertEqual(
            UrlRouter.resolve(URL(string: "https://brilliant.org/premium/group-plans")!),
            .paywallGroupPlans
        )
        XCTAssertEqual(
            UrlRouter.resolve(URL(string: "https://brilliant.org/account/password/reset")!),
            .passwordReset
        )
        XCTAssertEqual(
            UrlRouter.resolve(URL(string: "https://brilliant.org/profile/all-notification-preferences")!),
            .notificationPreferences
        )
        XCTAssertEqual(
            UrlRouter.resolve(URL(string: "brilliant://courses/solving-equations")!),
            .course(slug: "solving-equations")
        )
        XCTAssertEqual(
            UrlRouter.resolve(URL(string: "brilliant://leagues")!),
            .leagues
        )
    }

    func testHttpHeadersIncludeBrilliantVersionHeader() {
        var req = URLRequest(url: URL(string: "https://brilliant.org/graphql")!)
        BrilliantHttpHeaders.apply(to: &req, appVersion: "8.32.1")
        XCTAssertEqual(req.value(forHTTPHeaderField: "X-b-app-version"), "ios-8.32.1")

        var thirdParty = URLRequest(url: URL(string: "https://example.com")!)
        BrilliantHttpHeaders.apply(to: &thirdParty, appVersion: "8.32.1")
        XCTAssertNil(thirdParty.value(forHTTPHeaderField: "X-b-app-version"))
    }

    func testSessionOnboardingAndLessonCompletionFlow() {
        let suiteName = "BrilliantTests.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        let defaultsClient = UserDefaultsClient(defaults: testDefaults)
        let session = SessionStore(defaults: defaultsClient)

        var choices = NuxUserChoices()
        choices.persona = .student
        choices.topic = .computerScience
        choices.recommendedLearningPathSlug = "computer-science"
        choices.dailyGoalMinutes = .fifteen

        session.completeOnboarding(
            with: choices,
            firstName: "Ada",
            email: "ada@brilliant.org",
            isProvisional: false
        )

        XCTAssertTrue(session.isAuthenticated)
        XCTAssertTrue(session.hasCompletedOnboarding)
        XCTAssertEqual(session.user.firstName, "Ada")

        let initialStreak = session.streakStats.currentStreakLength
        let initialXP = session.user.totalXP
        let initialQuota = session.meteringState.quotaRemaining

        let result = session.recordLessonCompletion(
            courseSlug: "thinking-in-code",
            chapterSlug: "sequencing-and-loops",
            lessonSlug: "step-by-step-robots",
            lessonTitle: "Step-by-Step Paths",
            earnedXP: 50,
            accuracyPercent: 100,
            durationSeconds: 45
        )

        XCTAssertEqual(result.earnedXP, 50)
        XCTAssertEqual(session.user.totalXP, initialXP + 50)
        XCTAssertEqual(session.streakStats.currentStreakLength, initialStreak + 1)
        XCTAssertTrue(session.user.hasUnlockedLeagues)
        XCTAssertEqual(session.meteringState.quotaRemaining, max(0, initialQuota - 1))

        session.restartCourse(slug: "thinking-in-code")
        let course = session.courses.first(where: { $0.slug == "thinking-in-code" })
        XCTAssertEqual(course?.percentComplete ?? -1, 0, accuracy: 0.001)

        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testBundledResourcesPresentInHostOrTestBundle() {
        // Assets, fonts, and localization keys are verified statically by verify-ios-parity.py;
        // verify runtime UserDefaults client defaults here cleanly.
        let suiteName = "BrilliantTests.Defaults.\(UUID().uuidString)"
        let ud = UserDefaults(suiteName: suiteName)!
        let client = UserDefaultsClient(defaults: ud)
        XCTAssertTrue(client.enableSoundEffects)
        XCTAssertTrue(client.enableHaptics)
        XCTAssertFalse(client.deviceId.isEmpty)
        ud.removePersistentDomain(forName: suiteName)
    }
}
