import Foundation

// MARK: - Seeded Vietnamese Natural Sciences Fixtures & Compatibility Catalog
// Evidence: cstrings-nux-hardcoded.txt, PaywallCourses*.nib, assets-car-index.txt, .storekit
public enum OfflineFixtures {
    public struct Testimonial: Identifiable, Sendable {
        public let id: String
        public let quote: String
        public let author: String
    }

    // Compatibility testimonials retained for Paywall/Tests
    public static let testimonials: [Testimonial] = [
        Testimonial(
            id: "william",
            quote: "“Luyện tập 10 phút mỗi ngày cùng Mèo Sakura giúp con mình yêu thích Toán và Khoa học Tự nhiên hơn hẳn!”",
            author: "— Minh Anh"
        ),
        Testimonial(
            id: "jacob",
            quote: "“Các câu hỏi Toán, Lý, Hoá, Sinh ngắn gọn, trực quan, giải thích dễ hiểu như đang chơi đố vui.”",
            author: "— Hoàng Nam"
        ),
        Testimonial(
            id: "rt",
            quote: "“Mỗi sáng nhâm nhi cà phê và giải vài câu cùng Mèo Sakura là cách khởi động trí não tuyệt vời.”",
            author: "— Thảo Vy"
        )
    ]

    // Compatibility StoreKit catalog items (Brilliant: Learn interactively.storekit)
    public static let subscriptionProducts: [BrilliantSubscriptionProduct] = [
        BrilliantSubscriptionProduct(
            id: "brilliant_premium_trial_0_annual",
            displayName: "Annual Plan (7-Day Free Trial)",
            subtitle: "Full access to 100+ courses across Math, CS, Data, and Science",
            priceDisplay: "$94.99 / yr",
            monthlyEquivalentDisplay: "$7.92 / mo",
            billingPeriodLabel: "1 year of Brilliant Premium",
            discountBadge: "7-DAY FREE TRIAL",
            trialDescription: "Start your 7-day free trial, then $94.99/yr",
            isAnnual: true
        ),
        BrilliantSubscriptionProduct(
            id: "brilliant_production_annual",
            displayName: "Annual Plan",
            subtitle: "Best value for daily problem solving across all devices",
            priceDisplay: "$59.99 / yr",
            monthlyEquivalentDisplay: "$4.99 / mo",
            billingPeriodLabel: "1 year of Brilliant Premium",
            discountBadge: "SAVE 50%",
            trialDescription: nil,
            isAnnual: true
        ),
        BrilliantSubscriptionProduct(
            id: "brilliant_production_monthly",
            displayName: "Monthly Plan",
            subtitle: "Flexible month-to-month access, cancel anytime",
            priceDisplay: "$9.99 / mo",
            monthlyEquivalentDisplay: "$9.99 / mo",
            billingPeriodLabel: "1 month of Brilliant Premium",
            discountBadge: nil,
            trialDescription: nil,
            isAnnual: false
        )
    ]

    // Compatibility Nib course category showcase (PaywallCourses*.nib)
    public static let paywallCategories: [(key: String, label: String, prefixText: String, highlightText: String, items: [(title: String, icon: String)])] = [
        ("FoundationalMath", "Foundational Math", "Courses in ", "Foundational Math", [
            ("Solving Equations", "PaywallCourseIcon_SolvingEquations"),
            ("Understanding Graphs", "PaywallCourseIcon_UnderstandingGraphs"),
            ("Geometry Fundamentals", "PaywallCourseIcon_GeometryFundamentals"),
            ("Vectors", "PaywallCourseIcon_Vectors"),
            ("Systems of Equations", "PaywallCourseIcon_SystemsOfEquations"),
            ("Functions & Quadratics", "PaywallCourseIcon_FunctionsAndQuadratics")
        ]),
        ("DataScience", "Data Analysis", "Courses in ", "Data Analysis", [
            ("Data Analysis Fundamentals", "PaywallCourseIcon_DataAnalysisFundamentals"),
            ("Exploring Data Visually", "PaywallCourseIcon_ExploringData"),
            ("Explaining Variation", "PaywallCourseIcon_ExplainingVariation"),
            ("Introduction to Probability", "PaywallCourseIcon_IntroductionToProbability"),
            ("Hypothesis Testing", "PaywallCourseIcon_HypothesisTesting"),
            ("Sampling & Inference", "PaywallCourseIcon_Samplling")
        ]),
        ("CS", "Computer Science", "Courses in ", "Computer Science & AI", [
            ("Thinking in Code", "PaywallCourseIcon_ThinkingCode"),
            ("Programming with Python", "PaywallCourseIcon_ProgrammingPython"),
            ("How LLMs Work", "PaywallCourseIcon_HowLLMsWork"),
            ("Algorithm Fundamentals", "PaywallCourseIcon_AlgorithmFundamentals"),
            ("Artificial Neural Networks", "PaywallCourseIcon_IntroductionNeural"),
            ("Computer Memory", "PaywallCourseIcon_ComputerMemory")
        ]),
        ("Science", "Science", "Courses in ", "Physics & Engineering", [
            ("Scientific Thinking", "PaywallCourseIcon_ScientificThinking"),
            ("Physics of the Everyday", "PaywallCourseIcon_PhysicsEveryday"),
            ("Classical Mechanics", "PaywallCourseIcon_ClassicalMechanics"),
            ("Electricity & Magnetism", "PaywallCourseIcon_ElectricityMagnetism"),
            ("Solar Energy", "PaywallCourseIcon_SolarEnergy"),
            ("Gravitational Physics", "PaywallCourseIcon_GravitationalPhysics")
        ]),
        ("AdvancedMath", "Advanced Math", "Courses in ", "Higher Mathematics", [
            ("Calculus in a Nutshell", "PaywallCourseIcon_CalculusNutshell"),
            ("Multivariable Calculus", "PaywallCourseIcon_MultivariableCalculus"),
            ("Linear Algebra", "PaywallCourseIcon_IntroductionLinearAlgebra"),
            ("Differential Equations", "PaywallCourseIcon_DifferentialEquationsI"),
            ("Complex Numbers", "PaywallCourseIcon_ComplexNumbers"),
            ("Vector Calculus", "PaywallCourseIcon_VectorCalculus")
        ]),
        ("Electives", "Electives", "Courses in ", "Electives", [
            ("Quantum Mechanics", "PaywallCourseIcon_QuantumMechanics"),
            ("Quantum Computing", "PaywallCourseIcon_QuantumComputing"),
            ("Beyond the Nutshell", "PaywallCourseIcon_BeyondNutshell"),
            ("Special Relativity", "PaywallCourseIcon_SpecialRelativity"),
            ("600+ Math puzzles", "PaywallCourseIcon_MathPuzzles"),
            ("300+ Science puzzles", "PaywallCourseIcon_SciencePuzzles")
        ])
    ]

    public static func makeInitialSnapshot(defaults: UserDefaultsClient) -> PersistedSessionSnapshot {
        let user = BrilliantUser(
            id: "local-\(defaults.deviceId.prefix(8))",
            username: "meocon",
            firstName: "Mèo Con",
            lastName: "",
            email: "meocon@sakura.brain",
            age: 18,
            avatarColorScheme: .pink,
            isPremium: true,
            isProvisional: false,
            isStaff: false,
            enableSoundEffects: defaults.enableSoundEffects,
            enableHaptics: defaults.enableHaptics,
            hasUnlockedLeagues: true,
            xpNeededToJoinLeagues: 0,
            welcomeToLeaguesDismissed: true,
            totalXP: 0
        )

        let days: [StreakDay] = [
            StreakDay(id: "mon", shortLabel: "T2", completed: false, isFreezeUsed: false, isToday: false),
            StreakDay(id: "tue", shortLabel: "T3", completed: false, isFreezeUsed: false, isToday: false),
            StreakDay(id: "wed", shortLabel: "T4", completed: false, isFreezeUsed: false, isToday: false),
            StreakDay(id: "thu", shortLabel: "T5", completed: false, isFreezeUsed: false, isToday: false),
            StreakDay(id: "fri", shortLabel: "T6", completed: false, isFreezeUsed: false, isToday: false),
            StreakDay(id: "sat", shortLabel: "T7", completed: false, isFreezeUsed: false, isToday: false),
            StreakDay(id: "sun", shortLabel: "CN", completed: false, isFreezeUsed: false, isToday: true)
        ]

        let streak = StreakStats(
            currentStreakLength: 0,
            longestStreakDays: 0,
            historicLongestStreakDays: 0,
            canIncreaseStreak: true,
            canShowStreakAnimation: false,
            numAvailableStreakCharges: 1,
            maxNumStreakCharges: 3,
            streakGoalLength: defaults.streakGoalLength,
            problemsAttemptedToday: 0,
            problemsRequiredToday: 3,
            streakChargeEndstateDisplay: true,
            recentDays: days
        )

        let metering = ContentMeteringState(quota: 0, quotaRemaining: 0, quotaResetsAt: nil)

        let learningPaths: [LearningPath] = [
            LearningPath(
                id: "llp-toan",
                slug: "toan-hoc",
                title: "Toán học Tư duy",
                subtitle: "Tính nhẩm nhanh, dãy số quy luật & hình học vui",
                description: "Rèn luyện phản xạ số học, cân bằng biểu thức, Pitago và xác suất trực quan.",
                colorScheme: .pink,
                iconName: "x.squareroot",
                courseSlugs: ["toan-tu-duy-nhanh", "toan-hinh-hoc-quy-luat"],
                isEnrolled: true
            ),
            LearningPath(
                id: "llp-ly",
                slug: "vat-ly",
                title: "Vật lý Khám phá",
                subtitle: "Chuyển động, đòn bẩy, mạch điện & ánh sáng quanh ta",
                description: "Hiểu bản chất lực, định luật Ôm, khúc xạ và truyền nhiệt qua câu đố đời sống.",
                colorScheme: .blue,
                iconName: "atom",
                courseSlugs: ["vat-ly-co-hoc-vui", "vat-ly-dien-quang"],
                isEnrolled: false
            ),
            LearningPath(
                id: "llp-hoa",
                slug: "hoa-hoc",
                title: "Hoá học Kỳ thú",
                subtitle: "Nguyên tử, bảng tuần hoàn, pH & phản ứng tự nhiên",
                description: "Khám phá cấu tạo hạt, phân tử khối, cân bằng phương trình và hoá học đời thường.",
                colorScheme: .orange,
                iconName: "flask.fill",
                courseSlugs: ["hoa-hoc-nguyen-tu", "hoa-hoc-phan-ung"],
                isEnrolled: false
            ),
            LearningPath(
                id: "llp-sinh",
                slug: "sinh-hoc",
                title: "Sinh học Tự nhiên",
                subtitle: "Tế bào, ADN, cơ thể người & chuỗi thức ăn",
                description: "Tìm hiểu ti thể, lục lạp, quang hợp, hệ tuần hoàn và cân bằng sinh thái.",
                colorScheme: .green,
                iconName: "leaf.fill",
                courseSlugs: ["sinh-hoc-te-bao-adn", "sinh-hoc-co-the-sinh-thai"],
                isEnrolled: false
            )
        ]

        let courses = makeSeededCourses()
        let competitors: [LeagueCompetitor] = [
            LeagueCompetitor(id: "c1", rank: 1, displayName: "Mèo Sakura", weeklyXP: 240, avatarColorScheme: .pink, isCurrentUser: false, streakDays: 7),
            LeagueCompetitor(id: "c2", rank: 2, displayName: "Mèo Tam Thể", weeklyXP: 180, avatarColorScheme: .orange, isCurrentUser: false, streakDays: 5),
            LeagueCompetitor(id: "c3", rank: 3, displayName: "Mèo Mướp", weeklyXP: 120, avatarColorScheme: .green, isCurrentUser: false, streakDays: 4),
            LeagueCompetitor(id: "c4", rank: 4, displayName: "Mèo Mun", weeklyXP: 60, avatarColorScheme: .blue, isCurrentUser: false, streakDays: 2),
            LeagueCompetitor(id: "me", rank: 5, displayName: user.displayName, weeklyXP: 0, avatarColorScheme: .pink, isCurrentUser: true, streakDays: 0)
        ]

        let league = LeagueWeekSummary(
            tier: .bronze,
            cohortName: "Vườn Hoa Anh Đào",
            daysRemaining: 5,
            hoursRemaining: 12,
            promotionCutoffRank: 3,
            demotionStartRank: 5,
            competitors: competitors
        )

        var choices = NuxUserChoices()
        choices.recommendedLearningPathSlug = "toan-hoc"

        return PersistedSessionSnapshot(
            isAuthenticated: true,
            hasCompletedOnboarding: true,
            user: user,
            nuxChoices: choices,
            streakStats: streak,
            meteringState: metering,
            courses: courses,
            learningPaths: learningPaths,
            leagueSummary: league,
            notificationPreferences: NotificationPreferences(),
            completedLessonsCount: 0,
            activeProductIdentifier: nil,
            subjectStats: [:],
            bestCombo: 0
        )
    }

    public static func makeSeededCourses() -> [CourseSummary] {
        [
            // MARK: - 1. Toán học (Course 1)
            CourseSummary(
                id: "course-toan-tu-duy-nhanh",
                slug: "toan-tu-duy-nhanh",
                title: "Tính nhẩm & Logic số học",
                subtitle: "Cân bằng ẩn số, dãy số quy luật và mẹo tính nhẩm siêu nhanh",
                category: "Toán học",
                difficultyAndCategoryName: "Cơ bản · Toán học",
                colorScheme: .pink,
                imageName: "x.squareroot",
                percentComplete: 0.0,
                courseLengthDescription: "3 chặng · 12 câu luyện não",
                isPremium: false,
                isNew: true,
                isPopular: true,
                isFeatured: true,
                isElective: false,
                chapters: [
                    ICPChapter(
                        id: "toan1-ch1",
                        number: 1,
                        slug: "logic-so-hoc",
                        title: "Phản xạ Số học",
                        description: "Tìm ẩn số trực quan và nhận diện quy luật dãy số.",
                        nodes: [
                            ICPLessonNode(
                                id: "toan1-n1",
                                slug: "can-bang-an-so",
                                title: "Cân bằng ẩn số",
                                subtitle: "Tìm x qua cân thăng bằng & phép ngược",
                                type: .lesson,
                                state: .current,
                                isPremiumOnly: false,
                                xpReward: 40,
                                horizontalOffset: 0.0,
                                interactiveSteps: makeToan1Node1Steps()
                            ),
                            ICPLessonNode(
                                id: "toan1-n2",
                                slug: "day-so-ky-dieu",
                                title: "Dãy số kỳ diệu",
                                subtitle: "Khám phá quy luật ẩn sau các con số",
                                type: .practice,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 45,
                                horizontalOffset: -0.4,
                                interactiveSteps: makeToan1Node2Steps()
                            ),
                            ICPLessonNode(
                                id: "toan1-n3",
                                slug: "meo-tinh-nham",
                                title: "Mẹo tính nhẩm nhanh",
                                subtitle: "Nhân nhẩm 11, 25, 99 và phần trăm",
                                type: .checkpoint,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 50,
                                horizontalOffset: 0.38,
                                interactiveSteps: makeToan1Node3Steps()
                            )
                        ]
                    )
                ]
            ),

            // MARK: - 2. Toán học (Course 2)
            CourseSummary(
                id: "course-toan-hinh-hoc-quy-luat",
                slug: "toan-hinh-hoc-quy-luat",
                title: "Hình học & Xác suất vui",
                subtitle: "Góc, Pitago, diện tích ghép hình và xác suất đời thường",
                category: "Toán học",
                difficultyAndCategoryName: "Trực quan · Toán học",
                colorScheme: .pink,
                imageName: "x.squareroot",
                percentComplete: 0.0,
                courseLengthDescription: "3 chặng · 12 câu luyện não",
                isPremium: false,
                isNew: false,
                isPopular: true,
                isFeatured: false,
                isElective: false,
                chapters: [
                    ICPChapter(
                        id: "toan2-ch1",
                        number: 1,
                        slug: "hinh-va-xac-suat",
                        title: "Không gian & Cơ hội",
                        description: "Tính góc, diện tích thông minh và đếm khả năng xảy ra.",
                        nodes: [
                            ICPLessonNode(
                                id: "toan2-n1",
                                slug: "goc-va-tam-giac",
                                title: "Góc & Tam giác",
                                subtitle: "Tổng góc đa giác và bộ ba Pitago",
                                type: .lesson,
                                state: .current,
                                isPremiumOnly: false,
                                xpReward: 40,
                                horizontalOffset: 0.0,
                                interactiveSteps: makeToan2Node1Steps()
                            ),
                            ICPLessonNode(
                                id: "toan2-n2",
                                slug: "dien-tich-chu-vi",
                                title: "Diện tích & Thể tích",
                                subtitle: "Tỉ lệ hình học và hình khối quen thuộc",
                                type: .practice,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 45,
                                horizontalOffset: -0.4,
                                interactiveSteps: makeToan2Node2Steps()
                            ),
                            ICPLessonNode(
                                id: "toan2-n3",
                                slug: "xac-suat-to-hop",
                                title: "Xác suất & Tổ hợp",
                                subtitle: "Đồng xu, xúc xắc và bài toán đếm",
                                type: .checkpoint,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 50,
                                horizontalOffset: 0.38,
                                interactiveSteps: makeToan2Node3Steps()
                            )
                        ]
                    )
                ]
            ),

            // MARK: - 3. Vật lý (Course 3)
            CourseSummary(
                id: "course-vat-ly-co-hoc-vui",
                slug: "vat-ly-co-hoc-vui",
                title: "Cơ học & Chuyển động",
                subtitle: "Vận tốc, trọng lực, đòn bẩy và năng lượng quanh ta",
                category: "Vật lý",
                difficultyAndCategoryName: "Cơ bản · Vật lý",
                colorScheme: .blue,
                imageName: "atom",
                percentComplete: 0.0,
                courseLengthDescription: "3 chặng · 12 câu luyện não",
                isPremium: false,
                isNew: true,
                isPopular: true,
                isFeatured: true,
                isElective: false,
                chapters: [
                    ICPChapter(
                        id: "ly1-ch1",
                        number: 1,
                        slug: "co-hoc-doi-song",
                        title: "Lực & Chuyển động",
                        description: "Nắm chắc quy luật chuyển động và cân bằng cơ học.",
                        nodes: [
                            ICPLessonNode(
                                id: "ly1-n1",
                                slug: "van-toc-quang-duong",
                                title: "Vận tốc & Quãng đường",
                                subtitle: "Đổi đơn vị và ước lượng khoảng cách",
                                type: .lesson,
                                state: .current,
                                isPremiumOnly: false,
                                xpReward: 40,
                                horizontalOffset: 0.0,
                                interactiveSteps: makeLy1Node1Steps()
                            ),
                            ICPLessonNode(
                                id: "ly1-n2",
                                slug: "luc-va-don-bay",
                                title: "Lực & Đòn bẩy",
                                subtitle: "Định luật Newton, ma sát và quán tính",
                                type: .practice,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 45,
                                horizontalOffset: -0.4,
                                interactiveSteps: makeLy1Node2Steps()
                            ),
                            ICPLessonNode(
                                id: "ly1-n3",
                                slug: "nang-luong-ap-suat",
                                title: "Năng lượng & Áp suất",
                                subtitle: "Động năng, thế năng và lực đẩy Ác-si-mét",
                                type: .checkpoint,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 50,
                                horizontalOffset: 0.38,
                                interactiveSteps: makeLy1Node3Steps()
                            )
                        ]
                    )
                ]
            ),

            // MARK: - 4. Vật lý (Course 4)
            CourseSummary(
                id: "course-vat-ly-dien-quang",
                slug: "vat-ly-dien-quang",
                title: "Điện học, Quang & Nhiệt",
                subtitle: "Định luật Ôm, phản xạ ánh sáng, sóng âm và truyền nhiệt",
                category: "Vật lý",
                difficultyAndCategoryName: "Ứng dụng · Vật lý",
                colorScheme: .blue,
                imageName: "atom",
                percentComplete: 0.0,
                courseLengthDescription: "3 chặng · 12 câu luyện não",
                isPremium: false,
                isNew: false,
                isPopular: false,
                isFeatured: false,
                isElective: false,
                chapters: [
                    ICPChapter(
                        id: "ly2-ch1",
                        number: 1,
                        slug: "dien-quang-nhiet",
                        title: "Dòng điện & Sóng",
                        description: "Giải thích hiện tượng điện, quang và nhiệt trong đời sống.",
                        nodes: [
                            ICPLessonNode(
                                id: "ly2-n1",
                                slug: "mach-dien-dinh-luat-om",
                                title: "Mạch điện & Định luật Ôm",
                                subtitle: "Cường độ dòng điện, điện trở và công suất",
                                type: .lesson,
                                state: .current,
                                isPremiumOnly: false,
                                xpReward: 40,
                                horizontalOffset: 0.0,
                                interactiveSteps: makeLy2Node1Steps()
                            ),
                            ICPLessonNode(
                                id: "ly2-n2",
                                slug: "anh-sang-song-am",
                                title: "Ánh sáng & Sóng âm",
                                subtitle: "Gương phẳng, khúc xạ và truyền âm thanh",
                                type: .practice,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 45,
                                horizontalOffset: -0.4,
                                interactiveSteps: makeLy2Node2Steps()
                            ),
                            ICPLessonNode(
                                id: "ly2-n3",
                                slug: "nhiet-hoc-doi-song",
                                title: "Nhiệt học đời sống",
                                subtitle: "Thang Kelvin, dẫn nhiệt và chuyển thể",
                                type: .checkpoint,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 50,
                                horizontalOffset: 0.38,
                                interactiveSteps: makeLy2Node3Steps()
                            )
                        ]
                    )
                ]
            ),

            // MARK: - 5. Hoá học (Course 5)
            CourseSummary(
                id: "course-hoa-hoc-nguyen-tu",
                slug: "hoa-hoc-nguyen-tu",
                title: "Nguyên tử & Bảng tuần hoàn",
                subtitle: "Cấu tạo hạt, kí hiệu nguyên tố và tính phân tử khối",
                category: "Hoá học",
                difficultyAndCategoryName: "Cơ bản · Hoá học",
                colorScheme: .orange,
                imageName: "flask.fill",
                percentComplete: 0.0,
                courseLengthDescription: "3 chặng · 12 câu luyện não",
                isPremium: false,
                isNew: true,
                isPopular: true,
                isFeatured: true,
                isElective: false,
                chapters: [
                    ICPChapter(
                        id: "hoa1-ch1",
                        number: 1,
                        slug: "the-gioi-vi-mo",
                        title: "Thế giới Nguyên tử",
                        description: "Nhận diện hạt cơ bản, nguyên tố và khối lượng phân tử.",
                        nodes: [
                            ICPLessonNode(
                                id: "hoa1-n1",
                                slug: "hat-nhan-electron",
                                title: "Hạt nhân & Electron",
                                subtitle: "Proton, neutron và điện tích nguyên tử",
                                type: .lesson,
                                state: .current,
                                isPremiumOnly: false,
                                xpReward: 40,
                                horizontalOffset: 0.0,
                                interactiveSteps: makeHoa1Node1Steps()
                            ),
                            ICPLessonNode(
                                id: "hoa1-n2",
                                slug: "bang-tuan-hoan",
                                title: "Bảng tuần hoàn quen thuộc",
                                subtitle: "Kí hiệu nguyên tố và nhóm khí hiếm",
                                type: .practice,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 45,
                                horizontalOffset: -0.4,
                                interactiveSteps: makeHoa1Node2Steps()
                            ),
                            ICPLessonNode(
                                id: "hoa1-n3",
                                slug: "phan-tu-khoi-mol",
                                title: "Phân tử khối & Mol",
                                subtitle: "Tính khối lượng H₂O, CO₂, NaCl và mol",
                                type: .checkpoint,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 50,
                                horizontalOffset: 0.38,
                                interactiveSteps: makeHoa1Node3Steps()
                            )
                        ]
                    )
                ]
            ),

            // MARK: - 6. Hoá học (Course 6)
            CourseSummary(
                id: "course-hoa-hoc-phan-ung",
                slug: "hoa-hoc-phan-ung",
                title: "Phản ứng & Axit - Bazơ",
                subtitle: "Thang đo pH, cân bằng phương trình và hoá học đời sống",
                category: "Hoá học",
                difficultyAndCategoryName: "Thú vị · Hoá học",
                colorScheme: .orange,
                imageName: "flask.fill",
                percentComplete: 0.0,
                courseLengthDescription: "3 chặng · 12 câu luyện não",
                isPremium: false,
                isNew: false,
                isPopular: false,
                isFeatured: false,
                isElective: false,
                chapters: [
                    ICPChapter(
                        id: "hoa2-ch1",
                        number: 1,
                        slug: "phan-ung-quanh-ta",
                        title: "Biến đổi Chất",
                        description: "Nhận biết axit - bazơ, cân bằng hệ số và hiện tượng tự nhiên.",
                        nodes: [
                            ICPLessonNode(
                                id: "hoa2-n1",
                                slug: "thang-ph-quy-tim",
                                title: "Thang pH & Quỳ tím",
                                subtitle: "Phân biệt môi trường axit, trung tính và kiềm",
                                type: .lesson,
                                state: .current,
                                isPremiumOnly: false,
                                xpReward: 40,
                                horizontalOffset: 0.0,
                                interactiveSteps: makeHoa2Node1Steps()
                            ),
                            ICPLessonNode(
                                id: "hoa2-n2",
                                slug: "can-bang-phan-ung",
                                title: "Cân bằng phản ứng",
                                subtitle: "Bảo toàn khối lượng và hệ số phương trình",
                                type: .practice,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 45,
                                horizontalOffset: -0.4,
                                interactiveSteps: makeHoa2Node2Steps()
                            ),
                            ICPLessonNode(
                                id: "hoa2-n3",
                                slug: "hoa-hoc-quanh-ta",
                                title: "Hoá học quanh ta",
                                subtitle: "Không khí, gỉ sắt và phản ứng lên men",
                                type: .checkpoint,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 50,
                                horizontalOffset: 0.38,
                                interactiveSteps: makeHoa2Node3Steps()
                            )
                        ]
                    )
                ]
            ),

            // MARK: - 7. Sinh học (Course 7)
            CourseSummary(
                id: "course-sinh-hoc-te-bao-adn",
                slug: "sinh-hoc-te-bao-adn",
                title: "Tế bào & Mã di truyền",
                subtitle: "Bào quan tế bào, chuỗi xoắn kép ADN và quang hợp",
                category: "Sinh học",
                difficultyAndCategoryName: "Cơ bản · Sinh học",
                colorScheme: .green,
                imageName: "leaf.fill",
                percentComplete: 0.0,
                courseLengthDescription: "3 chặng · 12 câu luyện não",
                isPremium: false,
                isNew: true,
                isPopular: true,
                isFeatured: true,
                isElective: false,
                chapters: [
                    ICPChapter(
                        id: "sinh1-ch1",
                        number: 1,
                        slug: "te-bao-va-di-truyen",
                        title: "Đơn vị Sự sống",
                        description: "Khám phá hoạt động bên trong tế bào và vật chất di truyền.",
                        nodes: [
                            ICPLessonNode(
                                id: "sinh1-n1",
                                slug: "nha-may-te-bao",
                                title: "Nhà máy tế bào",
                                subtitle: "Ti thể, lục lạp, ribosome và thành tế bào",
                                type: .lesson,
                                state: .current,
                                isPremiumOnly: false,
                                xpReward: 40,
                                horizontalOffset: 0.0,
                                interactiveSteps: makeSinh1Node1Steps()
                            ),
                            ICPLessonNode(
                                id: "sinh1-n2",
                                slug: "chuoi-xoan-kep-adn",
                                title: "Chuỗi xoắn kép ADN",
                                subtitle: "Nguyên tắc bổ sung, ARN và nhiễm sắc thể",
                                type: .practice,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 45,
                                horizontalOffset: -0.4,
                                interactiveSteps: makeSinh1Node2Steps()
                            ),
                            ICPLessonNode(
                                id: "sinh1-n3",
                                slug: "quang-hop-ho-hap",
                                title: "Quang hợp & Hô hấp",
                                subtitle: "Diệp lục và dòng năng lượng ở thực vật",
                                type: .checkpoint,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 50,
                                horizontalOffset: 0.38,
                                interactiveSteps: makeSinh1Node3Steps()
                            )
                        ]
                    )
                ]
            ),

            // MARK: - 8. Sinh học (Course 8)
            CourseSummary(
                id: "course-sinh-hoc-co-the-sinh-thai",
                slug: "sinh-hoc-co-the-sinh-thai",
                title: "Cơ thể người & Sinh thái",
                subtitle: "Hệ tuần hoàn, vitamin miễn dịch và chuỗi thức ăn tự nhiên",
                category: "Sinh học",
                difficultyAndCategoryName: "Khám phá · Sinh học",
                colorScheme: .green,
                imageName: "leaf.fill",
                percentComplete: 0.0,
                courseLengthDescription: "3 chặng · 12 câu luyện não",
                isPremium: false,
                isNew: false,
                isPopular: true,
                isFeatured: false,
                isElective: false,
                chapters: [
                    ICPChapter(
                        id: "sinh2-ch1",
                        number: 1,
                        slug: "co-the-va-sinh-quyen",
                        title: "Sự sống Quanh ta",
                        description: "Từ cơ thể người khoẻ mạnh đến lưới thức ăn tự nhiên.",
                        nodes: [
                            ICPLessonNode(
                                id: "sinh2-n1",
                                slug: "co-the-nguoi",
                                title: "Cơ thể người kỳ diệu",
                                subtitle: "Tim, hồng cầu, tiểu não và mạch máu",
                                type: .lesson,
                                state: .current,
                                isPremiumOnly: false,
                                xpReward: 40,
                                horizontalOffset: 0.0,
                                interactiveSteps: makeSinh2Node1Steps()
                            ),
                            ICPLessonNode(
                                id: "sinh2-n2",
                                slug: "dinh-duong-mien-dich",
                                title: "Dinh dưỡng & Miễn dịch",
                                subtitle: "Vitamin, bạch cầu và cơ chế vắc-xin",
                                type: .practice,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 45,
                                horizontalOffset: -0.4,
                                interactiveSteps: makeSinh2Node2Steps()
                            ),
                            ICPLessonNode(
                                id: "sinh2-n3",
                                slug: "chuoi-thuc-an-sinh-quyen",
                                title: "Chuỗi thức ăn & Sinh quyển",
                                subtitle: "Sinh vật sản xuất, phân giải và cộng sinh",
                                type: .checkpoint,
                                state: .available,
                                isPremiumOnly: false,
                                xpReward: 50,
                                horizontalOffset: 0.38,
                                interactiveSteps: makeSinh2Node3Steps()
                            )
                        ]
                    )
                ]
            )
        ]
    }

    // MARK: - Step Builder Helper
    private static func makeStep(
        id: String,
        title: String,
        prompt: String,
        diagram: String,
        hint: String,
        explanation: String,
        options: [(String, Bool)]
    ) -> InteractiveLessonStep {
        let built = options.enumerated().map { idx, pair in
            InteractiveQuestionOption(id: "\(id)-opt-\(idx + 1)", text: pair.0, isCorrect: pair.1)
        }
        return InteractiveLessonStep(
            id: id,
            title: title,
            prompt: prompt,
            visualDiagramText: diagram,
            hint: hint,
            explanation: explanation,
            options: built
        )
    }

    // MARK: - Toán học Steps
    private static func makeToan1Node1Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "toan1-1-s1",
                title: "Cân thăng bằng",
                prompt: "Trên đĩa cân bên trái có 2 túi cá giống nhau và quả cân 4 kg. Đĩa bên phải có quả cân 14 kg. Mỗi túi cá nặng bao nhiêu?",
                diagram: "[ 🐟 + 🐟 + 4 kg ]  ===  [ 14 kg ]",
                hint: "Hãy bớt 4 kg ở cả hai đĩa cân trước để tìm khối lượng của 2 túi cá.",
                explanation: "Bớt 4 kg hai bên còn 2 túi cá = 10 kg, vậy mỗi túi cá nặng 10 : 2 = 5 kg.",
                options: [("5 kg", true), ("6 kg", false), ("7 kg", false), ("10 kg", false)]
            ),
            makeStep(
                id: "toan1-1-s2",
                title: "Triệt tiêu hai vế",
                prompt: "Cho đẳng thức 3x + 5 = 2x + 12. Giá trị của x bằng bao nhiêu?",
                diagram: "[ x  x  x  +5 ]  ===  [ x  x  +12 ]",
                hint: "Bớt 2x ở cả hai vế của đẳng thức.",
                explanation: "Bớt 2x ở hai vế ta được x + 5 = 12, suy ra x = 12 - 5 = 7.",
                options: [("5", false), ("7", true), ("9", false), ("17", false)]
            ),
            makeStep(
                id: "toan1-1-s3",
                title: "Đi ngược phép tính",
                prompt: "Mèo Sakura nghĩ ra một số, đem nhân với 3 rồi trừ đi 4 thì được 17. Số ban đầu là bao nhiêu?",
                diagram: "( ? )  × 3  →  - 4  =  17",
                hint: "Đi ngược từ 17: cộng thêm 4 trước rồi chia cho 3.",
                explanation: "Làm ngược lại: (17 + 4) : 3 = 21 : 3 = 7.",
                options: [("6", false), ("7", true), ("8", false), ("9", false)]
            ),
            makeStep(
                id: "toan1-1-s4",
                title: "Tổng và hiệu",
                prompt: "Tổng hai số bằng 20 và hiệu của chúng bằng 4. Số lớn bằng bao nhiêu?",
                diagram: "a + b = 20   |   a - b = 4",
                hint: "Số lớn bằng (Tổng + Hiệu) chia 2.",
                explanation: "Số lớn = (20 + 4) : 2 = 12 (số bé là 8, kiểm tra 12 + 8 = 20 và 12 - 8 = 4).",
                options: [("8", false), ("10", false), ("12", true), ("16", false)]
            )
        ]
    }

    private static func makeToan1Node2Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "toan1-2-s1",
                title: "Dãy Fibonacci",
                prompt: "Tìm số tiếp theo trong dãy số quen thuộc: 1, 1, 2, 3, 5, 8, ?",
                diagram: "1 → 1 → 2 → 3 → 5 → 8 → [ ? ]",
                hint: "Mỗi số đứng sau bằng tổng của hai số đứng ngay trước nó.",
                explanation: "5 + 8 = 13. Đây là dãy Fibonacci xuất hiện nhiều trong cánh hoa tự nhiên!",
                options: [("11", false), ("12", false), ("13", true), ("15", false)]
            ),
            makeStep(
                id: "toan1-2-s2",
                title: "Bước nhảy tăng dần",
                prompt: "Điền số thích hợp vào dấu hỏi: 2, 6, 12, 20, 30, ?",
                diagram: "2 (+4) 6 (+6) 12 (+8) 20 (+10) 30 (+?) → ?",
                hint: "Khoảng cách giữa các số liên tiếp tăng thêm 2 ở mỗi bước.",
                explanation: "Khoảng cách lần lượt là +4, +6, +8, +10, nên bước tiếp theo là +12: 30 + 12 = 42.",
                options: [("38", false), ("40", false), ("42", true), ("44", false)]
            ),
            makeStep(
                id: "toan1-2-s3",
                title: "Cấp số nhân",
                prompt: "Quan sát dãy số: 3, 6, 12, 24, 48, ?. Số tiếp theo là gì?",
                diagram: "3  ×2→  6  ×2→  12  ×2→  24  ×2→  48  ×2→  ?",
                hint: "Mỗi số gấp đôi số đứng trước nó.",
                explanation: "48 × 2 = 96.",
                options: [("72", false), ("84", false), ("96", true), ("108", false)]
            ),
            makeStep(
                id: "toan1-2-s4",
                title: "Dãy số chính phương",
                prompt: "Số tiếp theo của dãy 1, 4, 9, 16, 25, ? là bao nhiêu?",
                diagram: "1²   2²   3²   4²   5²   6² = ?",
                hint: "Đây là bình phương của các số tự nhiên 1, 2, 3, 4, 5...",
                explanation: "6² = 6 × 6 = 36.",
                options: [("32", false), ("35", false), ("36", true), ("49", false)]
            )
        ]
    }

    private static func makeToan1Node3Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "toan1-3-s1",
                title: "Mẹo nhân với 11",
                prompt: "Tính nhẩm nhanh tích của 34 × 11:",
                diagram: "34 × 11  =  3 [ 3 + 4 ] 4",
                hint: "Tách 3 và 4 ra hai bên, đặt tổng 3 + 4 vào chính giữa.",
                explanation: "3 + 4 = 7 đặt vào giữa 3 và 4 ta được kết quả 374.",
                options: [("364", false), ("374", true), ("384", false), ("434", false)]
            ),
            makeStep(
                id: "toan1-3-s2",
                title: "Ghép cặp tròn trăm",
                prompt: "Tính nhanh giá trị biểu thức: 25 × 24",
                diagram: "25 × 24  =  25 × (4 × 6)  =  (25 × 4) × 6",
                hint: "Nhớ rằng 25 × 4 = 100.",
                explanation: "Tách 24 = 4 × 6 rồi nhóm (25 × 4) × 6 = 100 × 6 = 600.",
                options: [("500", false), ("550", false), ("600", true), ("650", false)]
            ),
            makeStep(
                id: "toan1-3-s3",
                title: "Phần trăm nhanh",
                prompt: "15% của 200 bằng bao nhiêu?",
                diagram: "15% × 200  =  (15 / 100) × 200",
                hint: "15% nghĩa là cứ 100 phần thì lấy 15 phần.",
                explanation: "Với 100 thì được 15, nên với 200 (gấp đôi) ta được 15 × 2 = 30.",
                options: [("20", false), ("25", false), ("30", true), ("35", false)]
            ),
            makeStep(
                id: "toan1-3-s4",
                title: "Nhân nhẩm với 99",
                prompt: "Tính nhẩm nhanh: 99 × 7",
                diagram: "99 × 7  =  (100 - 1) × 7",
                hint: "Lấy 100 × 7 rồi trừ đi 1 × 7.",
                explanation: "100 × 7 - 7 = 700 - 7 = 693.",
                options: [("683", false), ("693", true), ("697", false), ("703", false)]
            )
        ]
    }

    private static func makeToan2Node1Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "toan2-1-s1",
                title: "Tổng 3 góc tam giác",
                prompt: "Một tam giác có hai góc lần lượt là 45° và 65°. Góc còn lại bằng bao nhiêu?",
                diagram: "∠A + ∠B + ∠C = 180°  |  45° + 65° + ? = 180°",
                hint: "Tổng 3 góc trong mọi tam giác phẳng luôn bằng 180°.",
                explanation: "Góc còn lại = 180° - (45° + 65°) = 180° - 110° = 70°.",
                options: [("60°", false), ("70°", true), ("75°", false), ("80°", false)]
            ),
            makeStep(
                id: "toan2-1-s2",
                title: "Bộ ba Pitago",
                prompt: "Tam giác vuông có hai cạnh góc vuông dài 3 cm và 4 cm. Độ dài cạnh huyền là?",
                diagram: "c² = a² + b²  =  3² + 4²",
                hint: "Tính 3² + 4² rồi lấy căn bậc hai.",
                explanation: "c² = 9 + 16 = 25, suy ra cạnh huyền c = 5 cm (bộ ba Pitago 3-4-5).",
                options: [("5 cm", true), ("6 cm", false), ("7 cm", false), ("12 cm", false)]
            ),
            makeStep(
                id: "toan2-1-s3",
                title: "Tổng góc ngũ giác",
                prompt: "Tổng số đo các góc trong của một hình ngũ giác (5 cạnh) bằng bao nhiêu?",
                diagram: "Tổng góc = (n - 2) × 180°   (với n = 5)",
                hint: "Ngũ giác có thể chia thành 3 tam giác không giao nhau.",
                explanation: "Với n = 5: (5 - 2) × 180° = 3 × 180° = 540°.",
                options: [("360°", false), ("450°", false), ("540°", true), ("720°", false)]
            ),
            makeStep(
                id: "toan2-1-s4",
                title: "Góc trên mặt đồng hồ",
                prompt: "Lúc 3 giờ đúng, góc nhỏ tạo bởi kim giờ và kim phút là bao nhiêu độ?",
                diagram: "12 giờ = 360°  →  1 giờ = 30°  |  3 giờ = ?",
                hint: "Từ số 12 đến số 3 chiếm 1/4 vòng tròn đồng hồ.",
                explanation: "1/4 của 360° (hoặc 3 × 30°) bằng đúng 90° (góc vuông).",
                options: [("60°", false), ("90°", true), ("120°", false), ("180°", false)]
            )
        ]
    }

    private static func makeToan2Node2Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "toan2-2-s1",
                title: "Từ chu vi ra diện tích",
                prompt: "Một hình vuông có chu vi 24 cm. Diện tích hình vuông đó là bao nhiêu?",
                diagram: "Chu vi = 4 × cạnh = 24 cm  →  S = cạnh²",
                hint: "Tìm độ dài 1 cạnh trước bằng cách lấy chu vi chia cho 4.",
                explanation: "Cạnh hình vuông là 24 : 4 = 6 cm, vậy diện tích là 6 × 6 = 36 cm².",
                options: [("24 cm²", false), ("30 cm²", false), ("36 cm²", true), ("48 cm²", false)]
            ),
            makeStep(
                id: "toan2-2-s2",
                title: "Diện tích hình thang",
                prompt: "Hình thang có hai đáy 6 cm và 10 cm, chiều cao 4 cm. Diện tích hình thang là?",
                diagram: "S = (đáy lớn + đáy bé) × cao / 2",
                hint: "Tính trung bình cộng hai đáy rồi nhân với chiều cao.",
                explanation: "S = (6 + 10) × 4 / 2 = 16 × 2 = 32 cm².",
                options: [("16 cm²", false), ("24 cm²", false), ("32 cm²", true), ("64 cm²", false)]
            ),
            makeStep(
                id: "toan2-2-s3",
                title: "Phóng to hình tròn",
                prompt: "Nếu tăng bán kính hình tròn lên gấp 2 lần thì diện tích hình tròn tăng lên mấy lần?",
                diagram: "S = π × r²   →   S' = π × (2r)²",
                hint: "Chú ý bán kính r nằm ở dạng bình phương (r²).",
                explanation: "S' = π × (2r)² = 4 × πr² = 4S, nên diện tích tăng gấp 4 lần.",
                options: [("2 lần", false), ("3 lần", false), ("4 lần", true), ("8 lần", false)]
            ),
            makeStep(
                id: "toan2-2-s4",
                title: "Thể tích lập phương",
                prompt: "Một khối rubik hình lập phương có cạnh 3 cm. Thể tích của khối là?",
                diagram: "V = a × a × a  (với a = 3 cm)",
                hint: "Thể tích hình lập phương bằng lập phương độ dài cạnh.",
                explanation: "V = 3 × 3 × 3 = 27 cm³.",
                options: [("9 cm³", false), ("18 cm³", false), ("27 cm³", true), ("54 cm³", false)]
            )
        ]
    }

    private static func makeToan2Node3Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "toan2-3-s1",
                title: "Tung hai đồng xu",
                prompt: "Khi tung 2 đồng xu đồng chất, xác suất để có ít nhất 1 mặt Ngửa (N) là bao nhiêu?",
                diagram: "Không gian mẫu: { NN, NS, SN, SS }",
                hint: "Chỉ có duy nhất 1 trường hợp không có mặt Ngửa nào (SS).",
                explanation: "Trong 4 kết quả đồng khả năng (NN, NS, SN, SS), có 3 kết quả chứa mặt Ngửa → 3/4 (75%).",
                options: [("25% (1/4)", false), ("50% (1/2)", false), ("75% (3/4)", true), ("100% (1)", false)]
            ),
            makeStep(
                id: "toan2-3-s2",
                title: "Gieo xúc xắc",
                prompt: "Gieo một con xúc xắc 6 mặt cân đối. Xác suất để xuất hiện mặt có số chấm chẵn là?",
                diagram: "Mặt xúc xắc: { 1, 2, 3, 4, 5, 6 }",
                hint: "Đếm xem có bao nhiêu số chẵn từ 1 đến 6.",
                explanation: "Có 3 số chẵn là {2, 4, 6} trên tổng 6 mặt, xác suất là 3/6 = 1/2.",
                options: [("1/6", false), ("1/3", false), ("1/2", true), ("2/3", false)]
            ),
            makeStep(
                id: "toan2-3-s3",
                title: "Bài toán chạm mũi mèo",
                prompt: "5 chú mèo gặp nhau dưới tán hoa anh đào. Mỗi chú mèo chạm mũi chào mỗi bạn khác đúng 1 lần. Có tất cả bao nhiêu cái chạm mũi?",
                diagram: "Số cặp = n × (n - 1) / 2   (với n = 5)",
                hint: "Mỗi chú mèo chào 4 bạn khác, nhưng nhớ chia 2 vì mỗi cặp bị đếm 2 lần.",
                explanation: "Số cái chạm mũi = 5 × 4 / 2 = 10 lần.",
                options: [("5", false), ("10", true), ("15", false), ("20", false)]
            ),
            makeStep(
                id: "toan2-3-s4",
                title: "Xếp chữ số",
                prompt: "Từ 3 chữ số 1, 2, 3 có thể lập được bao nhiêu số có 3 chữ số khác nhau?",
                diagram: "Vị trí 1 (3 cách) × Vị trí 2 (2 cách) × Vị trí 3 (1 cách)",
                hint: "Chữ số hàng trăm có 3 lựa chọn, hàng chục còn 2, hàng đơn vị còn 1.",
                explanation: "3! = 3 × 2 × 1 = 6 số (123, 132, 213, 231, 312, 321).",
                options: [("3", false), ("6", true), ("9", false), ("27", false)]
            )
        ]
    }

    // MARK: - Vật lý Steps
    private static func makeLy1Node1Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "ly1-1-s1",
                title: "Công thức vận tốc",
                prompt: "Một đoàn tàu chạy đều quãng đường 120 km trong 2 giờ. Vận tốc của đoàn tàu là?",
                diagram: "v = s / t  =  120 km / 2 h",
                hint: "Vận tốc bằng quãng đường chia cho thời gian đi hết quãng đường đó.",
                explanation: "v = 120 : 2 = 60 km/h.",
                options: [("40 km/h", false), ("50 km/h", false), ("60 km/h", true), ("240 km/h", false)]
            ),
            makeStep(
                id: "ly1-1-s2",
                title: "Đổi đơn vị vận tốc",
                prompt: "Đổi vận tốc 36 km/h sang đơn vị m/s ta được giá trị nào?",
                diagram: "1 km = 1000 m   |   1 giờ = 3600 giây",
                hint: "Mẹo nhanh: lấy số km/h chia cho 3,6.",
                explanation: "36 km/h = 36.000 m / 3.600 s = 10 m/s.",
                options: [("5 m/s", false), ("10 m/s", true), ("12 m/s", false), ("36 m/s", false)]
            ),
            makeStep(
                id: "ly1-1-s3",
                title: "Đo khoảng cách tia sét",
                prompt: "Âm thanh truyền trong không khí với tốc độ khoảng 340 m/s. Sau khi thấy tia chớp 3 giây mới nghe tiếng sấm, cơn giông cách bạn khoảng bao xa?",
                diagram: "s = v × t  =  340 m/s × 3 s",
                hint: "Ánh sáng truyền gần như tức thời, nên thời gian 3 giây là của âm thanh.",
                explanation: "Quãng đường âm thanh đi được là 340 × 3 = 1020 m (khoảng 1 km).",
                options: [("340 m", false), ("680 m", false), ("1020 m", true), ("1360 m", false)]
            ),
            makeStep(
                id: "ly1-1-s4",
                title: "Trên Mặt Trăng",
                prompt: "Lực hấp dẫn trên Mặt Trăng chỉ bằng khoảng 1/6 Trái Đất. Khi đưa một phi hành gia lên Mặt Trăng, đại lượng nào KHÔNG thay đổi?",
                diagram: "Trái Đất (g ≈ 9,8 m/s²)  →  Mặt Trăng (g ≈ 1,6 m/s²)",
                hint: "Phân biệt giữa lượng vật chất cấu tạo nên vật và lực hút tác dụng lên vật.",
                explanation: "Khối lượng đo lượng vật chất nên không đổi; chỉ trọng lượng (P = m·g) giảm 6 lần.",
                options: [("Trọng lượng", false), ("Khối lượng", true), ("Áp lực lên mặt đất", false), ("Lực hút hấp dẫn", false)]
            )
        ]
    }

    private static func makeLy1Node2Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "ly1-2-s1",
                title: "Định luật II Newton",
                prompt: "Một chiếc xe đồ chơi khối lượng 4 kg chịu tác dụng của hợp lực 12 N. Gia tốc của xe bằng bao nhiêu?",
                diagram: "F = m × a   →   a = F / m",
                hint: "Chia độ lớn lực F cho khối lượng m.",
                explanation: "a = 12 N / 4 kg = 3 m/s².",
                options: [("2 m/s²", false), ("3 m/s²", true), ("8 m/s²", false), ("48 m/s²", false)]
            ),
            makeStep(
                id: "ly1-2-s2",
                title: "Cân bằng đòn bẩy",
                prompt: "Trên thanh đòn bẩy cân bằng, bên trái đặt vật nặng 10 N cách điểm tựa 2 m. Ở bên phải cách điểm tựa 4 m, cần tác dụng lực hướng xuống bao nhiêu?",
                diagram: "F₁ × d₁ = F₂ × d₂   |   10 N × 2 m = F₂ × 4 m",
                hint: "Cánh tay đòn dài gấp đôi thì lực cần thiết giảm đi một nửa.",
                explanation: "F₂ = (10 × 2) / 4 = 5 N.",
                options: [("2,5 N", false), ("5 N", true), ("10 N", false), ("20 N", false)]
            ),
            makeStep(
                id: "ly1-2-s3",
                title: "Vai trò của ma sát",
                prompt: "Vì sao bề mặt lốp xe ô tô và xe máy luôn có các rãnh khía sâu?",
                diagram: "Bánh xe + Mặt đường  →  Ma sát nghỉ / trượt",
                hint: "Điều gì giúp xe không bị trượt bánh khi phanh hoặc đi trời mưa?",
                explanation: "Các rãnh giúp thoát nước và tăng ma sát bám đường, giúp xe phanh và chuyển hướng an toàn.",
                options: [
                    ("Giảm khối lượng của lốp xe", false),
                    ("Tăng ma sát bám đường", true),
                    ("Giảm áp suất không khí trong lốp", false),
                    ("Triệt tiêu hoàn toàn trọng lực", false)
                ]
            ),
            makeStep(
                id: "ly1-2-s4",
                title: "Quán tính chuyển động",
                prompt: "Khi xe buýt đang chạy thẳng nhanh mà phanh gấp, hành khách có xu hướng ngả người về phía trước do đâu?",
                diagram: "Xe dừng đột ngột  |  Cơ thể vẫn giữ vận tốc cũ",
                hint: "Mọi vật có xu hướng bảo toàn trạng thái chuyển động ban đầu của mình.",
                explanation: "Do quán tính, phần thân trên vẫn tiếp tục chuyển động về phía trước khi chân đã dừng theo sàn xe.",
                options: [("Lực ma sát", false), ("Lực đàn hồi", false), ("Quán tính", true), ("Lực đẩy Ác-si-mét", false)]
            )
        ]
    }

    private static func makeLy1Node3Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "ly1-3-s1",
                title: "Chuyển hoá cơ năng",
                prompt: "Khi bạn tung một quả bóng thẳng đứng lên cao (bỏ qua lực cản), năng lượng của bóng chuyển hoá như thế nào trong lúc đi lên?",
                diagram: "Đi lên:  Vận tốc giảm (v ↓)  |  Độ cao tăng (h ↑)",
                hint: "Vận tốc liên quan tới động năng, còn độ cao liên quan tới thế năng.",
                explanation: "Bóng chậm dần nên động năng giảm và chuyển hoá thành thế năng trọng trường tăng dần.",
                options: [
                    ("Thế năng → Quang năng", false),
                    ("Động năng → Thế năng", true),
                    ("Nhiệt năng → Động năng", false),
                    ("Hoá năng → Thế năng", false)
                ]
            ),
            makeStep(
                id: "ly1-3-s2",
                title: "Tính thế năng trọng trường",
                prompt: "Một chậu hoa nặng 2 kg đặt trên ban công cao 5 m (lấy g = 10 m/s²). Thế năng trọng trường của chậu hoa là?",
                diagram: "Wt = m × g × h  =  2 × 10 × 5",
                hint: "Nhân khối lượng (kg), gia tốc trọng trường (m/s²) và độ cao (m).",
                explanation: "Wt = 2 × 10 × 5 = 100 J (Jun).",
                options: [("10 J", false), ("20 J", false), ("50 J", false), ("100 J", true)]
            ),
            makeStep(
                id: "ly1-3-s3",
                title: "Áp suất mũi đinh",
                prompt: "Tại sao đầu mũi đinh luôn được mài thật nhọn?",
                diagram: "p = F / S   (F: áp lực, S: diện tích bị ép)",
                hint: "Khi diện tích tiếp xúc S càng nhỏ với cùng lực đóng F thì p thay đổi ra sao?",
                explanation: "Giảm diện tích tiếp xúc giúp tăng áp suất rất lớn, làm đinh dễ dàng xuyên qua gỗ.",
                options: [
                    ("Giảm diện tích tiếp xúc để tăng áp suất", true),
                    ("Tăng diện tích để giảm lực đóng", false),
                    ("Làm tăng trọng lượng của đinh", false),
                    ("Giảm khối lượng riêng của sắt", false)
                ]
            ),
            makeStep(
                id: "ly1-3-s4",
                title: "Lực đẩy Ác-si-mét",
                prompt: "Thả một khối gỗ nổi yên trên mặt hồ. Độ lớn lực đẩy Ác-si-mét tác dụng lên khối gỗ bằng đại lượng nào?",
                diagram: "FA = d_lỏng × V_chìm",
                hint: "Lực đẩy phụ thuộc vào thể tích phần chất lỏng bị vật chiếm chỗ.",
                explanation: "Theo định luật Ác-si-mét, lực đẩy bằng đúng trọng lượng của phần chất lỏng bị vật chiếm chỗ.",
                options: [
                    ("Áp suất khí quyển trên mặt hồ", false),
                    ("Trọng lượng phần nước bị chiếm chỗ", true),
                    ("Thể tích toàn bộ khối gỗ", false),
                    ("Nhiệt độ của nước hồ", false)
                ]
            )
        ]
    }

    private static func makeLy2Node1Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "ly2-1-s1",
                title: "Định luật Ôm",
                prompt: "Đặt hiệu điện thế U = 12 V vào hai đầu một điện trở R = 4 Ω. Cường độ dòng điện I chạy qua điện trở là?",
                diagram: "I = U / R  =  12 V / 4 Ω",
                hint: "Chia hiệu điện thế U cho điện trở R.",
                explanation: "I = 12 / 4 = 3 A.",
                options: [("2 A", false), ("3 A", true), ("8 A", false), ("48 A", false)]
            ),
            makeStep(
                id: "ly2-1-s2",
                title: "Mắc nối tiếp",
                prompt: "Hai điện trở R₁ = 6 Ω và R₂ = 4 Ω mắc NỐI TIẾP với nhau. Điện trở tương đương của đoạn mạch bằng?",
                diagram: "---[ R₁ = 6 Ω ]---[ R₂ = 4 Ω ]---",
                hint: "Trong mạch nối tiếp, điện trở tương đương bằng tổng các điện trở thành phần.",
                explanation: "R_tđ = R₁ + R₂ = 6 + 4 = 10 Ω.",
                options: [("2,4 Ω", false), ("5 Ω", false), ("10 Ω", true), ("24 Ω", false)]
            ),
            makeStep(
                id: "ly2-1-s3",
                title: "Công suất điện",
                prompt: "Một bóng đèn ghi 220 V - 44 W hoạt động bình thường ở hiệu điện thế 220 V. Cường độ dòng điện qua đèn là?",
                diagram: "P = U × I   →   I = P / U",
                hint: "Lấy công suất P chia cho hiệu điện thế U.",
                explanation: "I = 44 / 220 = 0,2 A.",
                options: [("0,2 A", true), ("0,5 A", false), ("2 A", false), ("5 A", false)]
            ),
            makeStep(
                id: "ly2-1-s4",
                title: "Đơn vị điện học",
                prompt: "Trong hệ đo lường quốc tế SI, đơn vị đo điện trở là gì?",
                diagram: "U (Vôn)  |  I (Ampe)  |  R (?)",
                hint: "Đơn vị này được đặt theo tên nhà vật lý người Đức Georg Ohm.",
                explanation: "Điện trở được đo bằng Ôm (kí hiệu Ω).",
                options: [("Vôn (V)", false), ("Ampe (A)", false), ("Ôm (Ω)", true), ("Oát (W)", false)]
            )
        ]
    }

    private static func makeLy2Node2Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "ly2-2-s1",
                title: "Phản xạ gương phẳng",
                prompt: "Chiếu một tia sáng tới gương phẳng với góc tới bằng 35°. Góc phản xạ có giá trị là?",
                diagram: "Tia tới (35°) ↘  |N|  ↗ Tia phản xạ (?)",
                hint: "Nhớ định luật phản xạ ánh sáng: góc phản xạ luôn bằng góc tới.",
                explanation: "Góc phản xạ i' = i = 35°.",
                options: [("35°", true), ("55°", false), ("70°", false), ("90°", false)]
            ),
            makeStep(
                id: "ly2-2-s2",
                title: "Chiếc đũa bị gãy",
                prompt: "Khi cắm một chiếc đũa vào cốc nước trong, ta thấy chiếc đũa như bị gãy khúc ở mặt nước. Đây là hiện tượng gì?",
                diagram: "Không khí (n₁)  /  Nước (n₂): Tia sáng đổi hướng",
                hint: "Tia sáng truyền qua mặt phân cách giữa hai môi trường trong suốt khác nhau bị bẻ cong.",
                explanation: "Đó là hiện tượng khúc xạ ánh sáng do tốc độ ánh sáng trong nước khác trong không khí.",
                options: [("Phản xạ toàn phần", false), ("Tán sắc ánh sáng", false), ("Khúc xạ ánh sáng", true), ("Giao thoa ánh sáng", false)]
            ),
            makeStep(
                id: "ly2-2-s3",
                title: "Môi trường truyền âm",
                prompt: "Sóng âm KHÔNG thể truyền qua môi trường nào sau đây?",
                diagram: "Âm thanh = Dao động cơ học của các hạt vật chất",
                hint: "Nơi nào hoàn toàn trống rỗng, không có phân tử khí, lỏng hay rắn để rung động?",
                explanation: "Chân không không có hạt vật chất nên sóng âm không thể truyền qua được.",
                options: [("Không khí", false), ("Nước biển", false), ("Thanh thép", false), ("Chân không", true)]
            ),
            makeStep(
                id: "ly2-2-s4",
                title: "Tán sắc cầu vồng",
                prompt: "Ánh sáng mặt trời (ánh sáng trắng) khi đi qua lăng kính tách thành dải màu cầu vồng liên tục có mấy màu chính từ Đỏ đến Tím?",
                diagram: "Ánh sáng trắng → [ Lăng kính ] → Đỏ · Cam · Vàng · Lục · Lam · Chàm · Tím",
                hint: "Đếm dải 7 sắc cầu vồng cổ điển do Newton mô tả.",
                explanation: "Dải cầu vồng gồm 7 màu chính: Đỏ, Cam, Vàng, Lục, Lam, Chàm, Tím.",
                options: [("3 màu", false), ("5 màu", false), ("7 màu", true), ("12 màu", false)]
            )
        ]
    }

    private static func makeLy2Node3Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "ly2-3-s1",
                title: "Nhiệt độ sôi chuẩn",
                prompt: "Ở áp suất 1 atm, nước tinh khiết sôi ở 100°C. Nhiệt độ này tương ứng với bao nhiêu Kelvin (K)?",
                diagram: "T (K)  ≈  t (°C) + 273",
                hint: "Cộng thêm 273 vào giá trị độ Celsius.",
                explanation: "100 + 273 = 373 K.",
                options: [("100 K", false), ("273 K", false), ("373 K", true), ("473 K", false)]
            ),
            makeStep(
                id: "ly2-3-s2",
                title: "Chiếc thìa nóng lên",
                prompt: "Đặt một chiếc thìa inox vào cốc trà nóng, lát sau tay cầm cũng nóng lên. Nhiệt truyền dọc theo thân thìa chủ yếu bằng cách nào?",
                diagram: "Đầu thìa (nóng) ──→ Thân kim loại ──→ Cán thìa",
                hint: "Kim loại truyền nhiệt rất tốt từ hạt này sang hạt khác.",
                explanation: "Trong chất rắn (đặc biệt là kim loại), truyền nhiệt diễn ra chủ yếu qua hình thức dẫn nhiệt.",
                options: [("Dẫn nhiệt", true), ("Đối lưu", false), ("Bức xạ nhiệt", false), ("Sự ngưng tụ", false)]
            ),
            makeStep(
                id: "ly2-3-s3",
                title: "Nở vì nhiệt",
                prompt: "Vì sao hầu hết vật rắn lại nở ra khi nhiệt độ tăng lên?",
                diagram: "Tăng nhiệt độ → Động năng phân tử tăng",
                hint: "Các nguyên tử trong vật rắn không đứng yên mà luôn dao động quanh vị trí cân bằng.",
                explanation: "Khi nóng lên, các phân tử/nguyên tử dao động mạnh hơn nên khoảng cách trung bình giữa chúng tăng lên.",
                options: [
                    ("Số lượng nguyên tử tự sinh thêm", false),
                    ("Các hạt dao động mạnh và cách xa nhau hơn", true),
                    ("Khối lượng của vật tăng lên", false),
                    ("Áp suất khí quyển kéo vật giãn ra", false)
                ]
            ),
            makeStep(
                id: "ly2-3-s4",
                title: "Chuyển thể chất lỏng",
                prompt: "Quá trình nước chuyển từ thể lỏng sang thể hơi ngay tại mặt thoáng ở bất kỳ nhiệt độ nào gọi là gì?",
                diagram: "Nước (lỏng)  ──→  Hơi nước (khí)",
                hint: "Ví dụ như quần áo ướt phơi ngoài nắng gió dần khô lại.",
                explanation: "Đó là sự bay hơi (khác với sự sôi chỉ xảy ra ở nhiệt độ sôi và trong cả lòng chất lỏng).",
                options: [("Sự ngưng tụ", false), ("Sự đông đặc", false), ("Sự nóng chảy", false), ("Sự bay hơi", true)]
            )
        ]
    }

    // MARK: - Hoá học Steps
    private static func makeHoa1Node1Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "hoa1-1-s1",
                title: "Cấu tạo hạt nhân",
                prompt: "Hạt nhân ở trung tâm nguyên tử được cấu tạo từ hai loại hạt cơ bản nào?",
                diagram: "[ Lớp vỏ: e⁻ ]  ←  ( Hạt nhân: ? + ? )",
                hint: "Một hạt mang điện dương (+) và một hạt không mang điện (0).",
                explanation: "Hạt nhân gồm proton (mang điện dương) và neutron (không mang điện).",
                options: [
                    ("Proton và Electron", false),
                    ("Proton và Neutron", true),
                    ("Electron và Neutron", false),
                    ("Chỉ có Electron", false)
                ]
            ),
            makeStep(
                id: "hoa1-1-s2",
                title: "Trung hoà điện tích",
                prompt: "Một nguyên tử trung hoà về điện luôn có số lượng của hai hạt nào bằng nhau?",
                diagram: "Điện tích (+1) × số p  +  (-1) × số e  =  0",
                hint: "Tổng điện tích dương của hạt nhân phải cân bằng với tổng điện tích âm ở lớp vỏ.",
                explanation: "Trong nguyên tử trung hoà, số proton luôn bằng số electron.",
                options: [
                    ("Số proton = số neutron", false),
                    ("Số proton = số electron", true),
                    ("Số neutron = số electron", false),
                    ("Ba loại hạt luôn có số lượng bằng nhau", false)
                ]
            ),
            makeStep(
                id: "hoa1-1-s3",
                title: "Số hiệu nguyên tử",
                prompt: "Nguyên tố Cacbon (C) có số hiệu nguyên tử Z = 6. Hạt nhân nguyên tử Cacbon có bao nhiêu proton?",
                diagram: "₆C  (Số hiệu nguyên tử Z = 6)",
                hint: "Số hiệu nguyên tử Z chính là số đơn vị điện tích hạt nhân.",
                explanation: "Số hiệu nguyên tử Z = 6 nghĩa là nguyên tử Cacbon có đúng 6 proton trong hạt nhân.",
                options: [("4", false), ("6", true), ("12", false), ("18", false)]
            ),
            makeStep(
                id: "hoa1-1-s4",
                title: "Hạt mang điện âm",
                prompt: "Loại hạt nào mang điện tích âm (-) và chuyển động xung quanh hạt nhân nguyên tử?",
                diagram: "p (+1)  |  n (0)  |  ? (-1)",
                hint: "Kí hiệu thường viết là e⁻.",
                explanation: "Electron là hạt mang điện tích âm tạo nên lớp vỏ nguyên tử.",
                options: [("Proton", false), ("Neutron", false), ("Electron", true), ("Hạt nhân", false)]
            )
        ]
    }

    private static func makeHoa1Node2Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "hoa1-2-s1",
                title: "Kí hiệu nguyên tố Sắt",
                prompt: "Trong bảng tuần hoàn hoá học, kí hiệu của nguyên tố Sắt là gì?",
                diagram: "Tên Latinh: Ferrum  →  Kí hiệu: ?",
                hint: "Bắt nguồn từ chữ Ferrum trong tiếng Latinh.",
                explanation: "Sắt có kí hiệu hoá học là Fe (nhóm VIII B, chu kì 4).",
                options: [("S", false), ("Fe", true), ("Ag", false), ("Au", false)]
            ),
            makeStep(
                id: "hoa1-2-s2",
                title: "Cặp kim loại kiềm",
                prompt: "Hai kí hiệu hoá học \"Na\" và \"K\" lần lượt biểu diễn hai nguyên tố nào?",
                diagram: "Na (Z = 11)   &   K (Z = 19)",
                hint: "Cả hai đều là kim loại kiềm thuộc nhóm IA (tên Latinh Natrium và Kalium).",
                explanation: "Na là Natri và K là Kali.",
                options: [
                    ("Natri và Kali", true),
                    ("Nitơ và Canxi", false),
                    ("Neon và Kẽm", false),
                    ("Nhôm và Đồng", false)
                ]
            ),
            makeStep(
                id: "hoa1-2-s3",
                title: "Kim loại lỏng",
                prompt: "Kim loại duy nhất tồn tại ở trạng thái lỏng ở nhiệt độ phòng (25°C) là nguyên tố nào?",
                diagram: "Nhiệt kế truyền thống  |  Nhiệt độ nóng chảy: -38,8°C",
                hint: "Kí hiệu hoá học của nó là Hg.",
                explanation: "Thuỷ ngân (Hg) là kim loại duy nhất ở thể lỏng trong điều kiện nhiệt độ thường.",
                options: [("Chì (Pb)", false), ("Nhôm (Al)", false), ("Thuỷ ngân (Hg)", true), ("Bạc (Ag)", false)]
            ),
            makeStep(
                id: "hoa1-2-s4",
                title: "Nhóm nguyên tố bền vững",
                prompt: "Các nguyên tố Heli (He), Neon (Ne), Argon (Ar) có lớp vỏ electron ngoài cùng bão hoà nên rất bền, hầu như không phản ứng. Chúng thuộc nhóm nào?",
                diagram: "Nhóm VIIIA:  He, Ne, Ar, Kr, Xe",
                hint: "Trong khí quyển chúng chỉ tồn tại một mình từng nguyên tử đơn lẻ.",
                explanation: "Đó là nhóm Khí hiếm (Noble gases).",
                options: [("Kim loại kiềm", false), ("Halogen", false), ("Khí hiếm", true), ("Kim loại kiềm thổ", false)]
            )
        ]
    }

    private static func makeHoa1Node3Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "hoa1-3-s1",
                title: "Phân tử khối của Nước",
                prompt: "Cho nguyên tử khối H = 1 và O = 16. Phân tử khối của nước (H₂O) bằng bao nhiêu?",
                diagram: "M(H₂O) = 2 × M(H) + 1 × M(O)",
                hint: "Một phân tử nước có 2 nguyên tử H và 1 nguyên tử O.",
                explanation: "M(H₂O) = 2 × 1 + 16 = 18 đvC (g/mol).",
                options: [("17", false), ("18", true), ("20", false), ("34", false)]
            ),
            makeStep(
                id: "hoa1-3-s2",
                title: "Phân tử khối của CO₂",
                prompt: "Cho C = 12 và O = 16. Phân tử khối của khí cacbonic (CO₂) là?",
                diagram: "M(CO₂) = 12 + 2 × 16",
                hint: "Cộng 12 với hai lần 16.",
                explanation: "M(CO₂) = 12 + 32 = 44 g/mol.",
                options: [("28", false), ("32", false), ("44", true), ("56", false)]
            ),
            makeStep(
                id: "hoa1-3-s3",
                title: "Muối ăn NaCl",
                prompt: "Cho Na = 23 và Cl = 35,5. Phân tử khối của muối ăn (NaCl) bằng bao nhiêu?",
                diagram: "M(NaCl) = 23 + 35,5",
                hint: "Cộng trực tiếp nguyên tử khối của Na và Cl.",
                explanation: "M(NaCl) = 23 + 35,5 = 58,5 g/mol.",
                options: [("48,5", false), ("58,5", true), ("71", false), ("81,5", false)]
            ),
            makeStep(
                id: "hoa1-3-s4",
                title: "Hằng số Avogadro",
                prompt: "1 mol bất kỳ chất nào đều chứa xấp xỉ bao nhiêu hạt (nguyên tử hoặc phân tử)?",
                diagram: "1 mol  =  N_A hạt",
                hint: "Con số nổi tiếng 6,02 nhân 10 mũ hai mươi mấy?",
                explanation: "1 mol chứa N_A ≈ 6,02 × 10²³ hạt.",
                options: [("6,02 × 10²⁰", false), ("6,02 × 10²³", true), ("3,14 × 10²³", false), ("1,00 × 10²⁴", false)]
            )
        ]
    }

    private static func makeHoa2Node1Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "hoa2-1-s1",
                title: "Thang đo pH",
                prompt: "Ở 25°C, một dung dịch có giá trị pH = 7 thuộc môi trường nào?",
                diagram: "Axit (< 7)  ←──  pH = 7  ──→  Bazơ (> 7)",
                hint: "Nước tinh khiết nằm đúng ở mốc giữa thang pH 0–14.",
                explanation: "pH = 7 là môi trường trung tính (không có tính axit hay bazơ).",
                options: [("Axit mạnh", false), ("Trung tính", true), ("Bazơ yếu", false), ("Bazơ mạnh", false)]
            ),
            makeStep(
                id: "hoa2-1-s2",
                title: "Quỳ tím gặp nước chanh",
                prompt: "Khi nhỏ vài giọt nước cốt chanh (chứa axit citric) lên giấy quỳ tím, giấy đổi sang màu gì?",
                diagram: "Axit + Quỳ tím  ──→  ?",
                hint: "Axit làm quỳ tím chuyển sang tông màu nóng, còn bazơ chuyển sang màu xanh.",
                explanation: "Môi trường axit làm giấy quỳ tím hoá đỏ.",
                options: [("Màu đỏ", true), ("Màu xanh", false), ("Không đổi màu", false), ("Màu vàng", false)]
            ),
            makeStep(
                id: "hoa2-1-s3",
                title: "Tính kiềm của xà phòng",
                prompt: "Nước xà phòng và nước vôi trong có tính bazơ (kiềm). Giá trị pH của chúng nằm trong khoảng nào?",
                diagram: "Thang pH:  0  ...  7  ...  14",
                hint: "Kiềm nằm ở nửa bên phải của thang pH.",
                explanation: "Dung dịch bazơ luôn có pH lớn hơn 7.",
                options: [("Bằng 0", false), ("Nhỏ hơn 7", false), ("Bằng 7", false), ("Lớn hơn 7", true)]
            ),
            makeStep(
                id: "hoa2-1-s4",
                title: "Axit trong dạ dày",
                prompt: "Dịch vị dạ dày người có chứa loại axit nào giúp phân huỷ thức ăn và diệt khuẩn?",
                diagram: "Dạ dày người: pH ≈ 1,5 – 2,5",
                hint: "Công thức hoá học gồm Hiđro và Clo.",
                explanation: "Dạ dày tiết ra axit clohiđric (HCl) nồng độ loãng để hỗ trợ tiêu hoá.",
                options: [
                    ("Axit sunfuric (H₂SO₄)", false),
                    ("Axit clohiđric (HCl)", true),
                    ("Axit axetic (CH₃COOH)", false),
                    ("Axit photphoric (H₃PO₄)", false)
                ]
            )
        ]
    }

    private static func makeHoa2Node2Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "hoa2-2-s1",
                title: "Cân bằng tạo nước",
                prompt: "Điền hệ số nguyên tối giản cho phương trình: ? H₂ + O₂ → ? H₂O",
                diagram: "[ ? ] H₂  +  1 O₂  ──→  [ ? ] H₂O",
                hint: "Vế trái có 2 nguyên tử O, nên vế phải cần 2 phân tử H₂O.",
                explanation: "2 H₂ + O₂ → 2 H₂O (4 nguyên tử H và 2 nguyên tử O ở cả hai vế).",
                options: [("1 và 1", false), ("2 và 1", false), ("2 và 2", true), ("4 và 2", false)]
            ),
            makeStep(
                id: "hoa2-2-s2",
                title: "Đốt cháy khí mêtan",
                prompt: "Cân bằng phản ứng cháy: CH₄ + ? O₂ → CO₂ + 2 H₂O. Hệ số trước O₂ là bao nhiêu?",
                diagram: "Vế phải:  2 O (trong CO₂) + 2 O (trong 2 H₂O) = 4 O",
                hint: "Đếm tổng số nguyên tử Oxy ở vế phải rồi chia đôi.",
                explanation: "Vế phải có 4 nguyên tử O, nên vế trái cần 2 phân tử O₂.",
                options: [("1", false), ("2", true), ("3", false), ("4", false)]
            ),
            makeStep(
                id: "hoa2-2-s3",
                title: "Bảo toàn khối lượng",
                prompt: "Theo Định luật Bảo toàn Khối lượng trong phản ứng hoá học A + B → C + D, phát biểu nào luôn đúng?",
                diagram: "m(A) + m(B)   vs   m(C) + m(D)",
                hint: "Các nguyên tử chỉ sắp xếp lại liên kết chứ không tự sinh ra hay mất đi.",
                explanation: "Tổng khối lượng các chất sản phẩm luôn bằng tổng khối lượng các chất tham gia phản ứng.",
                options: [
                    ("Thể tích khí trước và sau luôn bằng nhau", false),
                    ("Tổng khối lượng sản phẩm bằng tổng khối lượng chất tham gia", true),
                    ("Tổng số phân tử không thay đổi", false),
                    ("Phản ứng luôn toả nhiệt", false)
                ]
            ),
            makeStep(
                id: "hoa2-2-s4",
                title: "Nhiệt phân đá vôi",
                prompt: "Phản ứng nung đá vôi: CaCO₃ → CaO + CO₂ thuộc loại phản ứng hoá học nào?",
                diagram: "1 chất ban đầu  ──(t°)──→  2 chất mới",
                hint: "Từ một chất ban đầu tách ra thành hai hay nhiều chất mới.",
                explanation: "Một chất bị tách thành nhiều chất mới gọi là phản ứng phân huỷ.",
                options: [("Phản ứng hoá hợp", false), ("Phản ứng phân huỷ", true), ("Phản ứng trung hoà", false), ("Phản ứng thế", false)]
            )
        ]
    }

    private static func makeHoa2Node3Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "hoa2-3-s1",
                title: "Thành phần không khí",
                prompt: "Khí nào chiếm tỉ lệ thể tích lớn nhất (khoảng 78%) trong bầu khí quyển Trái Đất?",
                diagram: "Không khí:  78% (?)  |  21% O₂  |  1% khí khác",
                hint: "Không phải khí Oxy mà là khí trơ tương đối ở nhiệt độ thường.",
                explanation: "Khí Nitơ (N₂) chiếm khoảng 78% thể tích không khí khô.",
                options: [("Oxy (O₂)", false), ("Nitơ (N₂)", true), ("Cacbonic (CO₂)", false), ("Hiđro (H₂)", false)]
            ),
            makeStep(
                id: "hoa2-3-s2",
                title: "Nhận biết khí CO₂",
                prompt: "Sục khí nào vào dung dịch nước vôi trong Ca(OH)₂ sẽ làm xuất hiện kết tủa trắng CaCO₃ (đục nước)?",
                diagram: "Ca(OH)₂  +  ?  ──→  CaCO₃ ↓ (trắng)  +  H₂O",
                hint: "Đây là khí mà con người thở ra mỗi ngày.",
                explanation: "Khí cacbon đioxit (CO₂) tác dụng với Ca(OH)₂ tạo kết tủa trắng CaCO₃.",
                options: [("O₂", false), ("N₂", false), ("H₂", false), ("CO₂", true)]
            ),
            makeStep(
                id: "hoa2-3-s3",
                title: "Sắt bị gỉ sét",
                prompt: "Đinh sắt để lâu ngoài không khí ẩm bị phủ lớp gỉ màu nâu đỏ. Bản chất của hiện tượng này là gì?",
                diagram: "Fe  +  O₂  +  H₂O  ──→  Fe₂O₃·nH₂O (gỉ sắt)",
                hint: "Sắt tác dụng từ từ với oxy trong điều kiện có hơi ẩm.",
                explanation: "Đó là quá trình oxi hoá chậm sắt bởi oxy và hơi nước trong không khí.",
                options: [
                    ("Sắt bị nóng chảy dưới ánh nắng", false),
                    ("Oxi hoá chậm sắt bởi oxy và hơi ẩm", true),
                    ("Phản ứng trung hoà axit và kiềm", false),
                    ("Sự bay hơi của kim loại sắt", false)
                ]
            ),
            makeStep(
                id: "hoa2-3-s4",
                title: "Hoá học làm sữa chua",
                prompt: "Khi lên men sữa chua, vi khuẩn có lợi đã chuyển hoá đường lactose thành chất nào tạo vị chua dịu?",
                diagram: "Đường sữa  ──(vi khuẩn lên men)──→  ?",
                hint: "Tên chất này bắt nguồn từ chữ Latinh nghĩa là 'sữa'.",
                explanation: "Vi khuẩn lactic lên men tạo ra axit lactic, giúp sữa đông tụ và có vị chua nhẹ.",
                options: [("Rượu etylic", false), ("Axit lactic", true), ("Natri hiđroxit", false), ("Khí metan", false)]
            )
        ]
    }

    // MARK: - Sinh học Steps
    private static func makeSinh1Node1Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "sinh1-1-s1",
                title: "Nhà máy điện tế bào",
                prompt: "Bào quan nào được ví như \"nhà máy năng lượng\" sản xuất phân tử ATP cho tế bào hoạt động?",
                diagram: "Đường + O₂  ──→  [ Bào quan ? ]  ──→  Năng lượng ATP",
                hint: "Bào quan có hai lớp màng, màng trong gấp nếp tạo thành các mào.",
                explanation: "Ti thể thực hiện hô hấp tế bào để tạo ra phần lớn năng lượng ATP cho cơ thể.",
                options: [("Ti thể", true), ("Ribosome", false), ("Không bào", false), ("Lưới nội chất", false)]
            ),
            makeStep(
                id: "sinh1-1-s2",
                title: "Đặc trưng thực vật",
                prompt: "Bào quan nào có ở tế bào lá cây xanh nhưng KHÔNG có ở tế bào động vật?",
                diagram: "Ánh sáng + CO₂ + H₂O  ──→  [ Bào quan ? ]  ──→  Đường",
                hint: "Đây là nơi diễn ra quá trình quang hợp.",
                explanation: "Lục lạp chứa chất diệp lục giúp thực vật quang hợp, không có ở tế bào động vật.",
                options: [("Nhân tế bào", false), ("Màng sinh chất", false), ("Ti thể", false), ("Lục lạp", true)]
            ),
            makeStep(
                id: "sinh1-1-s3",
                title: "Thành tế bào thực vật",
                prompt: "Lớp thành cứng cáp bao bên ngoài tế bào thực vật được cấu tạo chủ yếu từ chất nào?",
                diagram: "Sợi bền chắc giúp thân cây đứng vững",
                hint: "Một loại đường đa (polysaccharide) có nhiều trong chất xơ rau xanh.",
                explanation: "Thành tế bào thực vật chủ yếu làm từ xenlulozơ (cellulose).",
                options: [("Tinh bột", false), ("Xenlulozơ", true), ("Chất béo (Lipid)", false), ("Hemoglobin", false)]
            ),
            makeStep(
                id: "sinh1-1-s4",
                title: "Xưởng lắp ráp protein",
                prompt: "Bào quan nhỏ bé nào đọc bản mã mARN để tổng hợp nên các chuỗi protein cho tế bào?",
                diagram: "mARN  ──→  [ Bào quan ? ]  ──→  Chuỗi Protein",
                hint: "Nó có mặt ở cả tế bào nhân sơ (vi khuẩn) lẫn tế bào nhân thực.",
                explanation: "Ribosome là nơi diễn ra quá trình dịch mã tổng hợp protein.",
                options: [("Ribosome", true), ("Lục lạp", false), ("Trung thể", false), ("Không bào", false)]
            )
        ]
    }

    private static func makeSinh1Node2Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "sinh1-2-s1",
                title: "Nguyên tắc bổ sung ADN",
                prompt: "Trong phân tử ADN xoắn kép, A luôn liên kết với T, còn G luôn liên kết với bazơ nitơ nào?",
                diagram: "A ═══ T     |     G ≡≡≡ ?",
                hint: "Bốn chữ cái của ADN là A, T, G và chữ còn lại (viết theo tiếng Việt là X, quốc tế là C).",
                explanation: "Theo nguyên tắc bổ sung: A liên kết với T và G liên kết với X (Cytosine).",
                options: [("A (Adenine)", false), ("T (Thymine)", false), ("X (Cytosine)", true), ("U (Uracil)", false)]
            ),
            makeStep(
                id: "sinh1-2-s2",
                title: "Sự khác biệt của ARN",
                prompt: "Phân tử ARN khác ADN ở điểm nào về thành phần các loại đơn phân (bazơ nitơ)?",
                diagram: "ADN: A, T, G, X   |   ARN: A, ?, G, X",
                hint: "Trong ARN không có chữ T.",
                explanation: "ARN sử dụng U (Uracil) thay cho T (Thymine) và thường chỉ có cấu trúc một mạch.",
                options: [
                    ("ARN dùng U (Uracil) thay cho T", true),
                    ("ARN không chứa G", false),
                    ("ARN chỉ có 2 loại bazơ", false),
                    ("ARN có cấu trúc xoắn 3 mạch", false)
                ]
            ),
            makeStep(
                id: "sinh1-2-s3",
                title: "Nhiễm sắc thể người",
                prompt: "Bộ nhiễm sắc thể lưỡng bội (2n) bình thường trong mỗi tế bào sinh dưỡng của con người là bao nhiêu?",
                diagram: "23 cặp NST  =  ? nhiễm sắc thể",
                hint: "Nhân đôi con số 23 cặp.",
                explanation: "Con người có 2n = 46 nhiễm sắc thể (23 chiếc từ bố và 23 chiếc từ mẹ).",
                options: [("23 nhiễm sắc thể", false), ("44 nhiễm sắc thể", false), ("46 nhiễm sắc thể", true), ("48 nhiễm sắc thể", false)]
            ),
            makeStep(
                id: "sinh1-2-s4",
                title: "Phân chia tế bào",
                prompt: "Quá trình phân bào tạo ra 2 tế bào con có bộ nhiễm sắc thể giống hệt tế bào mẹ (2n → 2n) gọi là gì?",
                diagram: "Tế bào mẹ (2n)  ──→  2 Tế bào con (2n)",
                hint: "Đây là cơ chế giúp cơ thể lớn lên và làm lành vết thương.",
                explanation: "Nguyên phân giữ nguyên bộ nhiễm sắc thể cho hai tế bào con mới.",
                options: [("Nguyên phân", true), ("Giảm phân", false), ("Thụ tinh", false), ("Đột biến gen", false)]
            )
        ]
    }

    private static func makeSinh1Node3Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "sinh1-3-s1",
                title: "Trao đổi khí quang hợp",
                prompt: "Vào ban ngày có nắng, quá trình quang hợp ở cây xanh hấp thụ khí nào và thải ra khí nào?",
                diagram: "Khí vào (?) + Nước  ──(Ánh sáng)──→  Glucozơ + Khí ra (?)",
                hint: "Cây xanh giúp lọc không khí và cung cấp dưỡng khí cho chúng ta thở.",
                explanation: "Quang hợp hấp thụ khí CO₂ và giải phóng khí O₂.",
                options: [
                    ("Hấp thụ O₂, giải phóng CO₂", false),
                    ("Hấp thụ CO₂, giải phóng O₂", true),
                    ("Hấp thụ N₂, giải phóng O₂", false),
                    ("Chỉ hấp thụ khí N₂", false)
                ]
            ),
            makeStep(
                id: "sinh1-3-s2",
                title: "Sắc tố lá xanh",
                prompt: "Sắc tố nào tạo nên màu xanh lục đặc trưng của lá cây và hấp thụ năng lượng ánh sáng?",
                diagram: "Ánh sáng mặt trời  ──→  [ Sắc tố xanh ? ]",
                hint: "Tên tiếng Anh của sắc tố này là Chlorophyll.",
                explanation: "Chất diệp lục (Chlorophyll) hấp thụ ánh sáng đỏ và xanh tím, phản xạ ánh sáng lục nên lá có màu xanh.",
                options: [("Carotenoid", false), ("Diệp lục (Chlorophyll)", true), ("Hemoglobin", false), ("Melanin", false)]
            ),
            makeStep(
                id: "sinh1-3-s3",
                title: "Nguyên liệu tạo đường",
                prompt: "Trong phương trình quang hợp tổng quát, cây dùng nước (H₂O) kết hợp với khí nào để tổng hợp đường glucozơ?",
                diagram: "6 (?) + 6 H₂O  ──(Ánh sáng)──→  C₆H₁₂O₆ + 6 O₂",
                hint: "Nguyên tử Cacbon (C) trong đường lấy từ khí quyển.",
                explanation: "Cây sử dụng khí cacbonic (CO₂) làm nguồn nguyên tử C để tạo thành đường C₆H₁₂O₆.",
                options: [("Khí O₂", false), ("Khí CO₂", true), ("Khí N₂", false), ("Khí H₂", false)]
            ),
            makeStep(
                id: "sinh1-3-s4",
                title: "Hô hấp ở thực vật",
                prompt: "Quá trình hô hấp tế bào ở cây xanh diễn ra cả ngày lẫn đêm nhằm mục đích chính là gì?",
                diagram: "Glucozơ + O₂  ──→  CO₂ + H₂O + Năng lượng",
                hint: "Mọi sinh vật sống đều cần năng lượng liên tục để duy trì sự sống.",
                explanation: "Hô hấp phân giải chất hữu cơ để giải phóng năng lượng cho mọi hoạt động sống của cây.",
                options: [
                    ("Tạo thêm lá màu xanh", false),
                    ("Phân giải chất hữu cơ để giải phóng năng lượng", true),
                    ("Thu nhận trực tiếp tia UV", false),
                    ("Ngăn không cho rễ hút nước", false)
                ]
            )
        ]
    }

    private static func makeSinh2Node1Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "sinh2-1-s1",
                title: "Cấu tạo trái tim",
                prompt: "Trái tim của người và các loài thú gồm có mấy ngăn?",
                diagram: "Tâm nhĩ trái · Tâm nhĩ phải · Tâm thất trái · Tâm thất phải",
                hint: "Chia làm 2 ngăn trên (tâm nhĩ) và 2 ngăn dưới (tâm thất).",
                explanation: "Tim người có 4 ngăn riêng biệt giúp máu giàu oxy không bị pha trộn với máu giàu CO₂.",
                options: [("2 ngăn", false), ("3 ngăn", false), ("4 ngăn", true), ("6 ngăn", false)]
            ),
            makeStep(
                id: "sinh2-1-s2",
                title: "Người vận chuyển Oxy",
                prompt: "Loại tế bào máu nào chứa Hemoglobin (huyết sắc tố) làm nhiệm vụ chở khí Oxy tới các tế bào?",
                diagram: "Phổi (O₂)  ──→  [ Tế bào máu đỏ ]  ──→  Cơ quan",
                hint: "Chính loại tế bào này tạo nên màu đỏ cho máu.",
                explanation: "Hồng cầu chứa Hemoglobin gắn kết thuận nghịch với Oxy để vận chuyển khắp cơ thể.",
                options: [("Hồng cầu", true), ("Bạch cầu", false), ("Tiểu cầu", false), ("Tế bào biểu bì", false)]
            ),
            makeStep(
                id: "sinh2-1-s3",
                title: "Giữ thăng bằng cơ thể",
                prompt: "Bộ phận nào của não bộ giữ vai trò chính trong việc giữ thăng bằng và phối hợp các động tác khéo léo?",
                diagram: "Đi xe đạp · Giữ thăng bằng · Múa uyển chuyển",
                hint: "Phần não nằm ở phía sau và dưới đại não (cũng rất phát triển ở loài mèo!).",
                explanation: "Tiểu não điều hoà và phối hợp các cử động phức tạp, giúp cơ thể giữ thăng bằng chuẩn xác.",
                options: [("Tiểu não", true), ("Tuỷ sống", false), ("Hành não", false), ("Thuỳ chẩm", false)]
            ),
            makeStep(
                id: "sinh2-1-s4",
                title: "Hệ thống mạch máu",
                prompt: "Loại mạch máu nào có thành dày, đàn hồi tốt, chuyên dẫn máu từ tim bơm đi tới các cơ quan?",
                diagram: "Tim  ══(áp lực cao)══→  [ Mạch ? ]  ──→  Cơ quan",
                hint: "Tên gọi gắn với từ 'đẩy/động', ngược với tĩnh mạch dẫn máu về tim.",
                explanation: "Động mạch dẫn máu từ tâm thất đi khắp cơ thể dưới áp lực co bóp của tim.",
                options: [("Tĩnh mạch", false), ("Động mạch", true), ("Mạch bạch huyết", false), ("Ống dẫn tuỵ", false)]
            )
        ]
    }

    private static func makeSinh2Node2Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "sinh2-2-s1",
                title: "Vitamin từ nắng sớm",
                prompt: "Tắm nắng dịu nhẹ buổi sáng giúp da tổng hợp loại vitamin nào hỗ trợ hấp thụ Canxi cho xương chắc khoẻ?",
                diagram: "Tia UVB nhẹ + Tiền chất dưới da  ──→  Vitamin ?",
                hint: "Thiếu vitamin này trẻ nhỏ dễ bị còi xương.",
                explanation: "Ánh nắng sớm giúp tổng hợp Vitamin D, rất cần thiết cho sự hấp thụ canxi và phát triển xương.",
                options: [("Vitamin A", false), ("Vitamin C", false), ("Vitamin D", true), ("Vitamin K", false)]
            ),
            makeStep(
                id: "sinh2-2-s2",
                title: "Tăng sức đề kháng",
                prompt: "Thiếu vitamin nào dễ dẫn tới chảy máu chân răng (bệnh Scorbut) và suy giảm sức đề kháng?",
                diagram: "Cam · Chanh · Ổi · Ớt chuông  →  Giàu Vitamin ?",
                hint: "Có nhiều trong các loại trái cây họ cam quýt.",
                explanation: "Vitamin C giúp tổng hợp collagen bảo vệ thành mạch máu và tăng cường miễn dịch.",
                options: [("Vitamin B1", false), ("Vitamin C", true), ("Vitamin D", false), ("Vitamin E", false)]
            ),
            makeStep(
                id: "sinh2-2-s3",
                title: "Chiến binh miễn dịch",
                prompt: "Thành phần nào trong máu đóng vai trò thực bào, tiêu diệt vi khuẩn và virus xâm nhập cơ thể?",
                diagram: "Vi khuẩn xâm nhập  ──→  [ Chiến binh máu ? ]",
                hint: "Tế bào máu không màu (màu trắng).",
                explanation: "Bạch cầu là lực lượng nòng cốt của hệ miễn dịch giúp bảo vệ cơ thể khỏi tác nhân gây bệnh.",
                options: [("Hồng cầu", false), ("Bạch cầu", true), ("Tiểu cầu", false), ("Huyết tương", false)]
            ),
            makeStep(
                id: "sinh2-2-s4",
                title: "Nguyên lý vắc-xin",
                prompt: "Tiêm vắc-xin giúp cơ thể phòng ngừa bệnh truyền nhiễm bằng cách kích thích tạo ra thứ gì?",
                diagram: "Vắc-xin (kháng nguyên yếu)  ──→  Hệ miễn dịch",
                hint: "Giúp hệ miễn dịch \"ghi nhớ\" kẻ địch để đánh bại ngay nếu gặp lại.",
                explanation: "Vắc-xin kích thích cơ thể sinh ra kháng thể và tế bào nhớ miễn dịch chủ động.",
                options: [
                    ("Kháng thể và trí nhớ miễn dịch", true),
                    ("Thêm nhiều hồng cầu mới", false),
                    ("Vitamin tổng hợp tự nhiên", false),
                    ("Tăng nhiệt độ cơ thể vĩnh viễn", false)
                ]
            )
        ]
    }

    private static func makeSinh2Node3Steps() -> [InteractiveLessonStep] {
        [
            makeStep(
                id: "sinh2-3-s1",
                title: "Mắt xích đầu chuỗi",
                prompt: "Trong chuỗi thức ăn: Cỏ → Thỏ → Cáo → Vi khuẩn phân giải, \"Cỏ\" đóng vai trò gì?",
                diagram: "Ánh sáng  ──→  [ Cỏ ]  ──→  Thỏ  ──→  Cáo",
                hint: "Sinh vật tự tạo ra chất hữu cơ đầu tiên nuôi sống các loài khác.",
                explanation: "Thực vật quang hợp là sinh vật sản xuất, khởi đầu cho chuỗi thức ăn.",
                options: [
                    ("Sinh vật sản xuất", true),
                    ("Sinh vật tiêu thụ bậc 1", false),
                    ("Sinh vật tiêu thụ bậc 2", false),
                    ("Sinh vật phân giải", false)
                ]
            ),
            makeStep(
                id: "sinh2-3-s2",
                title: "Người dọn dẹp tự nhiên",
                prompt: "Nhóm sinh vật nào biến đổi lá rụng và xác động vật thành muối khoáng trả lại cho đất?",
                diagram: "Xác hữu cơ  ──→  [ Nhóm ? ]  ──→  Chất vô cơ cho cây",
                hint: "Bao gồm nhiều loài nấm hoại sinh và vi khuẩn đất.",
                explanation: "Sinh vật phân giải khép kín vòng tuần hoàn vật chất trong hệ sinh thái.",
                options: [
                    ("Thực vật hạt kín", false),
                    ("Động vật ăn cỏ", false),
                    ("Sinh vật phân giải (nấm, vi khuẩn)", true),
                    ("Động vật ăn thịt đầu bảng", false)
                ]
            ),
            makeStep(
                id: "sinh2-3-s3",
                title: "Đôi bạn cùng có lợi",
                prompt: "Ong hút mật ngọt từ hoa, đồng thời giúp hoa thụ phấn để kết trái. Mối quan hệ này gọi là gì?",
                diagram: "Ong (+ lợi ích)   ⇄   Hoa (+ lợi ích)",
                hint: "Cả hai bên đều có lợi khi gắn kết cùng nhau.",
                explanation: "Quan hệ hai loài cùng có lợi là quan hệ cộng sinh (hoặc hợp tác hỗ trợ).",
                options: [
                    ("Ký sinh", false),
                    ("Cộng sinh (cả hai cùng có lợi)", true),
                    ("Cạnh tranh", false),
                    ("Ức chế - cảm nhiễm", false)
                ]
            ),
            makeStep(
                id: "sinh2-3-s4",
                title: "Khí hậu Trái Đất",
                prompt: "Hiện tượng bầu khí quyển giữ lại nhiều nhiệt bức xạ hơn bình thường do tích tụ khí CO₂ và CH₄ gọi là gì?",
                diagram: "Bức xạ Mặt Trời  →  Khí CO₂, CH₄ giữ nhiệt  →  Trái Đất ấm lên",
                hint: "Giống như lớp kính của một nhà trồng cây giữ ấm không khí bên trong.",
                explanation: "Đó là hiệu ứng nhà kính; khi gia tăng quá mức sẽ gây biến đổi khí hậu toàn cầu.",
                options: [
                    ("Mưa axit", false),
                    ("Hiệu ứng nhà kính", true),
                    ("Thủng tầng ozon", false),
                    ("Hiện tượng El Nino", false)
                ]
            )
        ]
    }
}
