import SwiftUI
import UIKit
import WebKit
import UserNotifications

// MARK: - Leak Avoider for WKUserContentController
// Port of WebViewScriptMessageHandlerLeakAvoider (0x1000b67c8)
public final class WebViewScriptMessageHandlerLeakAvoider: NSObject, WKScriptMessageHandler {
    private weak var delegate: WKScriptMessageHandler?

    public init(delegate: WKScriptMessageHandler) {
        self.delegate = delegate
    }

    public func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        delegate?.userContentController(userContentController, didReceive: message)
    }
}

// MARK: - Lesson & In-App WebView Controller
// Port of LessonContainerViewController (0x100217618) & WebViewController (0x1000b1b0c)
public final class BrilliantWebViewController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler {
    private let targetURL: URL
    private let onLessonEvent: ((String, [String: Any]) -> Void)?
    private var webView: WKWebView!
    private var progressIndicator = UIActivityIndicatorView(style: .medium)

    public init(url: URL, onLessonEvent: ((String, [String: Any]) -> Void)? = nil) {
        self.targetURL = url
        self.onLessonEvent = onLessonEvent
        super.init(nibName: nil, bundle: nil)
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let contentController = WKUserContentController()
        let leakAvoider = WebViewScriptMessageHandlerLeakAvoider(delegate: self)
        contentController.add(leakAvoider, name: "analyticsEvents")

        let config = WKWebViewConfiguration()
        config.userContentController = contentController
        config.allowsInlineMediaPlayback = true

        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)

        progressIndicator.translatesAutoresizingMaskIntoConstraints = false
        progressIndicator.hidesWhenStopped = true
        view.addSubview(progressIndicator)

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            progressIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            progressIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        Task { @MainActor [weak self] in
            guard let self else { return }
            await CookieClient.shared.syncDeviceCookie(to: self.webView, baseURL: ServerManager.shared.baseURL)
            var request = URLRequest(url: self.targetURL)
            BrilliantHttpHeaders.apply(to: &request)
            self.progressIndicator.startAnimating()
            self.webView.load(request)
        }
    }

    public func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "analyticsEvents" else { return }
        if let dict = message.body as? [String: Any] {
            let msgType = (dict["message"] as? String) ?? (dict["type"] as? String) ?? ""
            let payload = (dict["data"] as? [String: Any]) ?? dict
            onLessonEvent?(msgType, payload)
        }
    }

    public func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }
        if url.absoluteString.hasPrefix("loadcompletenew://") {
            onLessonEvent?("lessonComplete", [:])
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }

    public func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        progressIndicator.stopAnimating()
    }

    public func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        progressIndicator.stopAnimating()
    }
}

public struct WebViewRepresentable: UIViewControllerRepresentable {
    public let url: URL
    public var onLessonEvent: ((String, [String: Any]) -> Void)? = nil

    public func makeUIViewController(context: Context) -> BrilliantWebViewController {
        BrilliantWebViewController(url: url, onLessonEvent: onLessonEvent)
    }

    public func updateUIViewController(_ uiViewController: BrilliantWebViewController, context: Context) {}
}

public struct WebSheetDestination: Identifiable, Equatable, Sendable {
    public let url: URL
    public let title: String
    public var id: String { url.absoluteString }

    public init(url: URL, title: String = "Brilliant") {
        self.url = url
        self.title = title
    }
}

public struct WebViewSheet: View {
    @Environment(\.dismiss) private var dismiss
    public let url: URL
    public let title: String

    public init(url: URL, title: String) {
        self.url = url
        self.title = title
    }

    public init(destination: WebSheetDestination) {
        self.url = destination.url
        self.title = destination.title
    }

    public var body: some View {
        NavigationStack {
            WebViewRepresentable(url: url)
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close") { dismiss() }
                    }
                }
        }
    }
}

// MARK: - Interactive Lesson Container Sheet (Native Interactive + Web Mode)
// Port of LessonContainerViewController.swift (0x100217618) & LessonLoadingView.swift
public struct LessonContainerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: SessionStore
    public let course: CourseSummary
    public let chapterSlug: String
    public let node: ICPLessonNode

    @State private var currentStepIndex: Int = 0
    @State private var selectedOptionId: String?
    @State private var isChecked: Bool = false
    @State private var isCorrectChoice: Bool = false
    @State private var showHint: Bool = false
    @State private var correctCount: Int = 0
    @State private var startedAt: Date = Date()
    @State private var useWebViewMode: Bool = false
    @State private var completedResult: CompletedLessonResult?
    @State private var showExitConfirm: Bool = false

    public init(course: CourseSummary, chapterSlug: String, node: ICPLessonNode) {
        self.course = course
        self.chapterSlug = chapterSlug
        self.node = node
    }

    private var steps: [InteractiveLessonStep] {
        node.interactiveSteps.isEmpty ? OfflineFixtures.makeSeededCourses()[0].chapters[0].nodes[0].interactiveSteps : node.interactiveSteps
    }

    private var currentStep: InteractiveLessonStep {
        steps[min(currentStepIndex, max(0, steps.count - 1))]
    }

    private var webLessonURL: URL {
        ServerManager.shared.baseURL
            .appendingPathComponent("courses")
            .appendingPathComponent(course.slug)
            .appendingPathComponent(node.slug)
    }

    public var body: some View {
        if let completedResult {
            LessonEndStateView(
                result: completedResult,
                onRedo: {
                    self.completedResult = nil
                    self.currentStepIndex = 0
                    self.selectedOptionId = nil
                    self.isChecked = false
                    self.correctCount = 0
                    self.startedAt = Date()
                },
                onClose: {
                    dismiss()
                }
            )
        } else {
            VStack(spacing: 0) {
                // Lesson Header Bar
                HStack(spacing: 12) {
                    Button {
                        showExitConfirm = true
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(BrilliantColors.inkPrimary)
                            .frame(width: 34, height: 34)
                    }

                    CustomProgressView(
                        progress: Double(currentStepIndex + (isChecked && isCorrectChoice ? 1 : 0)) / Double(max(1, steps.count)),
                        fillColor: course.colorScheme.color,
                        height: 10
                    )

                    Button {
                        useWebViewMode.toggle()
                        SoundEngine.shared.play(useWebViewMode ? .toggleOn : .toggleOff)
                    } label: {
                        Image(systemName: useWebViewMode ? "cpu" : "globe")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(BrilliantColors.inkSecondary)
                            .frame(width: 34, height: 34)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 10)

                if useWebViewMode {
                    WebViewRepresentable(url: webLessonURL) { eventName, _ in
                        if eventName == "closeLesson" {
                            dismiss()
                        } else if eventName == "lessonComplete" || eventName == "streakAnimationFired" {
                            finishLesson()
                        } else if eventName == "blockIndexChanged" {
                            SoundEngine.shared.play(.gainScoreSmall)
                        }
                    }
                } else {
                    interactiveBody
                }
            }
            .background(BrilliantColors.backgroundPrimary.ignoresSafeArea())
            .alert("Leave lesson?", isPresented: $showExitConfirm) {
                Button("Leave", role: .destructive) { dismiss() }
                Button("Keep learning", role: .cancel) {}
            } message: {
                Text("Your in-lesson progress for this section will reset.")
            }
        }
    }

    private var interactiveBody: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("\(node.title) · Step \(currentStepIndex + 1) of \(steps.count)")
                        .font(.brilliant(.bold, size: 12))
                        .foregroundColor(course.colorScheme.color)

                    Text(currentStep.title)
                        .font(.brilliant(.bold, size: 22))
                        .foregroundColor(BrilliantColors.inkPrimary)

                    Text(currentStep.prompt)
                        .font(.brilliant(.regular, size: 16))
                        .foregroundColor(BrilliantColors.inkPrimary)
                        .lineSpacing(4)

                    if let diagram = currentStep.visualDiagramText {
                        Text(diagram)
                            .font(.brilliant(.medium, size: 15))
                            .foregroundColor(course.colorScheme.color)
                            .padding(16)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(course.colorScheme.color.opacity(0.09))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .strokeBorder(course.colorScheme.color.opacity(0.28), lineWidth: 1.5)
                            )
                    }

                    VStack(spacing: 10) {
                        ForEach(currentStep.options) { option in
                            let selected = selectedOptionId == option.id
                            Button {
                                guard !isChecked else { return }
                                SoundEngine.shared.play(.lightweightChoice)
                                HapticClient.shared.play(.systemImpactLight)
                                selectedOptionId = option.id
                            } label: {
                                HStack(spacing: 12) {
                                    Text(option.text)
                                        .font(.brilliant(.bold, size: 16))
                                        .foregroundColor(BrilliantColors.inkPrimary)
                                    Spacer()
                                    if isChecked && selected {
                                        Image(systemName: option.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                                            .foregroundColor(option.isCorrect ? BrilliantColors.brandGreen : BrilliantColors.brandRed)
                                    } else {
                                        Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                                            .foregroundColor(selected ? course.colorScheme.color : BrilliantColors.borderSubtle)
                                    }
                                }
                                .padding(16)
                                .cardWithShadow(
                                    cornerRadius: 14,
                                    borderColor: optionBorderColor(option: option, isSelected: selected),
                                    shadowOffset: 3
                                )
                            }
                        }
                    }

                    if !isChecked {
                        Button {
                            SoundEngine.shared.play(.hint)
                            showHint.toggle()
                        } label: {
                            Label(showHint ? "Hide hint" : "Show hint", systemImage: "lightbulb.fill")
                                .font(.brilliant(.bold, size: 14))
                                .foregroundColor(BrilliantColors.brandOrange)
                        }
                        if showHint {
                            Text(currentStep.hint)
                                .font(.brilliant(.regular, size: 14))
                                .foregroundColor(BrilliantColors.inkSecondary)
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(BrilliantColors.brandOrange.opacity(0.08))
                                )
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(isCorrectChoice ? "Correct!" : "Not quite — here’s why:")
                                .font(.brilliant(.bold, size: 15))
                                .foregroundColor(isCorrectChoice ? BrilliantColors.brandGreenDark : BrilliantColors.brandRed)
                            Text(currentStep.explanation)
                                .font(.brilliant(.regular, size: 14))
                                .foregroundColor(BrilliantColors.inkPrimary)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill((isCorrectChoice ? BrilliantColors.brandGreen : BrilliantColors.brandRed).opacity(0.10))
                        )
                    }
                }
                .padding(XSMaxMetrics.standardHorizontalPadding)
            }

            Divider()

            Button(isChecked ? (currentStepIndex + 1 < steps.count ? "Continue" : "Complete Lesson") : "Check") {
                if !isChecked {
                    checkSelection()
                } else if currentStepIndex + 1 < steps.count {
                    SoundEngine.shared.play(.continueStep)
                    currentStepIndex += 1
                    selectedOptionId = nil
                    isChecked = false
                    showHint = false
                } else {
                    finishLesson()
                }
            }
            .buttonStyle(OffsetButtonStyle(
                backgroundColor: selectedOptionId == nil ? BrilliantColors.brandGray : BrilliantColors.brandGreen,
                lipColor: selectedOptionId == nil ? Color(hex: "#737373") : BrilliantColors.brandGreenDark
            ))
            .disabled(selectedOptionId == nil)
            .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
            .padding(.vertical, 12)
        }
    }

    private func optionBorderColor(option: InteractiveQuestionOption, isSelected: Bool) -> Color {
        if isChecked && isSelected {
            return option.isCorrect ? BrilliantColors.brandGreen : BrilliantColors.brandRed
        }
        return isSelected ? course.colorScheme.color : BrilliantColors.borderSubtle
    }

    private func checkSelection() {
        guard let selected = steps[currentStepIndex].options.first(where: { $0.id == selectedOptionId }) else { return }
        isCorrectChoice = selected.isCorrect
        isChecked = true
        if selected.isCorrect {
            correctCount += 1
            SoundEngine.shared.play(.gainScoreSmall)
            HapticClient.shared.play(.lessonSuccess)
        } else {
            SoundEngine.shared.play(.missedScore)
            HapticClient.shared.play(.lessonError)
        }
    }

    private func finishLesson() {
        SoundEngine.shared.play(.lessonPassedModern)
        HapticClient.shared.play(.gameICPUnitComplete1)
        let elapsed = max(12, Int(Date().timeIntervalSince(startedAt)))
        let accuracy = Int(round((Double(max(1, correctCount)) / Double(max(1, steps.count))) * 100))
        completedResult = session.recordLessonCompletion(
            courseSlug: course.slug,
            chapterSlug: chapterSlug,
            lessonSlug: node.slug,
            lessonTitle: node.title,
            earnedXP: node.xpReward,
            accuracyPercent: accuracy,
            durationSeconds: elapsed
        )
    }
}

// MARK: - Multi-Step Lesson Endstates
// Port of EndstateScreen enum, GamefeelEndstateStreakScreen, LessonEndstateStreakChargeScreen, StreakGoalScreen, GamefeelLeagueEndstateScreen
public struct LessonEndStateView: View {
    @EnvironmentObject private var session: SessionStore
    public let result: CompletedLessonResult
    public let onRedo: () -> Void
    public let onClose: () -> Void

    @State private var stepQueue: [EndstateScreen] = []
    @State private var activeIndex: Int = 0
    @State private var selectedGoalDays: Int = 3
    @State private var showShareSheet: Bool = false

    public init(result: CompletedLessonResult, onRedo: @escaping () -> Void, onClose: @escaping () -> Void) {
        self.result = result
        self.onRedo = onRedo
        self.onClose = onClose
    }

    private var currentScreen: EndstateScreen {
        guard !stepQueue.isEmpty else { return .lessonComplete }
        return stepQueue[min(activeIndex, stepQueue.count - 1)]
    }

    public var body: some View {
        VStack(spacing: 0) {
            Spacer()
            Group {
                switch currentScreen {
                case .lessonComplete:
                    lessonCompleteCard
                case .gamefeelStreak:
                    streakCelebrationCard
                case .streakCharge:
                    streakChargeCard
                case .streakGoal:
                    streakGoalCard
                case .gamefeelLeague:
                    leagueXPCard
                case .chapterCelebration:
                    chapterCompleteCard
                case .dailyHabit, .pushOptIn, .appStoreReview:
                    pushOptInCard
                case .premiumNudgeVideoAd, .premiumNudgeMetering, .premiumNudgeComparison:
                    premiumNudgeCard
                }
            }
            .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)

            Spacer()

            VStack(spacing: 10) {
                Button(activeIndex + 1 < stepQueue.count ? "Continue" : "Finish") {
                    SoundEngine.shared.play(.continueTrimmed)
                    HapticClient.shared.play(.genericButtonTapped)
                    if currentScreen == .streakGoal {
                        UserDefaultsClient.shared.streakGoalLength = selectedGoalDays
                        session.streakStats.streakGoalLength = selectedGoalDays
                        session.persist()
                    }
                    if activeIndex + 1 < stepQueue.count {
                        withAnimation(.easeInOut(duration: 0.22)) {
                            activeIndex += 1
                        }
                    } else {
                        onClose()
                    }
                }
                .buttonStyle(OffsetButtonStyle())

                if currentScreen == .lessonComplete {
                    Button("Redo lesson", action: onRedo)
                        .font(.brilliant(.bold, size: 15))
                        .foregroundColor(BrilliantColors.inkSecondary)
                        .padding(.vertical, 6)
                }
            }
            .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
            .padding(.bottom, 22)
        }
        .background(BrilliantColors.backgroundPrimary.ignoresSafeArea())
        .onAppear {
            buildQueue()
        }
        .sheet(isPresented: $showShareSheet) {
            ShareScreen(streakCount: result.newStreakLength)
        }
    }

    private func buildQueue() {
        var q: [EndstateScreen] = [.lessonComplete, .gamefeelStreak]
        if result.unlockedStreakCharge { q.append(.streakCharge) }
        if result.newStreakLength <= 2 { q.append(.streakGoal) }
        q.append(.gamefeelLeague)
        if result.completedChapter { q.append(.chapterCelebration) }
        if !session.user.isPremium { q.append(.premiumNudgeComparison) }
        stepQueue = q
    }

    private var lessonCompleteCard: some View {
        VStack(spacing: 20) {
            BrilliantAssetImage("stats_check_new", fallbackSystemName: "checkmark.seal.fill")
                .frame(width: 96, height: 96)

            Text("Lesson complete!")
                .font(.brilliant(.bold, size: 28))
                .foregroundColor(BrilliantColors.inkPrimary)

            Text(result.lessonTitle)
                .font(.brilliant(.medium, size: 16))
                .foregroundColor(BrilliantColors.inkSecondary)

            HStack(spacing: 12) {
                metricBox(title: "XP EARNED", value: "+\(result.earnedXP)", asset: "stats_lightning_new", color: BrilliantColors.brandBlue)
                metricBox(title: "ACCURACY", value: "\(result.accuracyPercent)%", asset: "stats_star_new", color: BrilliantColors.brandGreen)
            }
        }
    }

    private var streakCelebrationCard: some View {
        VStack(spacing: 18) {
            BrilliantAssetImage("KojiHoldingStreak", fallbackSystemName: "flame.fill")
                .frame(width: 112, height: 112)

            Text("Streak extended!")
                .font(.brilliant(.bold, size: 28))
                .foregroundColor(BrilliantColors.inkPrimary)

            Text("\(result.newStreakLength)-day streak · Keep solving daily!")
                .font(.brilliant(.medium, size: 16))
                .foregroundColor(BrilliantColors.brandOrange)

            HomeStreakCalendarView(streak: session.streakStats) {}

            Button {
                showShareSheet = true
            } label: {
                Label("Share streak", systemImage: "square.and.arrow.up")
                    .font(.brilliant(.bold, size: 14))
                    .foregroundColor(BrilliantColors.brandBlue)
            }
        }
        .onAppear {
            SoundEngine.shared.play(.streakCelebration)
            HapticClient.shared.play(.streakCalendarMilestone)
        }
    }

    private var streakChargeCard: some View {
        VStack(spacing: 18) {
            BrilliantAssetImage("charge_battery", fallbackSystemName: "bolt.batteryblock.fill")
                .frame(width: 90, height: 54)
            Text("Streak Charge Earned")
                .font(.brilliant(.bold, size: 26))
                .foregroundColor(BrilliantColors.inkPrimary)
            Text("A Streak Charge automatically shields your streak if you ever miss a day.")
                .font(.brilliant(.regular, size: 15))
                .foregroundColor(BrilliantColors.inkSecondary)
                .multilineTextAlignment(.center)
        }
        .onAppear {
            SoundEngine.shared.play(.streakCharge)
        }
    }

    private var streakGoalCard: some View {
        VStack(spacing: 18) {
            Text("Commit to a streak goal")
                .font(.brilliant(.bold, size: 26))
                .foregroundColor(BrilliantColors.inkPrimary)
            Text("Learners who hit a 3-day streak build lasting problem-solving habits.")
                .font(.brilliant(.regular, size: 15))
                .foregroundColor(BrilliantColors.inkSecondary)
                .multilineTextAlignment(.center)

            VStack(spacing: 10) {
                ForEach([3, 7, 14, 30], id: \.self) { days in
                    Button {
                        SoundEngine.shared.play(.lightweightChoice)
                        selectedGoalDays = days
                    } label: {
                        HStack {
                            Text("\(days)-day streak goal")
                                .font(.brilliant(.bold, size: 16))
                                .foregroundColor(BrilliantColors.inkPrimary)
                            Spacer()
                            Image(systemName: selectedGoalDays == days ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(selectedGoalDays == days ? BrilliantColors.brandGreen : BrilliantColors.borderSubtle)
                        }
                        .padding(14)
                        .cardWithShadow(
                            cornerRadius: 14,
                            borderColor: selectedGoalDays == days ? BrilliantColors.brandGreen : BrilliantColors.borderSubtle,
                            shadowOffset: 2
                        )
                    }
                }
            }
        }
    }

    private var leagueXPCard: some View {
        VStack(spacing: 18) {
            BrilliantAssetImage("earn_xp", fallbackSystemName: "trophy.fill")
                .frame(height: 130)
            Text("+\(result.earnedXP) Weekly XP")
                .font(.brilliant(.bold, size: 28))
                .foregroundColor(BrilliantColors.brandBlue)
            Text("You are now #\(result.leagueRankAfter) in \(session.leagueSummary.tier.rawValue) League.")
                .font(.brilliant(.regular, size: 16))
                .foregroundColor(BrilliantColors.inkSecondary)
                .multilineTextAlignment(.center)
        }
        .onAppear {
            SoundEngine.shared.play(.xpTallyFinal)
        }
    }

    private var chapterCompleteCard: some View {
        VStack(spacing: 18) {
            BrilliantAssetImage("chapter-end-complete", fallbackSystemName: "rosette")
                .frame(width: 110, height: 90)
            Text("Chapter Complete!")
                .font(.brilliant(.bold, size: 28))
            Text("You finished every node in this chapter of \(result.courseTitle).")
                .font(.brilliant(.regular, size: 15))
                .foregroundColor(BrilliantColors.inkSecondary)
                .multilineTextAlignment(.center)
        }
        .onAppear {
            SoundEngine.shared.play(.courseComplete)
            HapticClient.shared.play(.gameICPUnitComplete2)
        }
    }

    private var pushOptInCard: some View {
        VStack(spacing: 16) {
            BrilliantAssetImage("PushNotifModal_learningHabit", fallbackSystemName: "bell.fill")
                .frame(width: 140, height: 100)
            Text("Stay consistent tomorrow")
                .font(.brilliant(.bold, size: 24))
            Text("Allow gentle daily streak reminders so you never break momentum.")
                .font(.brilliant(.regular, size: 15))
                .foregroundColor(BrilliantColors.inkSecondary)
                .multilineTextAlignment(.center)
            Button("Enable Notifications") {
                UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
            }
            .buttonStyle(PillButtonStyle(isSelected: true, accentColor: BrilliantColors.brandBlue))
        }
    }

    private var premiumNudgeCard: some View {
        VStack(spacing: 16) {
            BrilliantAssetImage("koji_key_rainbow", fallbackSystemName: "key.fill")
                .frame(height: 120)
            Text("Unlock Unlimited Learning")
                .font(.brilliant(.bold, size: 24))
                .multilineTextAlignment(.center)
            Text("Try Brilliant Premium free for 7 days — unlimited lessons, offline downloads, and full course access.")
                .font(.brilliant(.regular, size: 15))
                .foregroundColor(BrilliantColors.inkSecondary)
                .multilineTextAlignment(.center)
            Button("Explore Premium Plans") {
                session.shouldPresentPaywallSheet = true
                onClose()
            }
            .buttonStyle(PillButtonStyle(isSelected: true, accentColor: BrilliantColors.brandGreen))
        }
    }

    private func metricBox(title: String, value: String, asset: String, color: Color) -> some View {
        VStack(spacing: 8) {
            BrilliantAssetImage(asset, fallbackSystemName: "star.fill")
                .frame(width: 44, height: 44)
            Text(value)
                .font(.brilliant(.bold, size: 24))
                .foregroundColor(color)
            Text(title)
                .font(.brilliant(.bold, size: 11))
                .foregroundColor(BrilliantColors.inkSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .cardWithShadow(cornerRadius: 16, shadowOffset: 3)
    }
}

// MARK: - Streak Share Screen
// Port of ShareScreen.swift & ShareViewModel (0x1001e1400, ShareBG1Digit, ShareDigit0..9)
public struct ShareScreen: View {
    @Environment(\.dismiss) private var dismiss
    public let streakCount: Int
    @State private var showActivityController = false

    private var shareMessage: String {
        "Join me at brilliant.org to get smarter with interactive games in math, science, coding & more. (\(streakCount)-day streak!)"
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                ZStack {
                    BrilliantAssetImage(streakCount >= 10 ? "ShareBG2Digit" : "ShareBG1Digit", fallbackSystemName: "flame.fill")
                        .frame(width: 260, height: 320)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                    VStack(spacing: 10) {
                        HStack(spacing: 4) {
                            ForEach(Array(String(streakCount)), id: \.self) { ch in
                                BrilliantAssetImage("ShareDigit\(ch)", fallbackSystemName: "flame.fill")
                                    .frame(width: 56, height: 56)
                            }
                        }
                        Text("DAY STREAK")
                            .font(.brilliant(.bold, size: 18))
                            .foregroundColor(.white)
                    }
                }
                .padding(.top, 12)

                Text(shareMessage)
                    .font(.brilliant(.regular, size: 14))
                    .foregroundColor(BrilliantColors.inkSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                Button {
                    showActivityController = true
                } label: {
                    Label("Share via iOS Share Sheet", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(OffsetButtonStyle())
                .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)

                Spacer()
            }
            .navigationTitle("Share Your Streak")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showActivityController) {
                ActivityShareController(items: [shareMessage])
            }
        }
    }
}

private struct ActivityShareController: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
