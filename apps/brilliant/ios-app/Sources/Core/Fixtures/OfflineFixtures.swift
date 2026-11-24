import Foundation

// MARK: - Ground-Truth Seeded Fixtures & Testimonials
// Evidence: cstrings-nux-hardcoded.txt, PaywallCourses*.nib, assets-car-index.txt, .storekit
public enum OfflineFixtures {
    public struct Testimonial: Identifiable, Sendable {
        public let id: String
        public let quote: String
        public let author: String
    }

    // Verbatim testimonials recovered from __cstring @ 0x10155b5a0..0x10155b7e3
    public static let testimonials: [Testimonial] = [
        Testimonial(
            id: "william",
            quote: "“It's perfect for everyone. I started on the free version and loved it, so I send it to my 14 year old son, and his improvement in math was amazing in just 2 weeks!”",
            author: "— William Clements"
        ),
        Testimonial(
            id: "jacob",
            quote: "“Brilliant has taught me mathematical concepts that I previously struggled to understand. I now feel confident approaching both technical job interviews and real world problem solving situations.”",
            author: "— Jacob S."
        ),
        Testimonial(
            id: "rt",
            quote: "“Brilliant! The premium subscription is absolutely worth it. I'm solving puzzles every free moment! A must-have for people looking for mental challenges.”",
            author: "— R.T."
        )
    ]

    // Verbatim .storekit catalog items (Brilliant: Learn interactively.storekit)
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

    // Verbatim Nib course category showcase (PaywallCourses*.nib)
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
            username: "learner",
            firstName: "Alex",
            lastName: "",
            email: "learner@brilliant.org",
            age: 24,
            avatarColorScheme: .blue,
            isPremium: false,
            isProvisional: true,
            isStaff: false,
            enableSoundEffects: defaults.enableSoundEffects,
            enableHaptics: defaults.enableHaptics,
            hasUnlockedLeagues: false,
            xpNeededToJoinLeagues: 100,
            welcomeToLeaguesDismissed: false,
            totalXP: 140
        )

        let days: [StreakDay] = [
            StreakDay(id: "mon", shortLabel: "M", completed: false, isFreezeUsed: false, isToday: false),
            StreakDay(id: "tue", shortLabel: "T", completed: false, isFreezeUsed: false, isToday: false),
            StreakDay(id: "wed", shortLabel: "W", completed: false, isFreezeUsed: false, isToday: false),
            StreakDay(id: "thu", shortLabel: "T", completed: false, isFreezeUsed: false, isToday: false),
            StreakDay(id: "fri", shortLabel: "F", completed: true, isFreezeUsed: false, isToday: false),
            StreakDay(id: "sat", shortLabel: "S", completed: true, isFreezeUsed: false, isToday: false),
            StreakDay(id: "sun", shortLabel: "S", completed: false, isFreezeUsed: false, isToday: true)
        ]

        let streak = StreakStats(
            currentStreakLength: 2,
            longestStreakDays: 5,
            historicLongestStreakDays: 5,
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

        let metering = ContentMeteringState(quota: 3, quotaRemaining: 3, quotaResetsAt: Date().addingTimeInterval(86400))

        let learningPaths: [LearningPath] = [
            LearningPath(
                id: "llp-math",
                slug: "foundational-math",
                title: "Foundational Math",
                subtitle: "Build rock-solid mathematical intuition step by step",
                description: "Master algebraic reasoning, visual graphing, geometry, and vectors through interactive puzzles.",
                colorScheme: .blue,
                iconName: "NUX_Topic_topic-math",
                courseSlugs: ["solving-equations", "visual-exploration"],
                isEnrolled: true
            ),
            LearningPath(
                id: "llp-cs",
                slug: "computer-science",
                title: "Computer Science & AI",
                subtitle: "Think algorithmically from logic gates to neural nets",
                description: "Learn loops, recursion, data structures, and how large language models predict next tokens.",
                colorScheme: .green,
                iconName: "NUX_Topic_topic-computer-science",
                courseSlugs: ["thinking-in-code", "how-llms-work"],
                isEnrolled: false
            ),
            LearningPath(
                id: "llp-data",
                slug: "data-analysis",
                title: "Data & Probability",
                subtitle: "Turn raw numbers and uncertainty into sharp decisions",
                description: "Explore distributions, conditional probability, Bayesian updates, and statistical inference.",
                colorScheme: .purple,
                iconName: "NUX_Topic_topic-data-science-analysis",
                courseSlugs: ["probability-fundamentals", "exploring-data"],
                isEnrolled: false
            ),
            LearningPath(
                id: "llp-science",
                slug: "scientific-thinking",
                title: "Science & Physics",
                subtitle: "Explore the physical principles behind everyday tech",
                description: "Inspect gears, circuits, optics, and conservation laws interactively.",
                colorScheme: .orange,
                iconName: "NUX_Topic_topic-science",
                courseSlugs: ["scientific-thinking", "quantum-computing"],
                isEnrolled: false
            )
        ]

        let courses = makeSeededCourses()
        let competitors: [LeagueCompetitor] = [
            LeagueCompetitor(id: "c1", rank: 1, displayName: "Maya Lin", weeklyXP: 420, avatarColorScheme: .purple, isCurrentUser: false, streakDays: 14),
            LeagueCompetitor(id: "c2", rank: 2, displayName: "Liam Vance", weeklyXP: 380, avatarColorScheme: .green, isCurrentUser: false, streakDays: 9),
            LeagueCompetitor(id: "c3", rank: 3, displayName: "Priya Nair", weeklyXP: 335, avatarColorScheme: .orange, isCurrentUser: false, streakDays: 7),
            LeagueCompetitor(id: "c4", rank: 4, displayName: "Noah Park", weeklyXP: 290, avatarColorScheme: .yellow, isCurrentUser: false, streakDays: 4),
            LeagueCompetitor(id: "c5", rank: 5, displayName: "Elena Cruz", weeklyXP: 210, avatarColorScheme: .red, isCurrentUser: false, streakDays: 6),
            LeagueCompetitor(id: "me", rank: 6, displayName: user.displayName, weeklyXP: 140, avatarColorScheme: .blue, isCurrentUser: true, streakDays: 2),
            LeagueCompetitor(id: "c7", rank: 7, displayName: "Samir Patel", weeklyXP: 95, avatarColorScheme: .gray, isCurrentUser: false, streakDays: 1)
        ]

        let league = LeagueWeekSummary(
            tier: .bronze,
            cohortName: "Bronze League · Group 14",
            daysRemaining: 3,
            hoursRemaining: 14,
            promotionCutoffRank: 5,
            demotionStartRank: 7,
            competitors: competitors
        )

        return PersistedSessionSnapshot(
            isAuthenticated: false,
            hasCompletedOnboarding: false,
            user: user,
            nuxChoices: NuxUserChoices(),
            streakStats: streak,
            meteringState: metering,
            courses: courses,
            learningPaths: learningPaths,
            leagueSummary: league,
            notificationPreferences: NotificationPreferences(),
            completedLessonsCount: 0,
            activeProductIdentifier: nil
        )
    }

    public static func makeSeededCourses() -> [CourseSummary] {
        [
            CourseSummary(
                id: "course-solving-equations",
                slug: "solving-equations",
                title: "Solving Equations",
                subtitle: "Interactive scales, unknowns, and algebraic balance",
                category: "Foundational Math",
                difficultyAndCategoryName: "Level 1 · Foundational Math",
                colorScheme: .blue,
                imageName: "PaywallCourseIcon_SolvingEquations",
                percentComplete: 0.25,
                courseLengthDescription: "18 interactive lessons",
                isPremium: false,
                isNew: false,
                isPopular: true,
                isFeatured: true,
                isElective: false,
                chapters: [
                    ICPChapter(
                        id: "se-ch1",
                        number: 1,
                        slug: "balancing-scales",
                        title: "Balancing Unknowns",
                        description: "Reason visually about equality before writing formulas.",
                        nodes: [
                            ICPLessonNode(
                                id: "se-1", slug: "mystery-weights", title: "Mystery Weights",
                                subtitle: "Keep both pans balanced", type: .lesson, state: .completed,
                                isPremiumOnly: false, xpReward: 40, horizontalOffset: 0.0,
                                interactiveSteps: makeBalanceSteps()
                            ),
                            ICPLessonNode(
                                id: "se-2", slug: "two-step-balance", title: "Two-Step Balance",
                                subtitle: "Peel away operations in reverse", type: .lesson, state: .current,
                                isPremiumOnly: false, xpReward: 50, horizontalOffset: -0.45,
                                interactiveSteps: makeBalanceSteps()
                            ),
                            ICPLessonNode(
                                id: "se-3", slug: "balance-practice", title: "Balance Practice",
                                subtitle: "Speed drill on unknowns", type: .practice, state: .available,
                                isPremiumOnly: false, xpReward: 45, horizontalOffset: 0.35,
                                interactiveSteps: makeBalanceSteps()
                            ),
                            ICPLessonNode(
                                id: "se-4", slug: "negative-tiles", title: "Zero Pairs & Negatives",
                                subtitle: "Cancel opposite quantities cleanly", type: .checkpoint, state: .premiumLocked,
                                isPremiumOnly: true, xpReward: 60, horizontalOffset: 0.0,
                                interactiveSteps: makeBalanceSteps()
                            )
                        ]
                    )
                ]
            ),
            CourseSummary(
                id: "course-thinking-in-code",
                slug: "thinking-in-code",
                title: "Thinking in Code",
                subtitle: "Break big problems into clear, repeatable steps",
                category: "Computer Science",
                difficultyAndCategoryName: "Level 1 · Computer Science",
                colorScheme: .green,
                imageName: "thinking-in-code",
                percentComplete: 0.0,
                courseLengthDescription: "14 interactive lessons",
                isPremium: false,
                isNew: true,
                isPopular: true,
                isFeatured: true,
                isElective: false,
                chapters: [
                    ICPChapter(
                        id: "tic-ch1",
                        number: 1,
                        slug: "sequencing-and-loops",
                        title: "Sequences & Loops",
                        description: "Build mental models for control flow and invariants.",
                        nodes: [
                            ICPLessonNode(
                                id: "tic-1", slug: "step-by-step-robots", title: "Step-by-Step Paths",
                                subtitle: "Navigate grids with exact instructions", type: .lesson, state: .current,
                                isPremiumOnly: false, xpReward: 50, horizontalOffset: 0.0,
                                interactiveSteps: makeCodeSteps()
                            ),
                            ICPLessonNode(
                                id: "tic-2", slug: "repeat-patterns", title: "Repeat Patterns",
                                subtitle: "Compress repeated blocks with loops", type: .lesson, state: .available,
                                isPremiumOnly: false, xpReward: 55, horizontalOffset: 0.45,
                                interactiveSteps: makeCodeSteps()
                            ),
                            ICPLessonNode(
                                id: "tic-3", slug: "conditional-forks", title: "Conditional Branching",
                                subtitle: "Decision trees inside loops", type: .practice, state: .premiumLocked,
                                isPremiumOnly: true, xpReward: 60, horizontalOffset: -0.35,
                                interactiveSteps: makeCodeSteps()
                            )
                        ]
                    )
                ]
            ),
            CourseSummary(
                id: "course-probability-fundamentals",
                slug: "probability-fundamentals",
                title: "Introduction to Probability",
                subtitle: "Build intuition for randomness, games, and odds",
                category: "Data & AI",
                difficultyAndCategoryName: "Level 2 · Data & AI",
                colorScheme: .purple,
                imageName: "probability-fundamentals",
                percentComplete: 0.0,
                courseLengthDescription: "16 interactive lessons",
                isPremium: false,
                isNew: false,
                isPopular: true,
                isFeatured: false,
                isElective: false,
                chapters: [
                    ICPChapter(
                        id: "pf-ch1",
                        number: 1,
                        slug: "fair-chances",
                        title: "Counting Fair Outcomes",
                        description: "Calculate probabilities directly from symmetry and tree diagrams.",
                        nodes: [
                            ICPLessonNode(
                                id: "pf-1", slug: "coin-flips", title: "Two Coins & Dice",
                                subtitle: "Avoid common outcome-counting traps", type: .lesson, state: .current,
                                isPremiumOnly: false, xpReward: 50, horizontalOffset: 0.0,
                                interactiveSteps: makeProbabilitySteps()
                            ),
                            ICPLessonNode(
                                id: "pf-2", slug: "conditional-doors", title: "Updating With Evidence",
                                subtitle: "How new information shrinks possibilities", type: .lesson, state: .available,
                                isPremiumOnly: false, xpReward: 55, horizontalOffset: -0.4,
                                interactiveSteps: makeProbabilitySteps()
                            )
                        ]
                    )
                ]
            ),
            CourseSummary(
                id: "course-how-llms-work",
                slug: "how-llms-work",
                title: "How LLMs Work",
                subtitle: "Transformers, tokens, embeddings, and attention explained clearly",
                category: "Computer Science",
                difficultyAndCategoryName: "Level 3 · AI & ML",
                colorScheme: .green,
                imageName: "PaywallCourseIcon_HowLLMsWork",
                percentComplete: 0.0,
                courseLengthDescription: "12 interactive lessons",
                isPremium: false,
                isNew: true,
                isPopular: true,
                isFeatured: true,
                isElective: true,
                chapters: [
                    ICPChapter(
                        id: "llm-ch1",
                        number: 1,
                        slug: "next-token-prediction",
                        title: "Next-Token Prediction",
                        description: "How neural networks turn context vectors into probabilities.",
                        nodes: [
                            ICPLessonNode(
                                id: "llm-1", slug: "tokens-and-probabilities", title: "Tokens & Temperatures",
                                subtitle: "From word pieces to sampled output", type: .lesson, state: .current,
                                isPremiumOnly: false, xpReward: 55, horizontalOffset: 0.0,
                                interactiveSteps: makeCodeSteps()
                            )
                        ]
                    )
                ]
            ),
            CourseSummary(
                id: "course-visual-exploration",
                slug: "visual-exploration",
                title: "Exploring Math Visually",
                subtitle: "See geometry, series, and ratios come alive",
                category: "Foundational Math",
                difficultyAndCategoryName: "Level 1 · Geometry & Proof",
                colorScheme: .yellow,
                imageName: "visual-exploration",
                percentComplete: 0.0,
                courseLengthDescription: "15 interactive lessons",
                isPremium: false,
                isNew: false,
                isPopular: false,
                isFeatured: true,
                isElective: true,
                chapters: [
                    ICPChapter(
                        id: "ve-ch1",
                        number: 1,
                        slug: "shapes-and-areas",
                        title: "Dissecting Areas",
                        description: "Prove geometric theorems without long algebra.",
                        nodes: [
                            ICPLessonNode(
                                id: "ve-1", slug: "triangle-rearrange", title: "Splitting Shapes",
                                subtitle: "Area invariance under cuts", type: .lesson, state: .current,
                                isPremiumOnly: false, xpReward: 45, horizontalOffset: 0.0,
                                interactiveSteps: makeBalanceSteps()
                            )
                        ]
                    )
                ]
            ),
            CourseSummary(
                id: "course-scientific-thinking",
                slug: "scientific-thinking",
                title: "Scientific Thinking",
                subtitle: "Gears, levers, heat, and testable hypotheses",
                category: "Science",
                difficultyAndCategoryName: "Level 1 · Science",
                colorScheme: .orange,
                imageName: "PaywallCourseIcon_ScientificThinking",
                percentComplete: 0.0,
                courseLengthDescription: "14 interactive lessons",
                isPremium: true,
                isNew: false,
                isPopular: false,
                isFeatured: false,
                isElective: true,
                chapters: [
                    ICPChapter(
                        id: "st-ch1",
                        number: 1,
                        slug: "everyday-forces",
                        title: "Pulleys & Torque",
                        description: "Feel mechanical advantage through interactive rigs.",
                        nodes: [
                            ICPLessonNode(
                                id: "st-1", slug: "gear-ratios", title: "Interlocking Gears",
                                subtitle: "Trade rotation speed for torque", type: .lesson, state: .available,
                                isPremiumOnly: true, xpReward: 50, horizontalOffset: 0.0,
                                interactiveSteps: makeBalanceSteps()
                            )
                        ]
                    )
                ]
            ),
            CourseSummary(
                id: "course-quantum-computing",
                slug: "quantum-computing",
                title: "Quantum Computing",
                subtitle: "Qubits, superposition, and entanglement gates",
                category: "Electives",
                difficultyAndCategoryName: "Level 4 · Quantum & Physics",
                colorScheme: .purple,
                imageName: "PaywallCourseIcon_QuantumComputing",
                percentComplete: 0.0,
                courseLengthDescription: "11 interactive lessons",
                isPremium: true,
                isNew: false,
                isPopular: false,
                isFeatured: true,
                isElective: true,
                chapters: [
                    ICPChapter(
                        id: "qc-ch1",
                        number: 1,
                        slug: "qubits-and-gates",
                        title: "Inside a Qubit",
                        description: "Beyond 0 and 1 on the Bloch sphere.",
                        nodes: [
                            ICPLessonNode(
                                id: "qc-1", slug: "hadamard-gate", title: "The Hadamard Coin",
                                subtitle: "Why quantum randomness interferes", type: .lesson, state: .available,
                                isPremiumOnly: true, xpReward: 65, horizontalOffset: 0.0,
                                interactiveSteps: makeProbabilitySteps()
                            )
                        ]
                    )
                ]
            ),
            CourseSummary(
                id: "course-exploring-data",
                slug: "exploring-data",
                title: "Exploring Data Visually",
                subtitle: "Spot skew, outliers, and misleading axes in seconds",
                category: "Data & AI",
                difficultyAndCategoryName: "Level 2 · Data & AI",
                colorScheme: .red,
                imageName: "PaywallCourseIcon_ExploringData",
                percentComplete: 0.0,
                courseLengthDescription: "10 interactive lessons",
                isPremium: false,
                isNew: true,
                isPopular: false,
                isFeatured: false,
                isElective: true,
                chapters: [
                    ICPChapter(
                        id: "ed-ch1",
                        number: 1,
                        slug: "averages-and-spread",
                        title: "Mean vs Median",
                        description: "Which summary resists extreme outliers?",
                        nodes: [
                            ICPLessonNode(
                                id: "ed-1", slug: "outlier-pull", title: "The Outlier Pull",
                                subtitle: "Compare balance points and middle values", type: .lesson, state: .current,
                                isPremiumOnly: false, xpReward: 45, horizontalOffset: 0.0,
                                interactiveSteps: makeProbabilitySteps()
                            )
                        ]
                    )
                ]
            )
        ]
    }

    private static func makeBalanceSteps() -> [InteractiveLessonStep] {
        [
            InteractiveLessonStep(
                id: "step-b1",
                title: "Warm-up Scale",
                prompt: "A balanced scale holds two identical green blocks + 4 kg on the left, and 14 kg on the right. What is the weight of one green block?",
                visualDiagramText: "[ ■ + ■ + 4 kg ]  ===  [ 14 kg ]",
                hint: "Subtract 4 kg from both pans first to isolate two green blocks.",
                explanation: "Removing 4 kg from both sides leaves 2 blocks = 10 kg, so each block is 5 kg.",
                options: [
                    InteractiveQuestionOption(id: "o1", text: "5 kg", isCorrect: true),
                    InteractiveQuestionOption(id: "o2", text: "7 kg", isCorrect: false),
                    InteractiveQuestionOption(id: "o3", text: "10 kg", isCorrect: false)
                ]
            ),
            InteractiveLessonStep(
                id: "step-b2",
                title: "Cancel Both Sides",
                prompt: "If 3x + 2 = 2x + 9 holds true, what value must x equal?",
                visualDiagramText: "[ x  x  x  +2 ]  ===  [ x  x  +9 ]",
                hint: "Remove two x blocks from both sides.",
                explanation: "Removing 2x leaves x + 2 = 9, then subtracting 2 gives x = 7.",
                options: [
                    InteractiveQuestionOption(id: "o1", text: "5", isCorrect: false),
                    InteractiveQuestionOption(id: "o2", text: "7", isCorrect: true),
                    InteractiveQuestionOption(id: "o3", text: "11", isCorrect: false)
                ]
            )
        ]
    }

    private static func makeCodeSteps() -> [InteractiveLessonStep] {
        [
            InteractiveLessonStep(
                id: "step-c1",
                title: "Loop Compression",
                prompt: "Koji moves forward 2 steps and turns right 90°. Repeating that routine 4 times returns Koji where?",
                visualDiagramText: "repeat(4) { step(2); turnRight(90°) }",
                hint: "Four 90° turns sum to 360° around a square perimeter.",
                explanation: "Four equal sides with 90° turns trace a complete square back to the exact starting tile and heading.",
                options: [
                    InteractiveQuestionOption(id: "o1", text: "Exact start tile & direction", isCorrect: true),
                    InteractiveQuestionOption(id: "o2", text: "4 tiles East", isCorrect: false),
                    InteractiveQuestionOption(id: "o3", text: "Turned 180° opposite", isCorrect: false)
                ]
            ),
            InteractiveLessonStep(
                id: "step-c2",
                title: "Swap Variables",
                prompt: "Starting with a = 3, b = 8: we run tmp = a; a = b; b = tmp. What are (a, b) afterward?",
                visualDiagramText: "a=3, b=8 -> tmp=a -> a=b -> b=tmp",
                hint: "tmp preserves the original value of a before it gets overwritten.",
                explanation: "tmp saves 3, a takes 8, and b receives tmp (3), yielding (8, 3).",
                options: [
                    InteractiveQuestionOption(id: "o1", text: "(8, 8)", isCorrect: false),
                    InteractiveQuestionOption(id: "o2", text: "(3, 8)", isCorrect: false),
                    InteractiveQuestionOption(id: "o3", text: "(8, 3)", isCorrect: true)
                ]
            )
        ]
    }

    private static func makeProbabilitySteps() -> [InteractiveLessonStep] {
        [
            InteractiveLessonStep(
                id: "step-p1",
                title: "Two Coin Flips",
                prompt: "When flipping two fair coins, what is the probability of getting at least one Head?",
                visualDiagramText: "Outcomes: { HH, HT, TH, TT }",
                hint: "Only one of the 4 equally likely outcomes has zero Heads.",
                explanation: "Out of 4 equally likely outcomes (HH, HT, TH, TT), 3 contain at least one Head -> 3/4 (75%).",
                options: [
                    InteractiveQuestionOption(id: "o1", text: "50% (1/2)", isCorrect: false),
                    InteractiveQuestionOption(id: "o2", text: "75% (3/4)", isCorrect: true),
                    InteractiveQuestionOption(id: "o3", text: "66.7% (2/3)", isCorrect: false)
                ]
            ),
            InteractiveLessonStep(
                id: "step-p2",
                title: "Outlier Effect",
                prompt: "Five salaries in a startup are $60k, $65k, $70k, $75k, and $980k. Which statistic stays near typical pay?",
                visualDiagramText: "[ 60, 65, 70, 75, 980 ] ($k)",
                hint: "The mean pulls toward extreme right-tail values; the median sits at rank 3.",
                explanation: "The median is $70k regardless of the $980k outlier, whereas the mean jumps to $250k.",
                options: [
                    InteractiveQuestionOption(id: "o1", text: "Median ($70k)", isCorrect: true),
                    InteractiveQuestionOption(id: "o2", text: "Mean ($250k)", isCorrect: false),
                    InteractiveQuestionOption(id: "o3", text: "Range ($920k)", isCorrect: false)
                ]
            )
        ]
    }
}
