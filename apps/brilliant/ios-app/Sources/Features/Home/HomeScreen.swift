import SwiftUI

// MARK: - Home Screen (Luyện nhanh & 4 Môn Tự Nhiên)
// Port of HomeScreen, HomeV3CardCarousel, HomeStreakCalendarView, HomeStreakDetailSheet
public struct HomeScreen: View {
    @EnvironmentObject private var session: SessionStore
    @State private var selectedCourseSlug: String?
    @State private var showCourseICP: Bool = false
    @State private var activeLessonSelection: LessonLaunchSelection?
    @State private var showStreakSheet: Bool = false
    @State private var tipIndex: Int = 0
    @State private var isGeneratingAIQuiz: Bool = false

    private let catTips: [String] = [
        "Meow~ Mỗi ngày 5 phút giúp não bộ nhạy bén hơn đấy!",
        "Hoa anh đào nở rồi, cùng giải vài câu Toán Lý Hoá Sinh nhé!",
        "Giữ chuỗi ngày học đều đặn, mèo sẽ cổ vũ bạn thật nhiệt tình!",
        "Đừng ngại thử sức nhé, mỗi câu hỏi là một bước tiến bộ!"
    ]

    public init() {}

    public var body: some View {
        NavigationStack {
            ZStack {
                SakuraTheme.creamBackground.ignoresSafeArea()
                SakuraPetalsBackgroundView(petalCount: 12, opacity: 0.45)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        cozyGreetingHeader
                        catMotivationCard
                        HomeStreakCalendarView(streak: session.streakStats) {
                            SoundEngine.shared.play(.whatIsAStreakDropdown)
                            HapticClient.shared.play(.streakCalendarDayOne)
                            showStreakSheet = true
                        }
                        quickBrainMixHeroCard
                        subjectQuickGridSection
                    }
                    .padding(.horizontal, XSMaxMetrics.compactHorizontalPadding)
                    .padding(.top, 10)
                    .padding(.bottom, 28)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showCourseICP) {
                if let slug = selectedCourseSlug {
                    GameICPScreen(courseSlug: slug)
                }
            }
            .sheet(isPresented: $showStreakSheet) {
                HomeStreakDetailSheet()
                    .environmentObject(session)
            }
            .fullScreenCover(item: $activeLessonSelection) { selection in
                LessonContainerSheet(
                    course: selection.course,
                    chapterSlug: selection.chapterSlug,
                    node: selection.node
                )
            }
        }
    }

    private var cozyGreetingHeader: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Chào, \(session.user.displayName)!")
                    .font(.brilliant(.bold, size: 22))
                    .foregroundColor(SakuraTheme.catCocoa)
                Text("Hôm nay cùng luyện trí não nhé")
                    .font(.brilliant(.medium, size: 13))
                    .foregroundColor(BrilliantColors.inkSecondary)
            }

            Spacer()

            // Streak flame pill
            Button {
                SoundEngine.shared.play(.whatIsAStreakDropdown)
                HapticClient.shared.play(.systemImpactLight)
                showStreakSheet = true
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(SakuraTheme.catCaramel)
                    Text("\(session.streakStats.currentStreakLength) ngày")
                        .font(.brilliant(.bold, size: 13))
                        .foregroundColor(SakuraTheme.catCocoa)
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(Capsule().fill(Color.white.opacity(0.95)))
                .overlay(Capsule().strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5))
            }

            // Total XP pill
            HStack(spacing: 5) {
                Image(systemName: "sparkles")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(SakuraTheme.sakuraDeep)
                Text("\(session.user.totalXP) XP")
                    .font(.brilliant(.bold, size: 13))
                    .foregroundColor(SakuraTheme.catCocoa)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(Capsule().fill(SakuraTheme.sakuraBlush.opacity(0.75)))
            .overlay(Capsule().strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5))
        }
    }

    private var catMotivationCard: some View {
        Button {
            SoundEngine.shared.play(.lightweightChoice)
            HapticClient.shared.play(.systemImpactLight)
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                tipIndex = (tipIndex + 1) % catTips.count
            }
        } label: {
            HStack(spacing: 12) {
                AnimatedCatMascotView(mood: .happy, size: 74, showSakuraFlower: true)

                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Text("Mèo Sakura")
                            .font(.brilliant(.bold, size: 13))
                            .foregroundColor(SakuraTheme.sakuraDeep)
                        Spacer()
                        Image(systemName: "pawprint.fill")
                            .font(.system(size: 11))
                            .foregroundColor(SakuraTheme.sakuraPink)
                    }
                    Text(catTips[tipIndex])
                        .font(.brilliant(.medium, size: 14))
                        .foregroundColor(SakuraTheme.catCocoa)
                        .multilineTextAlignment(.leading)
                        .lineSpacing(3)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white.opacity(0.94))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
            )
            .shadow(color: SakuraTheme.sakuraPink.opacity(0.14), radius: 8, y: 4)
        }
        .buttonStyle(WarmBouncyButtonStyle())
    }

    private var quickBrainMixHeroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.85))
                        .frame(width: 44, height: 44)
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(SakuraTheme.sakuraDeep)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("LUYỆN TỔNG HỢP")
                        .font(.brilliant(.bold, size: 11))
                        .foregroundColor(SakuraTheme.sakuraDeep)
                    Text("Luyện trí não tổng hợp")
                        .font(.brilliant(.bold, size: 20))
                        .foregroundColor(SakuraTheme.catCocoa)
                }

                Spacer()
            }

            Text("Thử sức 5-6 câu hỏi nhanh kết hợp Toán · Lý · Hoá · Sinh để đánh thức sự nhạy bén mỗi ngày.")
                .font(.brilliant(.regular, size: 14))
                .foregroundColor(SakuraTheme.catCocoa.opacity(0.86))
                .lineSpacing(3)

            Button {
                SoundEngine.shared.play(.startLesson)
                HapticClient.shared.play(.gameboardICPBlorbStartLesson)
                let mix = session.makeQuickBrainMixCourse()
                activeLessonSelection = LessonLaunchSelection(
                    course: mix.course,
                    chapterSlug: mix.chapterSlug,
                    node: mix.node
                )
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                    Text("Bắt đầu ngay")
                }
                .font(.brilliant(.bold, size: 16))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [SakuraTheme.sakuraDeep, SakuraTheme.sakuraPink],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .shadow(color: SakuraTheme.sakuraDeep.opacity(0.28), radius: 6, y: 3)
            }
            .buttonStyle(WarmBouncyButtonStyle())

            Button {
                SoundEngine.shared.play(.lightweightChoice)
                HapticClient.shared.play(.systemImpactLight)
                launchAIGeneratedQuiz()
            } label: {
                HStack(spacing: 8) {
                    if isGeneratingAIQuiz {
                        ProgressView()
                            .tint(SakuraTheme.sakuraDeep)
                    } else {
                        Image(systemName: "wand.and.stars")
                    }
                    Text(isGeneratingAIQuiz ? "Mèo Sakura AI đang soạn đề..." : "Tạo đề mới với Mèo Sakura AI")
                }
                .font(.brilliant(.bold, size: 14))
                .foregroundColor(SakuraTheme.sakuraDeep)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.92))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(SakuraTheme.sakuraPink.opacity(0.65), lineWidth: 1.4)
                )
            }
            .buttonStyle(WarmBouncyButtonStyle())
            .disabled(isGeneratingAIQuiz)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [SakuraTheme.sakuraBlush, Color.white],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(SakuraTheme.sakuraPink.opacity(0.55), lineWidth: 1.5)
        )
        .shadow(color: SakuraTheme.sakuraPink.opacity(0.18), radius: 10, y: 4)
    }

    private var subjectQuickGridSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("4 Môn Tự Nhiên")
                    .font(.brilliant(.bold, size: 18))
                    .foregroundColor(SakuraTheme.catCocoa)
                Spacer()
                Button("Xem tất cả") {
                    SoundEngine.shared.play(.lightweightChoice)
                    session.selectedTabIndex = 1
                }
                .font(.brilliant(.bold, size: 14))
                .foregroundColor(SakuraTheme.sakuraDeep)
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(NaturalScienceSubject.allCases) { subject in
                    subjectGridCard(for: subject)
                }
            }
        }
    }

    private func subjectGridCard(for subject: NaturalScienceSubject) -> some View {
        let subjectCourses = session.courses.filter { $0.naturalSubject == subject }
        let avgProgress: Double = {
            guard !subjectCourses.isEmpty else { return 0 }
            return subjectCourses.map(\.percentComplete).reduce(0, +) / Double(subjectCourses.count)
        }()
        let accent = Color(hex: subject.accentHex)
        let stats = session.subjectStats[subject.rawValue]

        return Button {
            SoundEngine.shared.play(.startLesson)
            HapticClient.shared.play(.gameboardICPBlorbStartLesson)
            if let nextCourse = subjectCourses.first(where: { $0.firstIncompleteNode != nil }) ?? subjectCourses.first,
               let node = nextCourse.firstIncompleteNode {
                let chapterSlug = nextCourse.chapters.first(where: { ch in
                    ch.nodes.contains(where: { $0.slug == node.slug })
                })?.slug ?? nextCourse.chapters.first?.slug ?? "ch1"
                activeLessonSelection = LessonLaunchSelection(
                    course: nextCourse,
                    chapterSlug: chapterSlug,
                    node: node
                )
            } else {
                session.selectedTabIndex = 1
            }
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill(accent.opacity(0.18))
                            .frame(width: 38, height: 38)
                        Image(systemName: subject.systemIcon)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(accent)
                    }
                    Spacer()
                    if let stats, stats.totalAnswered > 0 {
                        Text("\(stats.accuracyPercent)%")
                            .font(.brilliant(.bold, size: 11))
                            .foregroundColor(accent)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(accent.opacity(0.14)))
                    } else {
                        Text("\(subjectCourses.count) bài")
                            .font(.brilliant(.bold, size: 11))
                            .foregroundColor(SakuraTheme.catCocoa.opacity(0.75))
                    }
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(subject.title)
                        .font(.brilliant(.bold, size: 16))
                        .foregroundColor(SakuraTheme.catCocoa)
                    Text(subject.tagline)
                        .font(.brilliant(.regular, size: 12))
                        .foregroundColor(BrilliantColors.inkSecondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 0)

                CatPawProgressBar(progress: avgProgress, accentColor: accent)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 152, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white, accent.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(accent.opacity(0.32), lineWidth: 1.5)
            )
            .shadow(color: accent.opacity(0.12), radius: 6, y: 3)
        }
        .buttonStyle(WarmBouncyButtonStyle())
    }

    private func launchAIGeneratedQuiz() {
        guard !isGeneratingAIQuiz else { return }
        isGeneratingAIQuiz = true
        let mongoCfg = session.mongoSyncConfig
        Task {
            do {
                let steps = try await GeminiCoachService.shared.generateQuizSteps(
                    subjectLabel: "Tổng hợp Toán, Vật lý, Hoá học, Sinh học",
                    count: 4,
                    mongoConfig: mongoCfg
                )
                let aiQuiz = session.makeAIGeneratedBrainCourse(steps: steps)
                isGeneratingAIQuiz = false
                SoundEngine.shared.play(.startLesson)
                activeLessonSelection = LessonLaunchSelection(
                    course: aiQuiz.course,
                    chapterSlug: aiQuiz.chapterSlug,
                    node: aiQuiz.node
                )
            } catch {
                isGeneratingAIQuiz = false
                let fallback = session.makeQuickBrainMixCourse()
                session.showToast("Dùng bộ câu hỏi tổng hợp sẵn trên máy nhé!", isError: false)
                activeLessonSelection = LessonLaunchSelection(
                    course: fallback.course,
                    chapterSlug: fallback.chapterSlug,
                    node: fallback.node
                )
            }
        }
    }
}

// MARK: - Home Streak Calendar Card & Sheet
// Port of HomeStreakCalendarView.swift & HomeStreakDetailSheet.swift (0x10017d8b4)
public struct HomeStreakCalendarView: View {
    public let streak: StreakStats
    public let onTap: () -> Void

    public init(streak: StreakStats, onTap: @escaping () -> Void) {
        self.streak = streak
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "pawprint.fill")
                            .font(.system(size: 13))
                            .foregroundColor(SakuraTheme.sakuraDeep)
                        Text(streak.currentStreakLength > 0 ? "Chuỗi \(streak.currentStreakLength) ngày liên tiếp" : "Bắt đầu chuỗi hôm nay")
                            .font(.brilliant(.bold, size: 15))
                            .foregroundColor(SakuraTheme.catCocoa)
                    }
                    Spacer()
                    Text("\(streak.problemsAttemptedToday)/\(streak.problemsRequiredToday) mục tiêu")
                        .font(.brilliant(.medium, size: 12))
                        .foregroundColor(BrilliantColors.inkSecondary)
                }

                HStack(spacing: 6) {
                    ForEach(streak.recentDays) { day in
                        VStack(spacing: 6) {
                            ZStack {
                                if day.completed {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [SakuraTheme.sakuraDeep, SakuraTheme.sakuraPink],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 34, height: 34)
                                    Image(systemName: "pawprint.fill")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                } else {
                                    Circle()
                                        .fill(SakuraTheme.sakuraBlush.opacity(0.55))
                                        .frame(width: 34, height: 34)
                                    if day.isToday {
                                        Circle()
                                            .strokeBorder(SakuraTheme.sakuraDeep, lineWidth: 2)
                                            .frame(width: 34, height: 34)
                                        Image(systemName: "sparkles")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(SakuraTheme.sakuraDeep)
                                    }
                                }
                            }
                            Text(day.shortLabel)
                                .font(.brilliant(day.isToday ? .bold : .medium, size: 12))
                                .foregroundColor(day.isToday ? SakuraTheme.sakuraDeep : BrilliantColors.inkSecondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white.opacity(0.95))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
            )
            .shadow(color: SakuraTheme.sakuraPink.opacity(0.12), radius: 6, y: 3)
        }
        .buttonStyle(WarmBouncyButtonStyle())
    }
}

public struct HomeStreakDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: SessionStore

    public init() {}

    public var body: some View {
        NavigationStack {
            ZStack {
                SakuraTheme.creamBackground.ignoresSafeArea()
                SakuraPetalsBackgroundView(petalCount: 10, opacity: 0.35)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        AnimatedCatMascotView(mood: .cheering, size: 96, showSakuraFlower: true)
                            .padding(.top, 10)

                        Text("Chuỗi \(session.streakStats.currentStreakLength) ngày")
                            .font(.brilliant(.bold, size: 28))
                            .foregroundColor(SakuraTheme.catCocoa)

                        Text("Duy trì luyện tập mỗi ngày giúp trí não ghi nhớ sâu và phản xạ nhanh hơn gấp nhiều lần!")
                            .font(.brilliant(.regular, size: 15))
                            .foregroundColor(BrilliantColors.inkSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)

                        HomeStreakCalendarView(streak: session.streakStats) {}

                        HStack(spacing: 12) {
                            statCard(
                                title: "Chuỗi dài nhất",
                                value: "\(session.streakStats.historicLongestStreakDays) ngày",
                                icon: "crown.fill",
                                color: SakuraTheme.catCaramel
                            )
                            statCard(
                                title: "Lá chắn chuỗi",
                                value: "\(session.streakStats.numAvailableStreakCharges) / \(session.streakStats.maxNumStreakCharges)",
                                icon: "bolt.fill",
                                color: SakuraTheme.sakuraDeep
                            )
                        }
                    }
                    .padding(XSMaxMetrics.standardHorizontalPadding)
                }
            }
            .navigationTitle("Chi tiết chuỗi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Đóng") { dismiss() }
                        .foregroundColor(SakuraTheme.sakuraDeep)
                }
            }
        }
    }

    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            Text(value)
                .font(.brilliant(.bold, size: 18))
                .foregroundColor(SakuraTheme.catCocoa)
            Text(title)
                .font(.brilliant(.regular, size: 12))
                .foregroundColor(BrilliantColors.inkSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.95))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
        )
    }
}
