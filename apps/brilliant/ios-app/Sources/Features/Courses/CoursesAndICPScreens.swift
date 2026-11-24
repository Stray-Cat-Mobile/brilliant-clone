import SwiftUI

public struct LessonLaunchSelection: Identifiable, Equatable {
    public var id: String { "\(course.slug)-\(node.slug)" }
    public let course: CourseSummary
    public let chapterSlug: String
    public let node: ICPLessonNode
}

// MARK: - Course Directory Screen
// Port of CourseDirectoryScreen.swift (0x1000c99a4) & LLPDirectoryView.swift
public struct CourseDirectoryScreen: View {
    @EnvironmentObject private var session: SessionStore
    @State private var searchText: String = ""
    @State private var selectedFilter: String = "All"
    @State private var selectedCourseSlug: String?
    @State private var showCourseICP: Bool = false

    private let filters = ["All", "Foundational Math", "Computer Science", "Data & AI", "Science", "Electives"]

    public init() {}

    private var filteredCourses: [CourseSummary] {
        session.courses.filter { course in
            let matchesFilter = selectedFilter == "All" || course.category == selectedFilter || (selectedFilter == "Electives" && course.isElective)
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesSearch = q.isEmpty || course.title.lowercased().contains(q) || course.subtitle.lowercased().contains(q)
            return matchesFilter && matchesSearch
        }
    }

    public var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    llpDirectorySection
                    filterPillsRow
                    coursesListSection
                }
                .padding(.horizontal, XSMaxMetrics.compactHorizontalPadding)
                .padding(.vertical, 12)
            }
            .background(BrilliantColors.backgroundSecondary.ignoresSafeArea())
            .navigationTitle("Courses")
            .searchable(text: $searchText, prompt: "Search courses, AI, math, physics...")
            .navigationDestination(isPresented: $showCourseICP) {
                if let slug = selectedCourseSlug {
                    GameICPScreen(courseSlug: slug)
                }
            }
            .onChange(of: session.pendingDeepLinkCourseSlug) { newSlug in
                if let slug = newSlug {
                    selectedCourseSlug = slug
                    showCourseICP = true
                    session.pendingDeepLinkCourseSlug = nil
                }
            }
        }
    }

    private var llpDirectorySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Learning Paths")
                .font(.brilliant(.bold, size: 18))
                .foregroundColor(BrilliantColors.inkPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(session.learningPaths) { path in
                        Button {
                            SoundEngine.shared.play(.lightweightChoice)
                            HapticClient.shared.play(.systemImpactLight)
                            session.enrollInLearningPath(slug: path.slug)
                            session.showToast("Switched active path to \(path.title)")
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    BrilliantAssetImage(path.iconName, fallbackSystemName: "map.fill")
                                        .frame(width: 34, height: 34)
                                    Spacer()
                                    if path.isEnrolled {
                                        Text("ACTIVE")
                                            .font(.brilliant(.bold, size: 10))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 3)
                                            .background(Capsule().fill(path.colorScheme.color))
                                    }
                                }
                                Text(path.title)
                                    .font(.brilliant(.bold, size: 16))
                                    .foregroundColor(BrilliantColors.inkPrimary)
                                Text(path.subtitle)
                                    .font(.brilliant(.regular, size: 12))
                                    .foregroundColor(BrilliantColors.inkSecondary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                            }
                            .padding(14)
                            .frame(width: 224, alignment: .topLeading)
                            .cardWithShadow(
                                cornerRadius: 16,
                                borderColor: path.isEnrolled ? path.colorScheme.color : BrilliantColors.borderSubtle,
                                shadowOffset: 3
                            )
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private var filterPillsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(filters, id: \.self) { category in
                    Button(category) {
                        SoundEngine.shared.play(.lightweightChoice)
                        HapticClient.shared.play(.tabControlButton)
                        selectedFilter = category
                    }
                    .buttonStyle(PillButtonStyle(isSelected: selectedFilter == category, accentColor: BrilliantColors.inkPrimary))
                }
            }
        }
    }

    private var coursesListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(filteredCourses.count) Courses")
                .font(.brilliant(.bold, size: 16))
                .foregroundColor(BrilliantColors.inkSecondary)

            ForEach(filteredCourses) { course in
                Button {
                    SoundEngine.shared.play(.lightweightChoice)
                    HapticClient.shared.play(.systemImpactLight)
                    selectedCourseSlug = course.slug
                    showCourseICP = true
                } label: {
                    HStack(spacing: 14) {
                        BrilliantAssetImage(course.imageName, fallbackSystemName: "book.closed.fill")
                            .frame(width: 54, height: 54)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text(course.title)
                                    .font(.brilliant(.bold, size: 16))
                                    .foregroundColor(BrilliantColors.inkPrimary)
                                if course.isNew {
                                    Text("NEW")
                                        .font(.brilliant(.bold, size: 10))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Capsule().fill(BrilliantColors.brandGreen))
                                }
                            }
                            Text(course.subtitle)
                                .font(.brilliant(.regular, size: 13))
                                .foregroundColor(BrilliantColors.inkSecondary)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)

                            HStack(spacing: 8) {
                                Text(course.courseLengthDescription)
                                    .font(.brilliant(.medium, size: 12))
                                    .foregroundColor(course.colorScheme.color)
                                if course.isInProgress {
                                    Text("· \(Int(round(course.percentComplete * 100)))% complete")
                                        .font(.brilliant(.medium, size: 12))
                                        .foregroundColor(BrilliantColors.inkSecondary)
                                }
                            }
                        }

                        Spacer()
                        if course.isPremium && !session.user.isPremium {
                            BrilliantAssetImage("padlock", fallbackSystemName: "lock.fill")
                                .frame(width: 18, height: 18)
                        } else {
                            Image(systemName: "chevron.right")
                                .foregroundColor(BrilliantColors.inkSecondary)
                        }
                    }
                    .padding(14)
                    .cardWithShadow(cornerRadius: 16, shadowOffset: 3)
                }
            }
        }
    }
}

// MARK: - Gamified Individual Course Page (GameICPScreen)
// Port of GameICPScreen.swift, GameICPGameBoardView.swift, ICPNavBarView.swift, ICPRestartSheet.swift
public struct GameICPScreen: View {
    @EnvironmentObject private var session: SessionStore
    public let courseSlug: String
    @State private var selectedNode: LessonLaunchSelection?
    @State private var showCourseInfo = false
    @State private var showRestartConfirm = false

    public init(courseSlug: String) {
        self.courseSlug = courseSlug
    }

    private var course: CourseSummary {
        session.courses.first(where: { $0.slug == courseSlug }) ?? session.courses[0]
    }

    public var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    // Header Banner
                    VStack(spacing: 12) {
                        BrilliantAssetImage(course.imageName, fallbackSystemName: "sparkles")
                            .frame(width: 72, height: 72)
                        Text(course.difficultyAndCategoryName)
                            .font(.brilliant(.bold, size: 12))
                            .foregroundColor(course.colorScheme.color)
                        Text(course.title)
                            .font(.brilliant(.bold, size: 24))
                            .foregroundColor(BrilliantColors.inkPrimary)
                            .multilineTextAlignment(.center)
                        Text(course.subtitle)
                            .font(.brilliant(.regular, size: 14))
                            .foregroundColor(BrilliantColors.inkSecondary)
                            .multilineTextAlignment(.center)
                        CustomProgressView(progress: course.percentComplete, fillColor: course.colorScheme.color, height: 8)
                            .padding(.horizontal, 36)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity)
                    .cardWithShadow(cornerRadius: 20, shadowOffset: 3)

                    // Serpentine GameBoard per chapter
                    ForEach(course.chapters) { chapter in
                        VStack(spacing: 18) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("CHAPTER \(chapter.number)")
                                        .font(.brilliant(.bold, size: 11))
                                        .foregroundColor(course.colorScheme.color)
                                    Text(chapter.title)
                                        .font(.brilliant(.bold, size: 18))
                                        .foregroundColor(BrilliantColors.inkPrimary)
                                }
                                Spacer()
                                Text("\(chapter.completedCount)/\(chapter.nodes.count)")
                                    .font(.brilliant(.bold, size: 13))
                                    .foregroundColor(BrilliantColors.inkSecondary)
                            }
                            .padding(.horizontal, 4)

                            ForEach(Array(chapter.nodes.enumerated()), id: \.element.id) { idx, node in
                                VStack(spacing: 10) {
                                    if idx > 0 {
                                        Rectangle()
                                            .fill(node.state == .completed ? course.colorScheme.color : BrilliantColors.borderSubtle)
                                            .frame(width: 4, height: 26)
                                            .offset(x: CGFloat(node.horizontalOffset * 44))
                                    }

                                    Button {
                                        handleTapNode(node, chapter: chapter)
                                    } label: {
                                        VStack(spacing: 8) {
                                            ZStack {
                                                BrilliantAssetImage(nodeAssetName(for: node), fallbackSystemName: "circle.fill")
                                                    .frame(width: 82, height: 92)
                                                if node.state == .completed {
                                                    Image(systemName: "checkmark")
                                                        .font(.system(size: 22, weight: .bold))
                                                        .foregroundColor(.white)
                                                        .offset(y: -6)
                                                } else if node.state == .premiumLocked && !session.user.isPremium {
                                                    Image(systemName: "lock.fill")
                                                        .font(.system(size: 20, weight: .bold))
                                                        .foregroundColor(.white)
                                                        .offset(y: -6)
                                                } else {
                                                    Image(systemName: node.type == .practice ? "bolt.fill" : "play.fill")
                                                        .font(.system(size: 20, weight: .bold))
                                                        .foregroundColor(.white)
                                                        .offset(y: -6)
                                                }
                                            }

                                            Text(node.title)
                                                .font(.brilliant(.bold, size: 14))
                                                .foregroundColor(BrilliantColors.inkPrimary)
                                            Text("+\(node.xpReward) XP")
                                                .font(.brilliant(.medium, size: 11))
                                                .foregroundColor(BrilliantColors.inkSecondary)
                                        }
                                        .offset(x: CGFloat(node.horizontalOffset * 58))
                                    }
                                }
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .cardWithShadow(cornerRadius: 20, shadowOffset: 3)
                    }

                    Spacer(minLength: 78)
                }
                .padding(.horizontal, XSMaxMetrics.compactHorizontalPadding)
                .padding(.top, 12)
            }
            .background(BrilliantColors.backgroundSecondary.ignoresSafeArea())

            if let nextNode = course.firstIncompleteNode, let firstCh = course.chapters.first {
                Button("Start \(nextNode.title)") {
                    handleTapNode(nextNode, chapter: firstCh)
                }
                .buttonStyle(OffsetButtonStyle(backgroundColor: course.colorScheme.color, lipColor: course.colorScheme.shadowColor))
                .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
                .padding(.bottom, 12)
            }
        }
        .navigationTitle(course.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        showCourseInfo = true
                    } label: {
                        Label("Course info", systemImage: "info.circle")
                    }
                    Button(role: .destructive) {
                        showRestartConfirm = true
                    } label: {
                        Label("Restart course", systemImage: "arrow.counterclockwise")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .alert("Start over?", isPresented: $showRestartConfirm) {
            Button("Restart", role: .destructive) {
                session.restartCourse(slug: course.slug)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(NSLocalizedString("alertConfirmRestartMsg", comment: "Confirm restart"))
        }
        .sheet(isPresented: $showCourseInfo) {
            CourseInfoSectionSheet(course: course)
        }
        .fullScreenCover(item: $selectedNode) { launch in
            LessonContainerSheet(course: launch.course, chapterSlug: launch.chapterSlug, node: launch.node)
        }
    }

    private func handleTapNode(_ node: ICPLessonNode, chapter: ICPChapter) {
        if node.isPremiumOnly && !session.user.isPremium {
            SoundEngine.shared.play(.missedScore)
            HapticClient.shared.play(.lessonError)
            session.showToast("This is a Premium-only lesson")
            session.shouldPresentPaywallSheet = true
            return
        }
        SoundEngine.shared.play(.startLesson)
        HapticClient.shared.play(.gameboardICPBlorbStartLesson)
        selectedNode = LessonLaunchSelection(course: course, chapterSlug: chapter.slug, node: node)
    }

    private func nodeAssetName(for node: ICPLessonNode) -> String {
        if node.state == .premiumLocked && !session.user.isPremium {
            return "node_premium_iri_padlock"
        }
        if node.state == .completed {
            switch course.colorScheme {
            case .green: return "node_complete_0_green"
            case .blue: return "node_complete_1_blue"
            case .red: return "node_complete_2_red"
            case .orange: return "node_complete_3_orange"
            case .yellow: return "node_complete_4_yellow"
            case .purple: return "node_complete_5_purple"
            default: return "node_complete_0_green"
            }
        }
        return "node_incomplete"
    }
}

public struct CourseInfoSectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    public let course: CourseSummary

    public var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    BrilliantAssetImage(course.imageName, fallbackSystemName: "book.fill")
                        .frame(width: 56, height: 56)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(course.title)
                            .font(.brilliant(.bold, size: 20))
                        Text(course.difficultyAndCategoryName)
                            .font(.brilliant(.medium, size: 13))
                            .foregroundColor(BrilliantColors.inkSecondary)
                    }
                }
                Text(course.subtitle)
                    .font(.brilliant(.regular, size: 15))
                Divider()
                ForEach(course.chapters) { chapter in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Chapter \(chapter.number): \(chapter.title)")
                            .font(.brilliant(.bold, size: 16))
                        Text(chapter.description)
                            .font(.brilliant(.regular, size: 14))
                            .foregroundColor(BrilliantColors.inkSecondary)
                    }
                }
                Spacer()
            }
            .padding(20)
            .navigationTitle("About Course")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
