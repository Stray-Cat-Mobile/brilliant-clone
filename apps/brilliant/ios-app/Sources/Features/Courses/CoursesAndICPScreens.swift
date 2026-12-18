import SwiftUI

public struct LessonLaunchSelection: Identifiable, Equatable {
    public var id: String { "\(course.slug)-\(node.slug)" }
    public let course: CourseSummary
    public let chapterSlug: String
    public let node: ICPLessonNode

    public init(course: CourseSummary, chapterSlug: String, node: ICPLessonNode) {
        self.course = course
        self.chapterSlug = chapterSlug
        self.node = node
    }
}

// MARK: - Course Directory Screen
// Port of CourseDirectoryScreen.swift (0x1000c99a4) & LLPDirectoryView.swift
public struct CourseDirectoryScreen: View {
    @EnvironmentObject private var session: SessionStore
    @State private var searchText: String = ""
    @State private var selectedFilter: String = "Tất cả"
    @State private var selectedCourseSlug: String?
    @State private var showCourseICP: Bool = false

    private let filters = ["Tất cả", "Toán học", "Vật lý", "Hoá học", "Sinh học"]

    public init() {}

    private var filteredCourses: [CourseSummary] {
        session.courses.filter { course in
            let matchesFilter = selectedFilter == "Tất cả"
                || course.naturalSubject.title == selectedFilter
                || course.category == selectedFilter
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesSearch = q.isEmpty
                || course.title.lowercased().contains(q)
                || course.subtitle.lowercased().contains(q)
                || course.naturalSubject.title.lowercased().contains(q)
                || course.naturalSubject.shortName.lowercased().contains(q)
            return matchesFilter && matchesSearch
        }
    }

    public var body: some View {
        NavigationStack {
            ZStack {
                SakuraTheme.creamBackground.ignoresSafeArea()
                SakuraPetalsBackgroundView(petalCount: 8, opacity: 0.30)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        learningPathsSection
                        filterPillsRow
                        coursesListSection
                    }
                    .padding(.horizontal, XSMaxMetrics.compactHorizontalPadding)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("Môn Tự Nhiên")
            .searchable(text: $searchText, prompt: "Tìm bài luyện Toán, Lý, Hoá, Sinh...")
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

    private var learningPathsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Lộ trình gợi ý")
                .font(.brilliant(.bold, size: 18))
                .foregroundColor(SakuraTheme.catCocoa)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(session.learningPaths) { path in
                        let accent = path.colorScheme.color
                        Button {
                            SoundEngine.shared.play(.lightweightChoice)
                            HapticClient.shared.play(.systemImpactLight)
                            session.enrollInLearningPath(slug: path.slug)
                            session.showToast("Đã chọn lộ trình: \(path.title)")
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    ZStack {
                                        Circle()
                                            .fill(accent.opacity(0.16))
                                            .frame(width: 34, height: 34)
                                        Image(systemName: "pawprint.fill")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(accent)
                                    }
                                    Spacer()
                                    if path.isEnrolled {
                                        Text("ĐANG CHỌN")
                                            .font(.brilliant(.bold, size: 10))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(Capsule().fill(SakuraTheme.sakuraDeep))
                                    }
                                }
                                Text(path.title)
                                    .font(.brilliant(.bold, size: 16))
                                    .foregroundColor(SakuraTheme.catCocoa)
                                    .lineLimit(1)
                                Text(path.subtitle)
                                    .font(.brilliant(.regular, size: 12))
                                    .foregroundColor(BrilliantColors.inkSecondary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                            }
                            .padding(14)
                            .frame(width: 220, alignment: .topLeading)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color.white.opacity(0.95))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .strokeBorder(path.isEnrolled ? SakuraTheme.sakuraDeep : SakuraTheme.warmBorder, lineWidth: path.isEnrolled ? 2 : 1.5)
                            )
                            .shadow(color: SakuraTheme.sakuraPink.opacity(0.12), radius: 5, y: 2)
                        }
                        .buttonStyle(WarmBouncyButtonStyle())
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
                    let isSelected = selectedFilter == category
                    Button {
                        SoundEngine.shared.play(.lightweightChoice)
                        HapticClient.shared.play(.tabControlButton)
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedFilter = category
                        }
                    } label: {
                        Text(category)
                            .font(.brilliant(.bold, size: 13))
                            .foregroundColor(isSelected ? .white : SakuraTheme.catCocoa)
                            .padding(.horizontal, 15)
                            .padding(.vertical, 9)
                            .background(
                                Capsule()
                                    .fill(isSelected ? SakuraTheme.sakuraDeep : Color.white.opacity(0.92))
                            )
                            .overlay(
                                Capsule()
                                    .strokeBorder(isSelected ? SakuraTheme.sakuraDeep : SakuraTheme.warmBorder, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(WarmBouncyButtonStyle())
                }
            }
        }
    }

    private var coursesListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(filteredCourses.count) chủ đề luyện tập")
                .font(.brilliant(.bold, size: 15))
                .foregroundColor(BrilliantColors.inkSecondary)

            if filteredCourses.isEmpty {
                VStack(spacing: 12) {
                    AnimatedCatMascotView(mood: .thinking, size: 80, showSakuraFlower: true)
                    Text("Mèo chưa tìm thấy bài luyện phù hợp")
                        .font(.brilliant(.bold, size: 16))
                        .foregroundColor(SakuraTheme.catCocoa)
                    Text("Hãy thử từ khoá khác hoặc chọn mục \"Tất cả\" nhé!")
                        .font(.brilliant(.regular, size: 13))
                        .foregroundColor(BrilliantColors.inkSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.white.opacity(0.94))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
                )
            } else {
                ForEach(filteredCourses) { course in
                    let subject = course.naturalSubject
                    let accent = Color(hex: subject.accentHex)

                    Button {
                        SoundEngine.shared.play(.lightweightChoice)
                        HapticClient.shared.play(.systemImpactLight)
                        selectedCourseSlug = course.slug
                        showCourseICP = true
                    } label: {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(accent.opacity(0.16))
                                    .frame(width: 54, height: 54)
                                Image(systemName: subject.systemIcon)
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundColor(accent)
                            }

                            VStack(alignment: .leading, spacing: 5) {
                                HStack(spacing: 6) {
                                    Text(subject.shortName.uppercased())
                                        .font(.brilliant(.bold, size: 10))
                                        .foregroundColor(accent)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 2)
                                        .background(Capsule().fill(accent.opacity(0.13)))

                                    if course.isNew {
                                        Text("MỚI")
                                            .font(.brilliant(.bold, size: 10))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 2)
                                            .background(Capsule().fill(SakuraTheme.matchaSage))
                                    }
                                }

                                Text(course.title)
                                    .font(.brilliant(.bold, size: 16))
                                    .foregroundColor(SakuraTheme.catCocoa)
                                    .multilineTextAlignment(.leading)

                                Text(course.subtitle)
                                    .font(.brilliant(.regular, size: 13))
                                    .foregroundColor(BrilliantColors.inkSecondary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)

                                CatPawProgressBar(progress: course.percentComplete, accentColor: accent)
                                    .padding(.top, 2)

                                HStack(spacing: 8) {
                                    Text(course.courseLengthDescription)
                                        .font(.brilliant(.medium, size: 12))
                                        .foregroundColor(accent)
                                    Text("· \(Int(round(course.percentComplete * 100)))% hoàn thành")
                                        .font(.brilliant(.medium, size: 12))
                                        .foregroundColor(BrilliantColors.inkSecondary)
                                }
                            }

                            Spacer(minLength: 4)

                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(SakuraTheme.sakuraDeep)
                        }
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Color.white.opacity(0.95))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
                        )
                        .shadow(color: SakuraTheme.sakuraPink.opacity(0.12), radius: 6, y: 3)
                    }
                    .buttonStyle(WarmBouncyButtonStyle())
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
    @State private var pulseCurrent = false

    public init(courseSlug: String) {
        self.courseSlug = courseSlug
    }

    private var course: CourseSummary {
        session.courses.first(where: { $0.slug == courseSlug })
            ?? session.courses.first
            ?? OfflineFixtures.makeSeededCourses()[0]
    }

    private var subjectColor: Color {
        Color(hex: course.naturalSubject.accentHex)
    }

    public var body: some View {
        ZStack(alignment: .bottom) {
            SakuraTheme.creamBackground.ignoresSafeArea()
            SakuraPetalsBackgroundView(petalCount: 8, opacity: 0.28)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Header Banner
                    VStack(spacing: 12) {
                        AnimatedCatMascotView(mood: .happy, size: 68, showSakuraFlower: true)

                        HStack(spacing: 6) {
                            Image(systemName: course.naturalSubject.systemIcon)
                                .font(.system(size: 12, weight: .bold))
                            Text(course.naturalSubject.title)
                                .font(.brilliant(.bold, size: 12))
                        }
                        .foregroundColor(subjectColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(subjectColor.opacity(0.14)))

                        Text(course.title)
                            .font(.brilliant(.bold, size: 23))
                            .foregroundColor(SakuraTheme.catCocoa)
                            .multilineTextAlignment(.center)

                        Text(course.subtitle)
                            .font(.brilliant(.regular, size: 14))
                            .foregroundColor(BrilliantColors.inkSecondary)
                            .multilineTextAlignment(.center)

                        CatPawProgressBar(progress: course.percentComplete, accentColor: subjectColor)
                            .padding(.horizontal, 28)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(Color.white.opacity(0.96))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
                    )
                    .shadow(color: SakuraTheme.sakuraPink.opacity(0.14), radius: 8, y: 3)

                    // Serpentine Sakura Stepping-Stone Map per Chapter
                    ForEach(course.chapters) { chapter in
                        VStack(spacing: 16) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("CHƯƠNG \(chapter.number)")
                                        .font(.brilliant(.bold, size: 11))
                                        .foregroundColor(subjectColor)
                                    Text(chapter.title)
                                        .font(.brilliant(.bold, size: 18))
                                        .foregroundColor(SakuraTheme.catCocoa)
                                }
                                Spacer()
                                Text("\(chapter.completedCount)/\(chapter.nodes.count)")
                                    .font(.brilliant(.bold, size: 13))
                                    .foregroundColor(SakuraTheme.sakuraDeep)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Capsule().fill(SakuraTheme.sakuraBlush.opacity(0.7)))
                            }

                            ForEach(Array(chapter.nodes.enumerated()), id: \.element.id) { idx, node in
                                VStack(spacing: 10) {
                                    if idx > 0 {
                                        RoundedRectangle(cornerRadius: 2)
                                            .fill(node.state == .completed ? subjectColor : SakuraTheme.warmBorder)
                                            .frame(width: 4, height: 24)
                                            .offset(x: CGFloat(node.horizontalOffset * 42))
                                    }

                                    steppingStoneButton(node: node, chapter: chapter)
                                }
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(Color.white.opacity(0.95))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
                        )
                        .shadow(color: SakuraTheme.sakuraPink.opacity(0.12), radius: 6, y: 3)
                    }

                    Spacer(minLength: 82)
                }
                .padding(.horizontal, XSMaxMetrics.compactHorizontalPadding)
                .padding(.top, 12)
            }

            if let nextNode = course.firstIncompleteNode {
                let targetChapter = course.chapters.first(where: { ch in
                    ch.nodes.contains(where: { $0.slug == nextNode.slug })
                }) ?? course.chapters.first

                if let targetChapter {
                    Button {
                        handleTapNode(nextNode, chapter: targetChapter)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "pawprint.fill")
                            Text("Bắt đầu: \(nextNode.title)")
                        }
                        .font(.brilliant(.bold, size: 16))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [subjectColor, SakuraTheme.sakuraDeep],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                        .shadow(color: SakuraTheme.sakuraDeep.opacity(0.28), radius: 8, y: 4)
                    }
                    .buttonStyle(WarmBouncyButtonStyle())
                    .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
                    .padding(.bottom, 12)
                }
            }
        }
        .navigationTitle(course.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.05).repeatForever(autoreverses: true)) {
                pulseCurrent = true
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        showCourseInfo = true
                    } label: {
                        Label("Thông tin chủ đề", systemImage: "info.circle")
                    }
                    Button(role: .destructive) {
                        showRestartConfirm = true
                    } label: {
                        Label("Học lại từ đầu", systemImage: "arrow.counterclockwise")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(SakuraTheme.sakuraDeep)
                }
            }
        }
        .alert("Học lại từ đầu?", isPresented: $showRestartConfirm) {
            Button("Bắt đầu lại", role: .destructive) {
                session.restartCourse(slug: course.slug)
            }
            Button("Huỷ", role: .cancel) {}
        } message: {
            Text("Tiến trình các bài trong chủ đề này sẽ được đặt lại về ban đầu.")
        }
        .sheet(isPresented: $showCourseInfo) {
            CourseInfoSectionSheet(course: course)
        }
        .fullScreenCover(item: $selectedNode) { launch in
            LessonContainerSheet(course: launch.course, chapterSlug: launch.chapterSlug, node: launch.node)
        }
    }

    private func steppingStoneButton(node: ICPLessonNode, chapter: ICPChapter) -> some View {
        let isCompleted = node.state == .completed
        let isCurrent = node.state == .current

        return Button {
            handleTapNode(node, chapter: chapter)
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    if isCurrent {
                        Circle()
                            .fill(SakuraTheme.sakuraPink.opacity(0.25))
                            .frame(width: 90, height: 90)
                            .scaleEffect(pulseCurrent ? 1.09 : 0.96)
                    }

                    Circle()
                        .fill(
                            isCompleted
                                ? LinearGradient(colors: [SakuraTheme.matchaSage, subjectColor], startPoint: .topLeading, endPoint: .bottomTrailing)
                                : isCurrent
                                    ? LinearGradient(colors: [SakuraTheme.sakuraDeep, SakuraTheme.sakuraPink], startPoint: .topLeading, endPoint: .bottomTrailing)
                                    : LinearGradient(colors: [SakuraTheme.sakuraBlush, Color.white], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 74, height: 74)
                        .overlay(
                            Circle()
                                .strokeBorder(
                                    isCompleted || isCurrent ? Color.white.opacity(0.85) : SakuraTheme.warmBorder,
                                    lineWidth: 2.5
                                )
                        )
                        .shadow(color: (isCurrent ? SakuraTheme.sakuraDeep : subjectColor).opacity(0.22), radius: 6, y: 3)

                    if isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                    } else if isCurrent {
                        Image(systemName: "pawprint.fill")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: node.type == .practice ? "bolt.fill" : "sparkles")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(SakuraTheme.sakuraDeep)
                    }
                }

                Text(node.title)
                    .font(.brilliant(.bold, size: 14))
                    .foregroundColor(SakuraTheme.catCocoa)
                    .multilineTextAlignment(.center)

                Text("+\(node.xpReward) XP")
                    .font(.brilliant(.bold, size: 11))
                    .foregroundColor(isCurrent ? SakuraTheme.sakuraDeep : BrilliantColors.inkSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(SakuraTheme.sakuraBlush.opacity(0.55)))
            }
            .offset(x: CGFloat(node.horizontalOffset * 52))
        }
        .buttonStyle(WarmBouncyButtonStyle())
    }

    private func handleTapNode(_ node: ICPLessonNode, chapter: ICPChapter) {
        SoundEngine.shared.play(.startLesson)
        HapticClient.shared.play(.gameboardICPBlorbStartLesson)
        selectedNode = LessonLaunchSelection(course: course, chapterSlug: chapter.slug, node: node)
    }
}

public struct CourseInfoSectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    public let course: CourseSummary

    public init(course: CourseSummary) {
        self.course = course
    }

    public var body: some View {
        NavigationStack {
            ZStack {
                SakuraTheme.creamBackground.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(hex: course.naturalSubject.accentHex).opacity(0.16))
                                .frame(width: 56, height: 56)
                            Image(systemName: course.naturalSubject.systemIcon)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(Color(hex: course.naturalSubject.accentHex))
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(course.title)
                                .font(.brilliant(.bold, size: 20))
                                .foregroundColor(SakuraTheme.catCocoa)
                            Text(course.naturalSubject.title)
                                .font(.brilliant(.medium, size: 13))
                                .foregroundColor(Color(hex: course.naturalSubject.accentHex))
                        }
                    }

                    Text(course.subtitle)
                        .font(.brilliant(.regular, size: 15))
                        .foregroundColor(SakuraTheme.catCocoa.opacity(0.85))

                    Divider()

                    ForEach(course.chapters) { chapter in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Chương \(chapter.number): \(chapter.title)")
                                .font(.brilliant(.bold, size: 16))
                                .foregroundColor(SakuraTheme.catCocoa)
                            Text(chapter.description)
                                .font(.brilliant(.regular, size: 14))
                                .foregroundColor(BrilliantColors.inkSecondary)
                        }
                    }
                    Spacer()
                }
                .padding(20)
            }
            .navigationTitle("Giới thiệu chủ đề")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Xong") { dismiss() }
                        .foregroundColor(SakuraTheme.sakuraDeep)
                }
            }
        }
    }
}
