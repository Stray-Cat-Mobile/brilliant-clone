import SwiftUI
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

    func testSakuraThemeAndCatMoodTokens() {
        let sakuraPalette: [Color] = [
            SakuraTheme.sakuraPink,
            SakuraTheme.sakuraDeep,
            SakuraTheme.sakuraBlush,
            SakuraTheme.creamBackground,
            SakuraTheme.catCaramel,
            SakuraTheme.catCocoa,
            SakuraTheme.matchaSage,
            SakuraTheme.skyPhysics,
            SakuraTheme.amberChemistry,
            SakuraTheme.roseMath,
            SakuraTheme.warmBorder
        ]
        XCTAssertEqual(sakuraPalette.count, 11)

        // Verify expected RGB conversion for key SakuraTheme colors
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        XCTAssertTrue(UIColor(SakuraTheme.sakuraPink).getRed(&r, green: &g, blue: &b, alpha: &a))
        XCTAssertEqual(r, 244.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(g, 143.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(b, 177.0 / 255.0, accuracy: 0.01)

        XCTAssertTrue(UIColor(SakuraTheme.creamBackground).getRed(&r, green: &g, blue: &b, alpha: &a))
        XCTAssertEqual(r, 255.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(g, 249.0 / 255.0, accuracy: 0.01)
        XCTAssertEqual(b, 245.0 / 255.0, accuracy: 0.01)

        // Verify adaptive BrilliantColors & gradients compile cleanly
        _ = SakuraTheme.sakuraHeroGradient
        _ = SakuraTheme.softCardGradient
        _ = BrilliantColors.sakuraAccent
        _ = BrilliantColors.tabBarBackgroundUI
        _ = BrilliantColors.tabBarTintUI
        _ = BrilliantColors.tabBarUnselectedUI

        let moods: [CatMood] = [.happy, .cheering, .thinking, .oops, .sleepy]
        XCTAssertEqual(moods.count, 5)
    }

    func testNaturalScienceSubjectsAndSeededCourses() {
        let subjects = NaturalScienceSubject.allCases
        XCTAssertEqual(subjects, [.math, .physics, .chemistry, .biology])
        XCTAssertEqual(subjects.map(\.shortName), ["Toán", "Lý", "Hoá", "Sinh"])
        XCTAssertEqual(subjects.map(\.title), ["Toán học", "Vật lý", "Hoá học", "Sinh học"])

        for subject in subjects {
            XCTAssertFalse(subject.tagline.isEmpty)
            XCTAssertFalse(subject.systemIcon.isEmpty)
            XCTAssertNotEqual(subject.systemIcon, "cat.fill")
            XCTAssertTrue(subject.accentHex.hasPrefix("#"))
        }

        let courses = OfflineFixtures.makeSeededCourses()
        XCTAssertEqual(courses.count, 8)

        // All 4 subjects are covered with 2 courses each
        for subject in subjects {
            let matching = courses.filter { $0.naturalSubject == subject }
            XCTAssertEqual(matching.count, 2, "Expected 2 seeded courses for \(subject.title)")
        }

        // Verify every course, node, and step is free & valid
        for course in courses {
            XCTAssertFalse(course.isPremium, "Course \(course.slug) should be free (isPremium == false)")
            XCTAssertFalse(course.chapters.isEmpty)

            for chapter in course.chapters {
                XCTAssertFalse(chapter.nodes.isEmpty)
                for node in chapter.nodes {
                    XCTAssertFalse(node.isPremiumOnly, "Node \(node.slug) should not be premium-locked")
                    XCTAssertFalse(node.interactiveSteps.isEmpty, "Node \(node.slug) must have steps")

                    for step in node.interactiveSteps {
                        XCTAssertFalse(step.title.isEmpty)
                        XCTAssertFalse(step.prompt.isEmpty)
                        XCTAssertFalse(step.hint.isEmpty)
                        XCTAssertFalse(step.explanation.isEmpty)
                        XCTAssertEqual(step.options.count, 4, "Step \(step.id) should have 4 options")
                        XCTAssertGreaterThanOrEqual(
                            step.options.filter(\.isCorrect).count,
                            1,
                            "Step \(step.id) must have at least 1 correct answer"
                        )
                    }
                }
            }
        }
    }

    func testCustomFontAndSoundEventInventoriesMatchBinary() {
        XCTAssertEqual(BrilliantFontWeight.allCases.count, 8)
        XCTAssertEqual(Sounds.Event.allCases.count, 27)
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
            UrlRouter.resolve(URL(string: "brilliant://courses/toan-tu-duy-nhanh")!),
            .course(slug: "toan-tu-duy-nhanh")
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

    func testSessionQuickBrainMixStatsComboAndResetFlow() {
        let suiteName = "BrilliantTests.QuickMix.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        let defaultsClient = UserDefaultsClient(defaults: testDefaults)
        let session = SessionStore(defaults: defaultsClient)

        // Default Vietnamese instant-entry state
        XCTAssertTrue(session.isAuthenticated)
        XCTAssertTrue(session.hasCompletedOnboarding)
        XCTAssertEqual(session.user.displayName, "Mèo Con")
        XCTAssertTrue(session.user.isPremium)
        XCTAssertEqual(session.meteringState.quota, 0)
        XCTAssertEqual(session.streakStats.recentDays.map(\.shortLabel), ["T2", "T3", "T4", "T5", "T6", "T7", "CN"])

        // Quick Brain Mix generation across all 4 subjects
        let mix = session.makeQuickBrainMixCourse()
        XCTAssertEqual(mix.course.slug, "quick-brain-mix")
        XCTAssertFalse(mix.course.isPremium)
        XCTAssertFalse(mix.node.isPremiumOnly)
        XCTAssertEqual(mix.node.interactiveSteps.count, 6)

        let mixTitles = mix.node.interactiveSteps.map(\.title)
        for subject in NaturalScienceSubject.allCases {
            XCTAssertTrue(
                mixTitles.contains(where: { $0.hasPrefix("[\(subject.shortName)]") }),
                "Quick brain mix should include a question from \(subject.shortName)"
            )
        }
        for step in mix.node.interactiveSteps {
            XCTAssertGreaterThanOrEqual(step.options.filter(\.isCorrect).count, 1)
        }

        // Subject stats tracking
        session.recordSubjectAnswer(subject: .physics, isCorrect: true)
        session.recordSubjectAnswer(subject: .physics, isCorrect: true)
        session.recordSubjectAnswer(subject: .physics, isCorrect: false)
        let physicsStats = session.subjectStats[NaturalScienceSubject.physics.rawValue]
        XCTAssertEqual(physicsStats, SubjectPracticeStats(correctCount: 2, totalAnswered: 3))
        XCTAssertEqual(physicsStats?.accuracyPercent, 67)

        session.recordSubjectAnswer(subject: .math, isCorrect: true)
        XCTAssertEqual(session.subjectStats[NaturalScienceSubject.math.rawValue]?.accuracyPercent, 100)

        // Best combo tracking (monotonic max)
        session.updateBestCombo(4)
        XCTAssertEqual(session.bestCombo, 4)
        session.updateBestCombo(2)
        XCTAssertEqual(session.bestCombo, 4)
        session.updateBestCombo(6)
        XCTAssertEqual(session.bestCombo, 6)

        // Learner name update (trims whitespace, ignores blank)
        session.updateLearnerName("  Mèo Mướp  ")
        XCTAssertEqual(session.user.firstName, "Mèo Mướp")
        XCTAssertEqual(session.user.displayName, "Mèo Mướp")
        session.updateLearnerName("   ")
        XCTAssertEqual(session.user.displayName, "Mèo Mướp")

        // Lesson completion & course progress
        let initialStreak = session.streakStats.currentStreakLength
        let initialXP = session.user.totalXP
        let result = session.recordLessonCompletion(
            courseSlug: "toan-tu-duy-nhanh",
            chapterSlug: "logic-so-hoc",
            lessonSlug: "can-bang-an-so",
            lessonTitle: "Cân bằng ẩn số",
            earnedXP: 40,
            accuracyPercent: 100,
            durationSeconds: 35
        )
        XCTAssertEqual(result.earnedXP, 40)
        XCTAssertEqual(session.user.totalXP, initialXP + 40)
        XCTAssertEqual(session.streakStats.currentStreakLength, initialStreak + 1)

        let updatedCourse = session.courses.first(where: { $0.slug == "toan-tu-duy-nhanh" })
        XCTAssertGreaterThan(updatedCourse?.percentComplete ?? 0, 0)
        XCTAssertEqual(updatedCourse?.chapters.first?.nodes[0].state, .completed)
        XCTAssertEqual(updatedCourse?.chapters.first?.nodes[1].state, .current)

        session.restartCourse(slug: "toan-tu-duy-nhanh")
        let restartedCourse = session.courses.first(where: { $0.slug == "toan-tu-duy-nhanh" })
        XCTAssertEqual(restartedCourse?.percentComplete ?? -1, 0, accuracy: 0.001)

        // Reset all progress
        session.resetAllProgress()
        XCTAssertTrue(session.isAuthenticated)
        XCTAssertTrue(session.hasCompletedOnboarding)
        XCTAssertEqual(session.user.totalXP, 0)
        XCTAssertEqual(session.user.displayName, "Mèo Con")
        XCTAssertEqual(session.completedLessonsCount, 0)
        XCTAssertEqual(session.bestCombo, 0)
        XCTAssertTrue(session.subjectStats.isEmpty)
        XCTAssertEqual(session.streakStats.currentStreakLength, 0)

        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testSessionOnboardingFlow() {
        let suiteName = "BrilliantTests.Onboarding.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        let defaultsClient = UserDefaultsClient(defaults: testDefaults)
        let session = SessionStore(defaults: defaultsClient)

        var choices = NuxUserChoices()
        choices.persona = .student
        choices.topic = .science
        choices.recommendedLearningPathSlug = "vat-ly"
        choices.dailyGoalMinutes = .ten

        session.completeOnboarding(
            with: choices,
            firstName: "Bông",
            email: "",
            isProvisional: false
        )

        XCTAssertTrue(session.isAuthenticated)
        XCTAssertTrue(session.hasCompletedOnboarding)
        XCTAssertEqual(session.user.firstName, "Bông")
        XCTAssertEqual(session.user.email, "meocon@sakura.brain")
        XCTAssertTrue(session.learningPaths.first(where: { $0.slug == "vat-ly" })?.isEnrolled ?? false)

        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testBundledResourcesPresentInHostOrTestBundle() {
        let suiteName = "BrilliantTests.Defaults.\(UUID().uuidString)"
        let ud = UserDefaults(suiteName: suiteName)!
        let client = UserDefaultsClient(defaults: ud)
        XCTAssertTrue(client.enableSoundEffects)
        XCTAssertTrue(client.enableHaptics)
        XCTAssertFalse(client.deviceId.isEmpty)

        let plistURL = Bundle.main.url(forResource: "Brilliant-URL", withExtension: "plist")
        XCTAssertNotNil(plistURL)
        if let plistURL, let dict = NSDictionary(contentsOf: plistURL) as? [String: Any] {
            XCTAssertNil(dict["gemini_api_key"])
        }
        XCTAssertNotNil(Sounds.Event.startLesson.resourceURL(in: .main))
        ud.removePersistentDomain(forName: suiteName)
    }

    func testMongoSyncConfigAndMergeEngine() {
        let invalid = MongoSyncConfig(serverURLString: "ftp://invalid", apiKey: "", syncUserId: "u1")
        XCTAssertFalse(invalid.isConfigured)

        let valid = MongoSyncConfig(serverURLString: " https://sync.sakuraneko.dev/ ", apiKey: "k1", syncUserId: "meo-01")
        XCTAssertTrue(valid.isConfigured)
        XCTAssertEqual(valid.trimmedServerURL?.absoluteString, "https://sync.sakuraneko.dev/")

        let suiteName = "BrilliantTests.MongoMerge.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        let defaultsClient = UserDefaultsClient(defaults: testDefaults)
        var localSnapshot = OfflineFixtures.makeInitialSnapshot(defaults: defaultsClient)
        localSnapshot.user.totalXP = 150
        localSnapshot.bestCombo = 5
        localSnapshot.completedLessonsCount = 2
        localSnapshot.subjectStats["Toán học"] = SubjectPracticeStats(correctCount: 4, totalAnswered: 5)

        let completedKey = MongoSyncMergeEngine.nodeKey(
            courseSlug: "toan-tu-duy-nhanh",
            chapterSlug: "logic-so-hoc",
            nodeSlug: "can-bang-an-so"
        )
        var remoteUser = localSnapshot.user
        remoteUser.firstName = "Mèo Đám Mây"
        remoteUser.totalXP = 90

        let remotePayload = MongoUserSyncPayload(
            syncUserId: "meo-01",
            deviceId: "other-iphone",
            user: remoteUser,
            nuxChoices: localSnapshot.nuxChoices,
            streakStats: StreakStats(
                currentStreakLength: 4,
                longestStreakDays: 6,
                historicLongestStreakDays: 6,
                canIncreaseStreak: false,
                canShowStreakAnimation: false,
                numAvailableStreakCharges: 1,
                maxNumStreakCharges: 3,
                streakGoalLength: 3,
                problemsAttemptedToday: 8,
                problemsRequiredToday: 4,
                streakChargeEndstateDisplay: false,
                recentDays: localSnapshot.streakStats.recentDays
            ),
            completedLessonsCount: 4,
            completedNodeKeys: [completedKey],
            courseProgress: [
                "toan-tu-duy-nhanh": MongoCourseProgressRecord(percentComplete: 0.25, completedNodeSlugs: ["can-bang-an-so"])
            ],
            enrolledLearningPathSlug: "vat-ly",
            subjectStats: [
                "Toán học": SubjectPracticeStats(correctCount: 2, totalAnswered: 3),
                "Vật lý": SubjectPracticeStats(correctCount: 3, totalAnswered: 4)
            ],
            bestCombo: 3,
            notificationPreferences: localSnapshot.notificationPreferences,
            clientUpdatedAt: MongoSyncMergeEngine.isoTimestamp(from: Date().addingTimeInterval(60))
        )

        let merged = MongoSyncMergeEngine.applySyncedUserRecord(
            remotePayload,
            to: localSnapshot,
            localUpdatedAt: MongoSyncMergeEngine.isoTimestamp(from: Date())
        )

        XCTAssertEqual(merged.user.firstName, "Mèo Đám Mây")
        XCTAssertEqual(merged.user.totalXP, 150)
        XCTAssertEqual(merged.bestCombo, 5)
        XCTAssertEqual(merged.completedLessonsCount, 4)
        XCTAssertEqual(merged.streakStats.currentStreakLength, 4)
        XCTAssertEqual(merged.subjectStats["Toán học"], SubjectPracticeStats(correctCount: 4, totalAnswered: 5))
        XCTAssertEqual(merged.subjectStats["Vật lý"], SubjectPracticeStats(correctCount: 3, totalAnswered: 4))
        XCTAssertTrue(merged.learningPaths.first(where: { $0.slug == "vat-ly" })?.isEnrolled ?? false)

        let syncedCourse = merged.courses.first(where: { $0.slug == "toan-tu-duy-nhanh" })
        XCTAssertEqual(syncedCourse?.chapters.first?.nodes.first?.state, .completed)
        XCTAssertEqual(syncedCourse?.chapters.first?.nodes.dropFirst().first?.state, .current)

        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testSessionSyncAllWithMongoDBRoundTrip() async throws {
        let suiteName = "BrilliantTests.MongoSession.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        let defaultsClient = UserDefaultsClient(defaults: testDefaults)

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockMongoURLProtocol.self]
        let mockSession = URLSession(configuration: config)
        let mongoClient = MongoSyncAPIClient(session: mockSession)
        let session = SessionStore(defaults: defaultsClient, mongoClient: mongoClient)

        var remoteCourse = OfflineFixtures.makeSeededCourses()[0]
        remoteCourse = CourseSummary(
            id: remoteCourse.id,
            slug: remoteCourse.slug,
            title: "Toán Tư Duy (MongoDB)",
            subtitle: remoteCourse.subtitle,
            category: remoteCourse.category,
            difficultyAndCategoryName: remoteCourse.difficultyAndCategoryName,
            colorScheme: remoteCourse.colorScheme,
            imageName: remoteCourse.imageName,
            percentComplete: 0,
            courseLengthDescription: remoteCourse.courseLengthDescription,
            isPremium: remoteCourse.isPremium,
            isNew: remoteCourse.isNew,
            isPopular: remoteCourse.isPopular,
            isFeatured: remoteCourse.isFeatured,
            isElective: remoteCourse.isElective,
            chapters: remoteCourse.chapters
        )

        let encoder = JSONEncoder()
        MockMongoURLProtocol.setHandler { request in
            let path = request.url?.path ?? ""
            XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer test-secret")

            if request.httpMethod == "GET" && path == "/api/v1/lessons/sync" {
                let payload = MongoLessonsSyncResponse(
                    ok: true,
                    courses: [remoteCourse],
                    total: 1,
                    updatedAt: "2026-12-12T14:00:00Z"
                )
                return (200, try encoder.encode(payload))
            }

            if request.httpMethod == "GET" && path == "/api/v1/users/meo-sync-1/sync" {
                return (404, Data("{\"found\":false}".utf8))
            }

            if request.httpMethod == "PUT" && path == "/api/v1/users/meo-sync-1/sync" {
                let bodyData = MockMongoURLProtocol.readBody(from: request)
                var decoded = try JSONDecoder().decode(MongoUserSyncPayload.self, from: bodyData)
                decoded.revision = 7
                let resp = MongoUserSyncResponse(ok: true, found: true, merged: true, record: decoded)
                return (200, try encoder.encode(resp))
            }

            return (404, Data())
        }

        session.updateMongoSyncConfig(
            serverURL: "https://mongo-sync.test",
            apiKey: "test-secret",
            syncUserId: "meo-sync-1",
            autoSyncEnabled: false
        )
        session.user.totalXP = 88
        session.persist()

        let ok = await session.syncAllWithMongoDB(showToastOnSuccess: false)
        XCTAssertTrue(ok)
        XCTAssertEqual(session.mongoRevision, 7)
        XCTAssertFalse(session.mongoHasPendingSync)
        XCTAssertEqual(session.courses.first(where: { $0.slug == remoteCourse.slug })?.title, "Toán Tư Duy (MongoDB)")
        if case .synced = session.mongoSyncStatus {
            // Expected synced status
        } else {
            XCTFail("Expected synced status, got \(session.mongoSyncStatus)")
        }

        MockMongoURLProtocol.setHandler(nil)
        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testGeminiCoachExplainAndQuizGeneration() async throws {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockMongoURLProtocol.self]
        let mockSession = URLSession(configuration: config)

        let coach = GeminiCoachService(session: mockSession)
        let mongoCfg = MongoSyncConfig(
            serverURLString: "https://sync.mock.local",
            apiKey: "sync-secret",
            syncUserId: "meo-ai-1"
        )

        let sampleSteps = OfflineFixtures.makeSeededCourses()[0].chapters[0].nodes[0].interactiveSteps
        let sampleStep = sampleSteps[0]

        MockMongoURLProtocol.setHandler { request in
            let path = request.url?.path ?? ""
            XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer sync-secret")
            if path == "/api/v1/ai/explain" {
                let json = ["ok": true, "answer": "Meo~ Bạn tách từng bước phép tính rồi kiểm tra lại nhé, bạn làm tốt lắm!"] as [String: Any]
                return (200, try JSONSerialization.data(withJSONObject: json))
            }
            if path == "/api/v1/ai/generate-quiz" {
                let step: [String: Any] = [
                    "id": "ai-1",
                    "title": "[Toán] Tính nhẩm Sakura",
                    "prompt": "25 x 4 bằng bao nhiêu?",
                    "visualDiagramText": NSNull(),
                    "hint": "25 x 2 = 50",
                    "explanation": "25 x 4 = 100.",
                    "options": [
                        ["id": "a", "text": "80", "isCorrect": false],
                        ["id": "b", "text": "100", "isCorrect": true],
                        ["id": "c", "text": "120", "isCorrect": false],
                        ["id": "d", "text": "90", "isCorrect": false]
                    ]
                ]
                let json: [String: Any] = ["ok": true, "steps": [step]]
                return (200, try JSONSerialization.data(withJSONObject: json))
            }
            return (404, Data())
        }

        let explanation = try await coach.explainStep(
            subject: .math,
            step: sampleStep,
            selectedOptionText: sampleStep.options.first?.text,
            correctOptionText: sampleStep.options.first(where: \.isCorrect)?.text,
            mongoConfig: mongoCfg
        )
        XCTAssertTrue(explanation.contains("Meo~"))

        let generated = try await coach.generateQuizSteps(
            subjectLabel: "Toán học",
            count: 1,
            mongoConfig: mongoCfg
        )
        XCTAssertEqual(generated.count, 1)
        XCTAssertEqual(generated[0].options.filter(\.isCorrect).count, 1)

        do {
            _ = try await coach.explainStep(
                subject: .math,
                step: sampleStep,
                selectedOptionText: nil,
                correctOptionText: nil,
                mongoConfig: MongoSyncConfig()
            )
            XCTFail("Expected unavailable error when MongoDB Sync is unconfigured")
        } catch GeminiCoachError.unavailable {
            // expected
        }

        let suiteName = "BrilliantTests.GeminiQuiz.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        let session = SessionStore(defaults: UserDefaultsClient(defaults: testDefaults))
        let aiCourse = session.makeAIGeneratedBrainCourse(steps: generated)
        XCTAssertEqual(aiCourse.node.interactiveSteps.count, 1)
        XCTAssertEqual(aiCourse.node.xpReward, 15)

        MockMongoURLProtocol.setHandler(nil)
        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testStreakDailyRolloverAndMissedDayReset() {
        let suiteName = "BrilliantTests.StreakRollover.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        let session = SessionStore(defaults: UserDefaultsClient(defaults: testDefaults))

        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 7 * 3600)!
        let day1 = cal.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 10))!
        let day2 = cal.date(from: DateComponents(year: 2026, month: 12, day: 15, hour: 9))!
        let day5 = cal.date(from: DateComponents(year: 2026, month: 12, day: 18, hour: 9))!

        session.refreshStreakForCurrentDate(now: day1, calendar: cal)
        XCTAssertTrue(session.streakStats.canIncreaseStreak)
        XCTAssertEqual(session.streakStats.recentDays.map(\.shortLabel), ["T2", "T3", "T4", "T5", "T6", "T7", "CN"])

        // Simulate Day 1 completion
        session.streakStats.currentStreakLength = 1
        session.streakStats.canIncreaseStreak = false
        session.streakStats.lastLessonDay = "2026-12-14"
        session.streakStats.lastRolloverDay = "2026-12-14"
        session.streakStats.problemsAttemptedToday = 4

        // Same-day refresh keeps canIncreaseStreak false
        session.refreshStreakForCurrentDate(now: day1, calendar: cal)
        XCTAssertFalse(session.streakStats.canIncreaseStreak)
        XCTAssertEqual(session.streakStats.problemsAttemptedToday, 4)

        // Next day refresh re-enables streak increment and resets daily count
        session.refreshStreakForCurrentDate(now: day2, calendar: cal)
        XCTAssertTrue(session.streakStats.canIncreaseStreak)
        XCTAssertEqual(session.streakStats.currentStreakLength, 1)
        XCTAssertEqual(session.streakStats.problemsAttemptedToday, 0)
        XCTAssertTrue(session.streakStats.recentDays[1].isToday)

        // Skipping multiple days past freeze resets streak to 0
        session.streakStats.numAvailableStreakCharges = 0
        session.refreshStreakForCurrentDate(now: day5, calendar: cal)
        XCTAssertEqual(session.streakStats.currentStreakLength, 0)
        XCTAssertTrue(session.streakStats.canIncreaseStreak)

        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testSessionSyncAllMergesExistingRemoteUserAndCoalescesConcurrentSyncs() async throws {
        let suiteName = "BrilliantTests.MongoExisting.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        let defaultsClient = UserDefaultsClient(defaults: testDefaults)

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockMongoURLProtocol.self]
        let mongoClient = MongoSyncAPIClient(session: URLSession(configuration: config))
        let session = SessionStore(defaults: defaultsClient, mongoClient: mongoClient)

        let localSeed = OfflineFixtures.makeInitialSnapshot(defaults: defaultsClient)
        var remoteUser = localSeed.user
        remoteUser.firstName = "Mèo Đám Mây"
        remoteUser.totalXP = 220

        let completedKey = MongoSyncMergeEngine.nodeKey(
            courseSlug: "toan-tu-duy-nhanh",
            chapterSlug: "logic-so-hoc",
            nodeSlug: "can-bang-an-so"
        )
        let remoteRecord = MongoUserSyncPayload(
            syncUserId: "meo-sync-2",
            deviceId: "other-device",
            user: remoteUser,
            nuxChoices: localSeed.nuxChoices,
            streakStats: localSeed.streakStats,
            completedLessonsCount: 3,
            completedNodeKeys: [completedKey],
            courseProgress: [
                "toan-tu-duy-nhanh": MongoCourseProgressRecord(percentComplete: 0.25, completedNodeSlugs: ["can-bang-an-so"])
            ],
            enrolledLearningPathSlug: "vat-ly",
            subjectStats: ["Vật lý": SubjectPracticeStats(correctCount: 5, totalAnswered: 6)],
            bestCombo: 7,
            notificationPreferences: localSeed.notificationPreferences,
            clientUpdatedAt: MongoSyncMergeEngine.isoTimestamp(from: Date().addingTimeInterval(120)),
            revision: 4
        )

        let encoder = JSONEncoder()
        var putCount = 0
        let countLock = NSLock()
        MockMongoURLProtocol.setHandler { request in
            let path = request.url?.path ?? ""
            if request.httpMethod == "GET" && path == "/api/v1/lessons/sync" {
                let payload = MongoLessonsSyncResponse(ok: true, courses: [], total: 0, updatedAt: "2026-12-18T00:00:00Z")
                return (200, try encoder.encode(payload))
            }
            if request.httpMethod == "POST" && path == "/api/v1/lessons/sync" {
                return (200, Data("{\"ok\":true,\"totalCourses\":8}".utf8))
            }
            if request.httpMethod == "GET" && path == "/api/v1/users/meo-sync-2/sync" {
                let resp = MongoUserSyncResponse(ok: true, found: true, merged: false, record: remoteRecord)
                return (200, try encoder.encode(resp))
            }
            if request.httpMethod == "PUT" && path == "/api/v1/users/meo-sync-2/sync" {
                countLock.lock()
                putCount += 1
                countLock.unlock()
                let bodyData = MockMongoURLProtocol.readBody(from: request)
                var decoded = try JSONDecoder().decode(MongoUserSyncPayload.self, from: bodyData)
                decoded.revision = 5
                let resp = MongoUserSyncResponse(ok: true, found: true, merged: true, record: decoded)
                return (200, try encoder.encode(resp))
            }
            return (404, Data())
        }

        session.updateMongoSyncConfig(
            serverURL: "https://mongo-sync.test",
            apiKey: "secret",
            syncUserId: "meo-sync-2",
            autoSyncEnabled: false
        )
        session.recordSubjectAnswer(subject: .math, isCorrect: true)

        async let firstSync = session.syncAllWithMongoDB(showToastOnSuccess: false)
        async let secondSync = session.syncAllWithMongoDB(showToastOnSuccess: false)
        let results = await (firstSync, secondSync)

        XCTAssertTrue(results.0 && results.1)
        XCTAssertEqual(session.user.firstName, "Mèo Đám Mây")
        XCTAssertEqual(session.user.totalXP, 220)
        XCTAssertEqual(session.bestCombo, 7)
        XCTAssertEqual(session.mongoRevision, 5)
        XCTAssertEqual(session.subjectStats["Toán học"]?.correctCount, 1)
        XCTAssertEqual(session.subjectStats["Vật lý"]?.correctCount, 5)
        XCTAssertGreaterThanOrEqual(putCount, 1)

        MockMongoURLProtocol.setHandler(nil)
        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testStreakSyncPreservesDay2RolloverAndWeekBoundary() {
        let suiteName = "BrilliantTests.StreakSyncRollover.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        var local = OfflineFixtures.makeInitialSnapshot(defaults: UserDefaultsClient(defaults: testDefaults))

        // Local device rolled over to Day 3 (2026-12-16, 3-day gap after 2026-12-13) and reset streak to 0 (missed freeze)
        local.streakStats.currentStreakLength = 0
        local.streakStats.longestStreakDays = 3
        local.streakStats.canIncreaseStreak = true
        local.streakStats.problemsAttemptedToday = 0
        local.streakStats.numAvailableStreakCharges = 0
        local.streakStats.lastLessonDay = "2026-12-12"
        local.streakStats.lastRolloverDay = "2026-12-16"
        local.streakStats.recentDays[0].completed = false // new week reset

        // Remote still has Day 1 (2026-12-13, previous Sunday) completed state
        var remoteStreak = local.streakStats
        remoteStreak.currentStreakLength = 3
        remoteStreak.canIncreaseStreak = false
        remoteStreak.problemsAttemptedToday = 8
        remoteStreak.numAvailableStreakCharges = 1
        remoteStreak.lastLessonDay = "2026-12-13"
        remoteStreak.lastRolloverDay = "2026-12-13"
        remoteStreak.recentDays[6].completed = true

        let remotePayload = MongoUserSyncPayload(
            syncUserId: "u1",
            deviceId: "old-device",
            user: local.user,
            nuxChoices: local.nuxChoices,
            streakStats: remoteStreak,
            completedLessonsCount: 2,
            completedNodeKeys: [],
            courseProgress: [:],
            enrolledLearningPathSlug: "toan-hoc",
            subjectStats: [:],
            bestCombo: 2,
            notificationPreferences: local.notificationPreferences,
            clientUpdatedAt: MongoSyncMergeEngine.isoTimestamp(from: Date())
        )

        let merged = MongoSyncMergeEngine.applySyncedUserRecord(
            remotePayload,
            to: local,
            localUpdatedAt: MongoSyncMergeEngine.isoTimestamp(from: Date())
        )

        XCTAssertTrue(merged.streakStats.canIncreaseStreak)
        XCTAssertEqual(merged.streakStats.problemsAttemptedToday, 0)
        XCTAssertEqual(merged.streakStats.currentStreakLength, 0)
        XCTAssertEqual(merged.streakStats.numAvailableStreakCharges, 0)
        XCTAssertEqual(merged.streakStats.longestStreakDays, 3)
        XCTAssertEqual(merged.streakStats.lastRolloverDay, "2026-12-16")
        XCTAssertFalse(merged.streakStats.recentDays[6].completed) // week boundary preserved

        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testStreakSyncPreservesLegacyRecordWithoutRolloverDay() {
        let suiteName = "BrilliantTests.LegacyStreakSync.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        var local = OfflineFixtures.makeInitialSnapshot(defaults: UserDefaultsClient(defaults: testDefaults))

        // Fresh install on Day 2: has today's rollover day, streak 0, 1 freeze charge
        local.streakStats.currentStreakLength = 0
        local.streakStats.longestStreakDays = 0
        local.streakStats.numAvailableStreakCharges = 1
        local.streakStats.lastLessonDay = nil
        local.streakStats.lastRolloverDay = "2026-12-17"

        // Legacy pre-PR remote document: has active streak/freezes, no lastRolloverDay/lastLessonDay
        var remoteStreak = local.streakStats
        remoteStreak.currentStreakLength = 4
        remoteStreak.longestStreakDays = 4
        remoteStreak.numAvailableStreakCharges = 2
        remoteStreak.lastLessonDay = nil
        remoteStreak.lastRolloverDay = nil

        let remotePayload = MongoUserSyncPayload(
            syncUserId: "u-legacy",
            deviceId: "old-app",
            user: local.user,
            nuxChoices: local.nuxChoices,
            streakStats: remoteStreak,
            completedLessonsCount: 4,
            completedNodeKeys: [],
            courseProgress: [:],
            enrolledLearningPathSlug: "toan-hoc",
            subjectStats: [:],
            bestCombo: 3,
            notificationPreferences: local.notificationPreferences,
            clientUpdatedAt: MongoSyncMergeEngine.isoTimestamp(from: Date())
        )

        let merged = MongoSyncMergeEngine.applySyncedUserRecord(
            remotePayload,
            to: local,
            localUpdatedAt: MongoSyncMergeEngine.isoTimestamp(from: Date())
        )

        XCTAssertEqual(merged.streakStats.currentStreakLength, 4)
        XCTAssertEqual(merged.streakStats.numAvailableStreakCharges, 2)
        XCTAssertEqual(merged.streakStats.longestStreakDays, 4)
        XCTAssertEqual(merged.streakStats.lastRolloverDay, "2026-12-17")

        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testStreakSyncPreservesFreezeProtectedStreakAcrossTwoDayGap() {
        let suiteName = "BrilliantTests.FreezeGapSync.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        var local = OfflineFixtures.makeInitialSnapshot(defaults: UserDefaultsClient(defaults: testDefaults))

        // Day 3 device with no lesson yet
        local.streakStats.currentStreakLength = 0
        local.streakStats.longestStreakDays = 0
        local.streakStats.numAvailableStreakCharges = 1
        local.streakStats.lastLessonDay = nil
        local.streakStats.lastRolloverDay = "2026-12-17"

        // Day 1 device finished lesson on 2026-12-15 with 1 freeze charge
        var remoteStreak = local.streakStats
        remoteStreak.currentStreakLength = 5
        remoteStreak.longestStreakDays = 5
        remoteStreak.numAvailableStreakCharges = 1
        remoteStreak.lastLessonDay = "2026-12-15"
        remoteStreak.lastRolloverDay = "2026-12-15"

        let remotePayload = MongoUserSyncPayload(
            syncUserId: "u-freeze-gap",
            deviceId: "ios-a",
            user: local.user,
            nuxChoices: local.nuxChoices,
            streakStats: remoteStreak,
            completedLessonsCount: 5,
            completedNodeKeys: [],
            courseProgress: [:],
            enrolledLearningPathSlug: "toan-hoc",
            subjectStats: [:],
            bestCombo: 4,
            notificationPreferences: local.notificationPreferences,
            clientUpdatedAt: MongoSyncMergeEngine.isoTimestamp(from: Date())
        )

        let merged = MongoSyncMergeEngine.applySyncedUserRecord(
            remotePayload,
            to: local,
            localUpdatedAt: MongoSyncMergeEngine.isoTimestamp(from: Date())
        )

        XCTAssertEqual(merged.streakStats.currentStreakLength, 5)
        XCTAssertEqual(merged.streakStats.numAvailableStreakCharges, 0)
        XCTAssertEqual(merged.streakStats.lastRolloverDay, "2026-12-17")
        XCTAssertEqual(merged.streakStats.lastLessonDay, "2026-12-15")

        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testUnmodifiedDevicePreservesRemoteClientUpdatedAtOnFirstSync() async throws {
        let suiteName = "BrilliantTests.FirstSyncStamp.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        let defaultsClient = UserDefaultsClient(defaults: testDefaults)
        XCTAssertNil(defaultsClient.mongoLocalUpdatedAt)

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockMongoURLProtocol.self]
        let mongoClient = MongoSyncAPIClient(session: URLSession(configuration: config))
        let session = SessionStore(defaults: defaultsClient, mongoClient: mongoClient)

        let localSeed = OfflineFixtures.makeInitialSnapshot(defaults: defaultsClient)
        var remoteUser = localSeed.user
        remoteUser.firstName = "Mèo Cũ"
        let expectedRemoteStamp = "2026-12-17T05:00:00.000Z"

        let remoteRecord = MongoUserSyncPayload(
            syncUserId: "meo-fresh-1",
            deviceId: "device-a",
            user: remoteUser,
            nuxChoices: localSeed.nuxChoices,
            streakStats: localSeed.streakStats,
            completedLessonsCount: 1,
            completedNodeKeys: [],
            courseProgress: [:],
            enrolledLearningPathSlug: "toan-hoc",
            subjectStats: [:],
            bestCombo: 2,
            notificationPreferences: localSeed.notificationPreferences,
            clientUpdatedAt: expectedRemoteStamp,
            revision: 3
        )

        let encoder = JSONEncoder()
        let stampLock = NSLock()
        var pushedClientUpdatedAt: String?

        MockMongoURLProtocol.setHandler { request in
            let path = request.url?.path ?? ""
            if request.httpMethod == "GET" && path == "/api/v1/lessons/sync" {
                let payload = MongoLessonsSyncResponse(ok: true, courses: [], total: 0, updatedAt: expectedRemoteStamp)
                return (200, try encoder.encode(payload))
            }
            if request.httpMethod == "POST" && path == "/api/v1/lessons/sync" {
                return (200, Data("{\"ok\":true,\"totalCourses\":8}".utf8))
            }
            if request.httpMethod == "GET" && path == "/api/v1/users/meo-fresh-1/sync" {
                let resp = MongoUserSyncResponse(ok: true, found: true, merged: false, record: remoteRecord)
                return (200, try encoder.encode(resp))
            }
            if request.httpMethod == "PUT" && path == "/api/v1/users/meo-fresh-1/sync" {
                let bodyData = MockMongoURLProtocol.readBody(from: request)
                var decoded = try JSONDecoder().decode(MongoUserSyncPayload.self, from: bodyData)
                stampLock.lock()
                pushedClientUpdatedAt = decoded.clientUpdatedAt
                stampLock.unlock()
                decoded.revision = 4
                let resp = MongoUserSyncResponse(ok: true, found: true, merged: true, record: decoded)
                return (200, try encoder.encode(resp))
            }
            return (404, Data())
        }

        session.updateMongoSyncConfig(
            serverURL: "https://mongo-sync.test",
            apiKey: "secret",
            syncUserId: "meo-fresh-1",
            autoSyncEnabled: false
        )

        let ok = await session.syncAllWithMongoDB(showToastOnSuccess: false)
        XCTAssertTrue(ok)
        XCTAssertEqual(pushedClientUpdatedAt, expectedRemoteStamp)
        XCTAssertEqual(defaultsClient.mongoLocalUpdatedAt, expectedRemoteStamp)

        MockMongoURLProtocol.setHandler(nil)
        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testSameRolloverDayDoesNotRefundSpentFreezeCharge() {
        let suiteName = "BrilliantTests.SameDaySpentFreeze.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        var local = OfflineFixtures.makeInitialSnapshot(defaults: UserDefaultsClient(defaults: testDefaults))

        // Fresh install on 2026-12-17: default 1 freeze charge, no lesson yet
        local.streakStats.currentStreakLength = 0
        local.streakStats.longestStreakDays = 0
        local.streakStats.numAvailableStreakCharges = 1
        local.streakStats.lastLessonDay = nil
        local.streakStats.lastRolloverDay = "2026-12-17"

        // Remote device already consumed its freeze today (2026-12-17) keeping 5-day streak
        var remoteStreak = local.streakStats
        remoteStreak.currentStreakLength = 5
        remoteStreak.longestStreakDays = 5
        remoteStreak.numAvailableStreakCharges = 0
        remoteStreak.lastLessonDay = "2026-12-15"
        remoteStreak.lastRolloverDay = "2026-12-17"

        let remotePayload = MongoUserSyncPayload(
            syncUserId: "u-same-day-freeze",
            deviceId: "ios-a",
            user: local.user,
            nuxChoices: local.nuxChoices,
            streakStats: remoteStreak,
            completedLessonsCount: 5,
            completedNodeKeys: [],
            courseProgress: [:],
            enrolledLearningPathSlug: "toan-hoc",
            subjectStats: [:],
            bestCombo: 4,
            notificationPreferences: local.notificationPreferences,
            clientUpdatedAt: "2026-12-17T08:00:00.000Z"
        )

        let merged = MongoSyncMergeEngine.applySyncedUserRecord(
            remotePayload,
            to: local,
            localUpdatedAt: "2026-12-17T09:00:00.000Z"
        )

        XCTAssertEqual(merged.streakStats.currentStreakLength, 5)
        XCTAssertEqual(merged.streakStats.numAvailableStreakCharges, 0)
        XCTAssertEqual(merged.streakStats.lastLessonDay, "2026-12-15")

        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testSharedStreakMergeCasesFixture() throws {
        struct FixtureSide: Decodable {
            let currentStreakLength: Int
            let longestStreakDays: Int
            let historicLongestStreakDays: Int
            let canIncreaseStreak: Bool
            let problemsAttemptedToday: Int
            let numAvailableStreakCharges: Int
            let lastLessonDay: String?
            let lastRolloverDay: String?
            let sunCompleted: Bool
        }
        struct FixtureExpected: Decodable {
            let currentStreakLength: Int
            let numAvailableStreakCharges: Int
            let canIncreaseStreak: Bool
            let problemsAttemptedToday: Int
            let lastRolloverDay: String?
            let lastLessonDay: String?
            let sunCompleted: Bool
        }
        struct FixtureCase: Decodable {
            let name: String
            let local: FixtureSide
            let remote: FixtureSide
            let expected: FixtureExpected
        }

        let fixtureURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("shared-streak-merge-cases.json")
        let data = try Data(contentsOf: fixtureURL)
        let cases = try JSONDecoder().decode([FixtureCase].self, from: data)
        XCTAssertGreaterThanOrEqual(cases.count, 5)

        func makeStats(_ s: FixtureSide) -> StreakStats {
            StreakStats(
                currentStreakLength: s.currentStreakLength,
                longestStreakDays: s.longestStreakDays,
                historicLongestStreakDays: s.historicLongestStreakDays,
                canIncreaseStreak: s.canIncreaseStreak,
                canShowStreakAnimation: false,
                numAvailableStreakCharges: s.numAvailableStreakCharges,
                maxNumStreakCharges: 3,
                streakGoalLength: 3,
                problemsAttemptedToday: s.problemsAttemptedToday,
                problemsRequiredToday: 3,
                streakChargeEndstateDisplay: true,
                recentDays: [StreakDay(id: "sun", shortLabel: "CN", completed: s.sunCompleted, isFreezeUsed: false, isToday: false)],
                lastLessonDay: s.lastLessonDay,
                lastRolloverDay: s.lastRolloverDay
            )
        }

        for tc in cases {
            let merged = MongoSyncMergeEngine.mergeStreakStats(local: makeStats(tc.local), remote: makeStats(tc.remote))
            XCTAssertEqual(merged.currentStreakLength, tc.expected.currentStreakLength, tc.name)
            XCTAssertEqual(merged.numAvailableStreakCharges, tc.expected.numAvailableStreakCharges, tc.name)
            XCTAssertEqual(merged.canIncreaseStreak, tc.expected.canIncreaseStreak, tc.name)
            XCTAssertEqual(merged.problemsAttemptedToday, tc.expected.problemsAttemptedToday, tc.name)
            XCTAssertEqual(merged.lastRolloverDay, tc.expected.lastRolloverDay, tc.name)
            XCTAssertEqual(merged.lastLessonDay, tc.expected.lastLessonDay, tc.name)
            XCTAssertEqual(merged.recentDays.first(where: { $0.id == "sun" })?.completed ?? false, tc.expected.sunCompleted, tc.name)
        }
    }

    func testOfflineResetPersistsForceResetAndSkipsPullUntilConfirmed() async throws {
        let suiteName = "BrilliantTests.ForceReset.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        let defaultsClient = UserDefaultsClient(defaults: testDefaults)

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockMongoURLProtocol.self]
        let mongoClient = MongoSyncAPIClient(session: URLSession(configuration: config))
        let session = SessionStore(defaults: defaultsClient, mongoClient: mongoClient)

        session.updateMongoSyncConfig(
            serverURL: "https://mongo-sync.test",
            apiKey: "secret",
            syncUserId: "u-reset-1",
            autoSyncEnabled: false
        )
        session.user.totalXP = 400
        session.persist()
        session.resetAllProgress()
        XCTAssertTrue(defaultsClient.mongoPendingForceReset)
        XCTAssertEqual(session.user.totalXP, 0)

        let encoder = JSONEncoder()
        let lock = NSLock()
        var userGetCount = 0
        var sentForceReset: Bool?
        var shouldFailPut = true

        MockMongoURLProtocol.setHandler { request in
            let path = request.url?.path ?? ""
            if request.httpMethod == "GET" && path == "/api/v1/lessons/sync" {
                let payload = MongoLessonsSyncResponse(ok: true, courses: [], total: 0, updatedAt: "2026-12-17T10:00:00.000Z")
                return (200, try encoder.encode(payload))
            }
            if request.httpMethod == "POST" && path == "/api/v1/lessons/sync" {
                return (200, Data("{\"ok\":true,\"totalCourses\":8}".utf8))
            }
            if request.httpMethod == "GET" && path == "/api/v1/users/u-reset-1/sync" {
                lock.lock(); userGetCount += 1; lock.unlock()
                return (500, Data("{\"error\":\"should not pull\"}".utf8))
            }
            if request.httpMethod == "PUT" && path == "/api/v1/users/u-reset-1/sync" {
                let body = MockMongoURLProtocol.readBody(from: request)
                var decoded = try JSONDecoder().decode(MongoUserSyncPayload.self, from: body)
                lock.lock()
                sentForceReset = decoded.forceReset
                let fail = shouldFailPut
                lock.unlock()
                if fail { return (503, Data("{\"error\":\"offline\"}".utf8)) }
                decoded.revision = 2
                let resp = MongoUserSyncResponse(ok: true, found: true, merged: true, record: decoded)
                return (200, try encoder.encode(resp))
            }
            return (404, Data())
        }

        let firstTry = await session.syncAllWithMongoDB(showToastOnSuccess: false)
        XCTAssertFalse(firstTry)
        XCTAssertTrue(defaultsClient.mongoPendingForceReset)

        lock.lock(); shouldFailPut = false; lock.unlock()
        let secondTry = await session.syncAllWithMongoDB(showToastOnSuccess: false)
        XCTAssertTrue(secondTry)
        XCTAssertEqual(userGetCount, 0)
        XCTAssertEqual(sentForceReset, true)
        XCTAssertFalse(defaultsClient.mongoPendingForceReset)
        XCTAssertEqual(session.user.totalXP, 0)

        MockMongoURLProtocol.setHandler(nil)
        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testSwitchingSyncUserIdClearsMetadataAndOptionallyDiscardsLocalProgress() {
        let suiteName = "BrilliantTests.SwitchUser.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        let defaultsClient = UserDefaultsClient(defaults: testDefaults)
        let session = SessionStore(defaults: defaultsClient)

        session.updateMongoSyncConfig(serverURL: "https://a.test", apiKey: "k1", syncUserId: "acct-a", autoSyncEnabled: false)
        session.user.totalXP = 300
        session.mongoRevision = 7
        session.mongoHasPendingSync = true
        defaultsClient.mongoHasPendingSync = true
        defaultsClient.mongoLocalUpdatedAt = "2026-12-17T10:00:00.000Z"
        defaultsClient.mongoPendingForceReset = true

        session.updateMongoSyncConfig(
            serverURL: "https://a.test",
            apiKey: "k1",
            syncUserId: "acct-b",
            autoSyncEnabled: false,
            discardLocalProgress: true
        )

        XCTAssertEqual(session.mongoSyncConfig.syncUserId, "acct-b")
        XCTAssertNil(defaultsClient.mongoLocalUpdatedAt)
        XCTAssertEqual(session.mongoRevision, 0)
        XCTAssertFalse(defaultsClient.mongoPendingForceReset)
        XCTAssertFalse(session.mongoHasPendingSync)
        XCTAssertFalse(defaultsClient.mongoHasPendingSync)
        XCTAssertEqual(session.user.totalXP, 0)

        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testBackwardClockShiftDoesNotRollOverOrResetAttemptsAndLessonUsesStepCount() {
        let suiteName = "BrilliantTests.BackwardClock.\(UUID().uuidString)"
        let testDefaults = UserDefaults(suiteName: suiteName)!
        let session = SessionStore(defaults: UserDefaultsClient(defaults: testDefaults))

        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        let day2 = cal.date(from: DateComponents(year: 2026, month: 12, day: 17))!
        let day1 = cal.date(from: DateComponents(year: 2026, month: 12, day: 16))!

        session.streakStats.lastRolloverDay = "2026-12-17"
        session.streakStats.lastLessonDay = "2026-12-17"
        session.streakStats.problemsAttemptedToday = 6
        session.streakStats.canIncreaseStreak = false

        session.refreshStreakForCurrentDate(now: day1, calendar: cal)
        XCTAssertEqual(session.streakStats.lastRolloverDay, "2026-12-17")
        XCTAssertEqual(session.streakStats.problemsAttemptedToday, 6)
        XCTAssertFalse(session.streakStats.canIncreaseStreak)

        // Ensure forward day still rolls cleanly
        let day3 = cal.date(from: DateComponents(year: 2026, month: 12, day: 18))!
        session.refreshStreakForCurrentDate(now: day2, calendar: cal)
        XCTAssertEqual(session.streakStats.lastRolloverDay, "2026-12-17")
        session.refreshStreakForCurrentDate(now: day3, calendar: cal)
        XCTAssertEqual(session.streakStats.lastRolloverDay, "2026-12-18")
        XCTAssertEqual(session.streakStats.problemsAttemptedToday, 0)

        let freshCountDefaults = UserDefaults(suiteName: "\(suiteName).count")!
        let countSession = SessionStore(defaults: UserDefaultsClient(defaults: freshCountDefaults))
        _ = countSession.recordLessonCompletion(
            courseSlug: "quick-brain-mix",
            chapterSlug: "quick-mix-chapter",
            lessonSlug: "quick-mix-round",
            lessonTitle: "Mix",
            earnedXP: 60,
            accuracyPercent: 100,
            durationSeconds: 30,
            problemsCount: 6
        )
        XCTAssertEqual(countSession.streakStats.problemsAttemptedToday, 6)
        freshCountDefaults.removePersistentDomain(forName: "\(suiteName).count")

        testDefaults.removePersistentDomain(forName: suiteName)
    }

    func testMidSyncAccountSwitchAndManualResetGuards() async throws {
        // (a) Account switch mid-pull must not push acct-a data to acct-b
        let suiteA = "BrilliantTests.MidSwitch.\(UUID().uuidString)"
        let defaultsA = UserDefaults(suiteName: suiteA)!
        let defaultsClientA = UserDefaultsClient(defaults: defaultsA)
        let configA = URLSessionConfiguration.ephemeral
        configA.protocolClasses = [MockMongoURLProtocol.self]
        let sessionA = SessionStore(defaults: defaultsClientA, mongoClient: MongoSyncAPIClient(session: URLSession(configuration: configA)))
        sessionA.updateMongoSyncConfig(serverURL: "https://mongo-sync.test", apiKey: "secret", syncUserId: "acct-a", autoSyncEnabled: false)
        sessionA.user.totalXP = 500
        sessionA.persist()

        let encoder = JSONEncoder()
        let lock = NSLock()
        var pushedPaths: [String] = []
        var switchedOnce = false
        let localSeed = OfflineFixtures.makeInitialSnapshot(defaults: defaultsClientA)
        let remoteA = MongoUserSyncPayload(
            syncUserId: "acct-a",
            deviceId: "other",
            user: localSeed.user,
            nuxChoices: localSeed.nuxChoices,
            streakStats: localSeed.streakStats,
            completedLessonsCount: 2,
            completedNodeKeys: [],
            courseProgress: [:],
            enrolledLearningPathSlug: "toan-hoc",
            subjectStats: [:],
            bestCombo: 2,
            notificationPreferences: localSeed.notificationPreferences,
            clientUpdatedAt: "2026-12-17T08:00:00.000Z",
            revision: 2
        )

        MockMongoURLProtocol.setHandler { request in
            let path = request.url?.path ?? ""
            if request.httpMethod == "GET" && path == "/api/v1/lessons/sync" {
                let payload = MongoLessonsSyncResponse(ok: true, courses: [], total: 0, updatedAt: "2026-12-17T08:00:00.000Z")
                return (200, try encoder.encode(payload))
            }
            if request.httpMethod == "POST" && path == "/api/v1/lessons/sync" {
                return (200, Data("{\"ok\":true,\"totalCourses\":8}".utf8))
            }
            if request.httpMethod == "GET" && path == "/api/v1/users/acct-a/sync" {
                lock.lock()
                let doSwitch = !switchedOnce
                switchedOnce = true
                lock.unlock()
                if doSwitch {
                    let sem = DispatchSemaphore(value: 0)
                    Task { @MainActor in
                        sessionA.updateMongoSyncConfig(
                            serverURL: "https://mongo-sync.test",
                            apiKey: "secret",
                            syncUserId: "acct-b",
                            autoSyncEnabled: false,
                            discardLocalProgress: true
                        )
                        sem.signal()
                    }
                    _ = sem.wait(timeout: .now() + 2)
                }
                let resp = MongoUserSyncResponse(ok: true, found: true, merged: false, record: remoteA)
                return (200, try encoder.encode(resp))
            }
            if request.httpMethod == "PUT" {
                lock.lock(); pushedPaths.append(path); lock.unlock()
                return (200, Data("{}".utf8))
            }
            return (404, Data())
        }

        let switchSyncResult = await sessionA.syncAllWithMongoDB(showToastOnSuccess: false)
        XCTAssertFalse(switchSyncResult)
        XCTAssertTrue(pushedPaths.isEmpty)
        XCTAssertEqual(sessionA.mongoSyncConfig.syncUserId, "acct-b")
        XCTAssertEqual(sessionA.user.totalXP, 0)
        XCTAssertEqual(sessionA.mongoSyncStatus, .idle)
        defaultsA.removePersistentDomain(forName: suiteA)

        // (b) Reset during a manual sync (autoSyncEnabled = false) returns false and clears .syncing
        let suiteB = "BrilliantTests.MidReset.\(UUID().uuidString)"
        let defaultsB = UserDefaults(suiteName: suiteB)!
        let defaultsClientB = UserDefaultsClient(defaults: defaultsB)
        let configB = URLSessionConfiguration.ephemeral
        configB.protocolClasses = [MockMongoURLProtocol.self]
        let sessionB = SessionStore(defaults: defaultsClientB, mongoClient: MongoSyncAPIClient(session: URLSession(configuration: configB)))
        sessionB.updateMongoSyncConfig(serverURL: "https://mongo-sync.test", apiKey: "secret", syncUserId: "acct-r", autoSyncEnabled: false)
        sessionB.user.totalXP = 300
        sessionB.persist()

        var resetOnce = false
        var resetPushCount = 0
        MockMongoURLProtocol.setHandler { request in
            let path = request.url?.path ?? ""
            if request.httpMethod == "GET" && path == "/api/v1/lessons/sync" {
                let payload = MongoLessonsSyncResponse(ok: true, courses: [], total: 0, updatedAt: "2026-12-17T08:00:00.000Z")
                return (200, try encoder.encode(payload))
            }
            if request.httpMethod == "POST" && path == "/api/v1/lessons/sync" {
                return (200, Data("{\"ok\":true,\"totalCourses\":8}".utf8))
            }
            if request.httpMethod == "GET" && path == "/api/v1/users/acct-r/sync" {
                lock.lock()
                let doReset = !resetOnce
                resetOnce = true
                lock.unlock()
                if doReset {
                    let sem = DispatchSemaphore(value: 0)
                    Task { @MainActor in
                        sessionB.resetAllProgress()
                        sem.signal()
                    }
                    _ = sem.wait(timeout: .now() + 2)
                }
                let resp = MongoUserSyncResponse(ok: true, found: true, merged: false, record: remoteA)
                return (200, try encoder.encode(resp))
            }
            if request.httpMethod == "PUT" {
                lock.lock(); resetPushCount += 1; lock.unlock()
                return (200, Data("{}".utf8))
            }
            return (404, Data())
        }

        let resetSyncResult = await sessionB.syncAllWithMongoDB(showToastOnSuccess: false)
        XCTAssertFalse(resetSyncResult)
        XCTAssertEqual(resetPushCount, 0)
        XCTAssertTrue(defaultsClientB.mongoPendingForceReset)
        XCTAssertEqual(sessionB.user.totalXP, 0)
        XCTAssertEqual(sessionB.mongoSyncStatus, .idle)

        MockMongoURLProtocol.setHandler(nil)
        defaultsB.removePersistentDomain(forName: suiteB)
    }
}

private final class MockMongoURLProtocol: URLProtocol {
    private static let lock = NSLock()
    private static var handler: ((URLRequest) throws -> (Int, Data))?

    static func setHandler(_ newHandler: ((URLRequest) throws -> (Int, Data))?) {
        lock.lock()
        handler = newHandler
        lock.unlock()
    }

    static func readBody(from request: URLRequest) -> Data {
        if let body = request.httpBody {
            return body
        }
        guard let stream = request.httpBodyStream else { return Data() }
        stream.open()
        defer { stream.close() }
        var data = Data()
        let bufferSize = 4096
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: bufferSize)
        defer { buffer.deallocate() }
        while stream.hasBytesAvailable {
            let read = stream.read(buffer, maxLength: bufferSize)
            if read > 0 {
                data.append(buffer, count: read)
            } else {
                break
            }
        }
        return data
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.lock.lock()
        let currentHandler = Self.handler
        Self.lock.unlock()

        guard let currentHandler else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }

        do {
            let (status, data) = try currentHandler(request)
            let response = HTTPURLResponse(
                url: request.url ?? URL(string: "https://mongo-sync.test")!,
                statusCode: status,
                httpVersion: "HTTP/1.1",
                headerFields: ["Content-Type": "application/json"]
            )!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

