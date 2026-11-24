import SwiftUI

// MARK: - Home Screen (HomeV3 + Streaks + Content Metering)
// Port of HomeScreen, HomeV3CardCarousel, HomeStreakCalendarView, HomeStreakDetailSheet
public struct HomeScreen: View {
    @EnvironmentObject private var session: SessionStore
    @State private var selectedCourseSlug: String?
    @State private var showCourseICP: Bool = false
    @State private var activeLessonSelection: LessonLaunchSelection?
    @State private var showStreakSheet = false

    public init() {}

    private var activeLearningPath: LearningPath {
        session.learningPaths.first(where: { $0.isEnrolled }) ?? session.learningPaths[0]
    }

    private var primaryCourse: CourseSummary {
        if let slug = activeLearningPath.courseSlugs.first,
           let matched = session.courses.first(where: { $0.slug == slug }) {
            return matched
        }
        return session.courses.first(where: { $0.isInProgress }) ?? session.courses[0]
    }

    public var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    topStreakHeader
                    HomeStreakCalendarView(streak: session.streakStats) {
                        SoundEngine.shared.play(.whatIsAStreakDropdown)
                        HapticClient.shared.play(.streakCalendarDayOne)
                        showStreakSheet = true
                    }

                    if !session.user.isPremium {
                        ContentMeteringBannerView(metering: session.meteringState) {
                            session.shouldPresentPaywallSheet = true
                        }
                    }

                    homePrimaryCourseHero
                    OnDemandPracticeBanner {
                        let practiceCourse = session.courses.first(where: { $0.firstIncompleteNode != nil }) ?? session.courses[0]
                        if let node = practiceCourse.firstIncompleteNode {
                            activeLessonSelection = LessonLaunchSelection(course: practiceCourse, chapterSlug: practiceCourse.chapters[0].slug, node: node)
                        }
                    }

                    if !session.user.isPremium {
                        SaleBannerView {
                            session.shouldPresentPaywallSheet = true
                        }
                    }

                    recommendedCoursesSection
                }
                .padding(.horizontal, XSMaxMetrics.compactHorizontalPadding)
                .padding(.top, 10)
                .padding(.bottom, 28)
            }
            .background(BrilliantColors.backgroundSecondary.ignoresSafeArea())
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showCourseICP) {
                if let slug = selectedCourseSlug {
                    GameICPScreen(courseSlug: slug)
                }
            }
            .sheet(isPresented: $showStreakSheet) {
                HomeStreakDetailSheet()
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

    private var topStreakHeader: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Hi, \(session.user.displayName)")
                    .font(.brilliant(.bold, size: 22))
                    .foregroundColor(BrilliantColors.inkPrimary)
                Text(activeLearningPath.title)
                    .font(.brilliant(.medium, size: 13))
                    .foregroundColor(BrilliantColors.inkSecondary)
            }

            Spacer()

            // Streak badge button (0x101557ab0 clicked_streak_counter)
            Button {
                SoundEngine.shared.play(.whatIsAStreakDropdown)
                HapticClient.shared.play(.systemImpactLight)
                showStreakSheet = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(BrilliantColors.brandOrange)
                    Text("\(session.streakStats.currentStreakLength)")
                        .font(.brilliant(.bold, size: 15))
                        .foregroundColor(BrilliantColors.inkPrimary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(BrilliantColors.cardSurface))
                .overlay(Capsule().strokeBorder(BrilliantColors.borderSubtle, lineWidth: 1.5))
            }

            // Battery streak charges
            Button {
                showStreakSheet = true
            } label: {
                HStack(spacing: 4) {
                    BrilliantAssetImage("charge_battery", fallbackSystemName: "bolt.fill")
                        .frame(width: 22, height: 14)
                    Text("\(session.streakStats.numAvailableStreakCharges)")
                        .font(.brilliant(.bold, size: 14))
                        .foregroundColor(BrilliantColors.inkPrimary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(Capsule().fill(BrilliantColors.cardSurface))
                .overlay(Capsule().strokeBorder(BrilliantColors.borderSubtle, lineWidth: 1.5))
            }
        }
    }

    private var homePrimaryCourseHero: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                BrilliantAssetImage(primaryCourse.imageName, fallbackSystemName: "function")
                    .frame(width: 52, height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(primaryCourse.difficultyAndCategoryName.uppercased())
                        .font(.brilliant(.bold, size: 11))
                        .foregroundColor(primaryCourse.colorScheme.color)
                    Text(primaryCourse.title)
                        .font(.brilliant(.bold, size: 20))
                        .foregroundColor(BrilliantColors.inkPrimary)
                }

                Spacer()
            }

            if let currentNode = primaryCourse.firstIncompleteNode {
                Text("UP NEXT · \(currentNode.title)")
                    .font(.brilliant(.bold, size: 12))
                    .foregroundColor(BrilliantColors.inkSecondary)

                Text(currentNode.subtitle)
                    .font(.brilliant(.regular, size: 14))
                    .foregroundColor(BrilliantColors.inkSecondary)
            }

            CustomProgressView(progress: primaryCourse.percentComplete, fillColor: primaryCourse.colorScheme.color, height: 9)

            HStack(spacing: 10) {
                Button("Continue learning") {
                    SoundEngine.shared.play(.startLesson)
                    HapticClient.shared.play(.gameboardICPBlorbStartLesson)
                    if let node = primaryCourse.firstIncompleteNode {
                        activeLessonSelection = LessonLaunchSelection(
                            course: primaryCourse,
                            chapterSlug: primaryCourse.chapters.first?.slug ?? "ch1",
                            node: node
                        )
                    }
                }
                .buttonStyle(OffsetButtonStyle())

                Button {
                    SoundEngine.shared.play(.lightweightChoice)
                    selectedCourseSlug = primaryCourse.slug
                    showCourseICP = true
                } label: {
                    Image(systemName: "map.fill")
                        .font(.system(size: 18))
                        .foregroundColor(BrilliantColors.inkPrimary)
                        .frame(width: 50, height: 50)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(BrilliantColors.elevatedSurface))
                }
            }
        }
        .padding(18)
        .cardWithShadow(cornerRadius: 20, shadowOffset: 4)
    }

    private var recommendedCoursesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Jump back in")
                    .font(.brilliant(.bold, size: 18))
                    .foregroundColor(BrilliantColors.inkPrimary)
                Spacer()
                Button("All courses") {
                    session.selectedTabIndex = 1
                }
                .font(.brilliant(.bold, size: 14))
                .foregroundColor(BrilliantColors.brandBlue)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(session.courses) { course in
                        Button {
                            SoundEngine.shared.play(.lightweightChoice)
                            selectedCourseSlug = course.slug
                            showCourseICP = true
                        } label: {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    BrilliantAssetImage(course.imageName, fallbackSystemName: "book.fill")
                                        .frame(width: 38, height: 38)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    Spacer()
                                    if course.isNew {
                                        Text("NEW")
                                            .font(.brilliant(.bold, size: 10))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 3)
                                            .background(Capsule().fill(BrilliantColors.brandGreen))
                                    } else if course.isPremium && !session.user.isPremium {
                                        BrilliantAssetImage("padlock", fallbackSystemName: "lock.fill")
                                            .frame(width: 14, height: 14)
                                    }
                                }

                                Text(course.title)
                                    .font(.brilliant(.bold, size: 15))
                                    .foregroundColor(BrilliantColors.inkPrimary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)

                                Text(course.category)
                                    .font(.brilliant(.regular, size: 12))
                                    .foregroundColor(BrilliantColors.inkSecondary)

                                Spacer(minLength: 0)
                                CustomProgressView(progress: course.percentComplete, fillColor: course.colorScheme.color, height: 6)
                            }
                            .padding(14)
                            .frame(width: 175, height: 162, alignment: .topLeading)
                            .cardWithShadow(cornerRadius: 16, shadowOffset: 3)
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }
}

// MARK: - Home Streak Calendar Card & Sheet
// Port of HomeStreakCalendarView.swift & HomeStreakDetailSheet.swift (0x10017d8b4)
public struct HomeStreakCalendarView: View {
    public let streak: StreakStats
    public let onTap: () -> Void

    public var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                HStack {
                    Text(streak.currentStreakLength > 0 ? "\(streak.currentStreakLength)-day streak" : "Start your streak today")
                        .font(.brilliant(.bold, size: 16))
                        .foregroundColor(BrilliantColors.inkPrimary)
                    Spacer()
                    Text("\(streak.problemsAttemptedToday)/\(streak.problemsRequiredToday) daily goal")
                        .font(.brilliant(.medium, size: 12))
                        .foregroundColor(BrilliantColors.inkSecondary)
                }

                HStack(spacing: 8) {
                    ForEach(streak.recentDays) { day in
                        VStack(spacing: 6) {
                            ZStack {
                                Circle()
                                    .fill(day.completed ? BrilliantColors.brandOrange : BrilliantColors.elevatedSurface)
                                    .frame(width: 36, height: 36)
                                if day.completed {
                                    Image(systemName: "flame.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(.white)
                                } else if day.isToday {
                                    Circle()
                                        .strokeBorder(BrilliantColors.brandOrange, lineWidth: 2)
                                        .frame(width: 36, height: 36)
                                }
                            }
                            Text(day.shortLabel)
                                .font(.brilliant(day.isToday ? .bold : .medium, size: 12))
                                .foregroundColor(day.isToday ? BrilliantColors.brandOrange : BrilliantColors.inkSecondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(16)
            .cardWithShadow(cornerRadius: 18, shadowOffset: 3)
        }
    }
}

public struct HomeStreakDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: SessionStore
    @State private var showShareSheet = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    BrilliantAssetImage("KojiHoldingStreak", fallbackSystemName: "flame.fill")
                        .frame(width: 96, height: 96)
                        .padding(.top, 10)

                    Text("\(session.streakStats.currentStreakLength)-Day Streak")
                        .font(.brilliant(.bold, size: 28))
                        .foregroundColor(BrilliantColors.inkPrimary)

                    Text("People with a 3-day streak are 12x more likely to complete a course.")
                        .font(.brilliant(.regular, size: 15))
                        .foregroundColor(BrilliantColors.inkSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    HomeStreakCalendarView(streak: session.streakStats) {}

                    HStack(spacing: 12) {
                        statCard(title: "Best Streak", value: "\(session.streakStats.historicLongestStreakDays) days", icon: "crown.fill", color: BrilliantColors.brandYellow)
                        statCard(title: "Streak Charges", value: "\(session.streakStats.numAvailableStreakCharges) / \(session.streakStats.maxNumStreakCharges)", icon: "bolt.fill", color: BrilliantColors.brandBlue)
                    }

                    Button {
                        SoundEngine.shared.play(.streakCelebration)
                        showShareSheet = true
                    } label: {
                        HStack {
                            BrilliantAssetImage("HomeStreakSheetShareIcon", fallbackSystemName: "square.and.arrow.up")
                                .frame(width: 22, height: 22)
                            Text("Share streak")
                        }
                    }
                    .buttonStyle(OffsetButtonStyle())
                }
                .padding(XSMaxMetrics.standardHorizontalPadding)
            }
            .navigationTitle("Your Streak")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showShareSheet) {
                ShareScreen(streakCount: session.streakStats.currentStreakLength)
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
                .foregroundColor(BrilliantColors.inkPrimary)
            Text(title)
                .font(.brilliant(.regular, size: 12))
                .foregroundColor(BrilliantColors.inkSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(14)
        .cardWithShadow(cornerRadius: 16, shadowOffset: 2)
    }
}

// MARK: - Banners (Metering, On-Demand Practice, Sale)
// Port of ContentMeteringBannerView.swift, OnDemandPracticeBanner, SaleBannerView
public struct ContentMeteringBannerView: View {
    public let metering: ContentMeteringState
    public let onUpgrade: () -> Void

    public var body: some View {
        Button(action: onUpgrade) {
            HStack(spacing: 12) {
                BrilliantAssetImage("banner_key_rainbow", fallbackSystemName: "key.fill")
                    .frame(width: 36, height: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(metering.quotaRemaining) of \(metering.quota) free lessons remaining")
                        .font(.brilliant(.bold, size: 14))
                        .foregroundColor(BrilliantColors.inkPrimary)
                    Text("Go Premium for unlimited courses & practice")
                        .font(.brilliant(.regular, size: 12))
                        .foregroundColor(BrilliantColors.inkSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(BrilliantColors.inkSecondary)
            }
            .padding(12)
            .cardWithShadow(cornerRadius: 14, borderColor: BrilliantColors.brandPurple.opacity(0.4), shadowOffset: 2)
        }
    }
}

public struct OnDemandPracticeBanner: View {
    public let action: () -> Void

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                BrilliantAssetImage("odp_lightning", fallbackSystemName: "bolt.circle.fill")
                    .frame(width: 34, height: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Daily Practice Challenge")
                        .font(.brilliant(.bold, size: 15))
                        .foregroundColor(BrilliantColors.inkPrimary)
                    Text("Keep problem-solving instincts sharp in 5 min")
                        .font(.brilliant(.regular, size: 12))
                        .foregroundColor(BrilliantColors.inkSecondary)
                }
                Spacer()
                BrilliantAssetImage("OnDemandPracticeCaretRight", fallbackSystemName: "chevron.right")
                    .frame(width: 10, height: 16)
            }
            .padding(14)
            .cardWithShadow(cornerRadius: 16, shadowOffset: 2)
        }
    }
}

public struct SaleBannerView: View {
    public let action: () -> Void

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                BrilliantAssetImage("holiday_banner", fallbackSystemName: "sparkles")
                    .frame(width: 64, height: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Unlock Brilliant Premium")
                        .font(.brilliant(.bold, size: 15))
                        .foregroundColor(.white)
                    Text("Try 7 days free · 100+ guided courses")
                        .font(.brilliant(.regular, size: 12))
                        .foregroundColor(.white.opacity(0.88))
                }
                Spacer()
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(LinearGradient(colors: [Color(hex: "#1B1B1F"), Color(hex: "#31364A")], startPoint: .leading, endPoint: .trailing))
            )
        }
    }
}
