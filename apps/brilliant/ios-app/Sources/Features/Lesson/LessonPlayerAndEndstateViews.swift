import SwiftUI
import UIKit
import WebKit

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

// MARK: - Legacy WebView Support (Preserved for Compile Compatibility)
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

    public init(url: URL, title: String = "Sakura Neko Brain") {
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
                        Button("Đóng") { dismiss() }
                    }
                }
        }
    }
}

// MARK: - Interactive Native Vietnamese Brain-Training Lesson Player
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
    @State private var currentCombo: Int = 0
    @State private var maxCombo: Int = 0
    @State private var wrongShakeCount: Int = 0
    @State private var showBurst: Bool = false
    @State private var showFloatingXP: Bool = false
    @State private var floatingXPOffset: CGFloat = 0
    @State private var floatingXPOpacity: Double = 0
    @State private var startedAt: Date = Date()
    @State private var completedResult: CompletedLessonResult?
    @State private var showExitConfirm: Bool = false
    @State private var aiExplanation: String?
    @State private var isLoadingAI: Bool = false
    @State private var aiError: String?

    public init(course: CourseSummary, chapterSlug: String, node: ICPLessonNode) {
        self.course = course
        self.chapterSlug = chapterSlug
        self.node = node
    }

    private var steps: [InteractiveLessonStep] {
        if !node.interactiveSteps.isEmpty {
            return node.interactiveSteps
        }
        return OfflineFixtures.makeSeededCourses().first?.chapters.first?.nodes.first?.interactiveSteps ?? []
    }

    private var currentStep: InteractiveLessonStep? {
        guard !steps.isEmpty else { return nil }
        return steps[min(currentStepIndex, steps.count - 1)]
    }

    private var subject: NaturalScienceSubject {
        if course.slug == "quick-brain-mix", let title = currentStep?.title {
            if title.hasPrefix("[Lý]") { return .physics }
            if title.hasPrefix("[Hoá]") { return .chemistry }
            if title.hasPrefix("[Sinh]") { return .biology }
            if title.hasPrefix("[Toán]") { return .math }
        }
        return course.naturalSubject
    }

    private var subjectAccentColor: Color {
        switch subject {
        case .math: return SakuraTheme.roseMath
        case .physics: return SakuraTheme.skyPhysics
        case .chemistry: return SakuraTheme.amberChemistry
        case .biology: return SakuraTheme.matchaSage
        }
    }

    private var stepXPValue: Int {
        max(5, node.xpReward / max(1, steps.count))
    }

    private var progressFraction: Double {
        guard !steps.isEmpty else { return 0 }
        let completedSteps = Double(currentStepIndex) + (isChecked ? 1.0 : 0.0)
        return min(1.0, completedSteps / Double(steps.count))
    }

    private var catMood: CatMood {
        if isChecked {
            return isCorrectChoice ? .cheering : .oops
        }
        return .thinking
    }

    private var mascotSpeech: String {
        if isChecked {
            if isCorrectChoice {
                return currentCombo >= 2
                    ? "Đỉnh quá! Chuỗi \(currentCombo) câu đúng liên tiếp!"
                    : "Chính xác rồi! Mèo Sakura khen bạn nè~"
            } else {
                return "Suýt nữa thôi! Cùng xem giải thích nhé."
            }
        }
        return showHint
            ? "Mèo vừa bật mí gợi ý nhỏ cho bạn rồi đó!"
            : "Đọc kỹ đề và chọn đáp án đúng nhé!"
    }

    public var body: some View {
        Group {
            if let completedResult {
                LessonEndStateView(
                    result: completedResult,
                    maxCombo: maxCombo,
                    subject: subject,
                    onRedo: resetLesson,
                    onClose: { dismiss() }
                )
            } else {
                lessonPlayerBody
            }
        }
    }

    private var lessonPlayerBody: some View {
        ZStack {
            SakuraTheme.creamBackground.ignoresSafeArea()
            SakuraPetalsBackgroundView(petalCount: 10, opacity: 0.35)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                topBar
                if let step = currentStep {
                    interactiveQuestionScroll(step: step)
                    bottomActionBar
                } else {
                    Spacer()
                    Text("Chưa có câu hỏi cho bài luyện này.")
                        .font(.brilliant(.medium, size: 16))
                        .foregroundColor(SakuraTheme.catCocoa)
                    Spacer()
                }
            }

            SakuraBurstOverlay(isActive: showBurst)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
        .alert("Tạm dừng bài luyện?", isPresented: $showExitConfirm) {
            Button("Thoát", role: .destructive) { dismiss() }
            Button("Tiếp tục học", role: .cancel) {}
        } message: {
            Text("Tiến độ câu hỏi trong lượt luyện này sẽ được đặt lại.")
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button {
                SoundEngine.shared.play(.lightweightChoice)
                HapticClient.shared.play(.systemImpactLight)
                showExitConfirm = true
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(SakuraTheme.catCocoa)
                    .frame(width: 36, height: 36)
                    .background(
                        Circle()
                            .fill(Color.white.opacity(0.92))
                    )
                    .overlay(
                        Circle()
                            .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
                    )
            }

            CatPawProgressBar(progress: progressFraction, accentColor: subjectAccentColor)

            if currentCombo >= 2 {
                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 11, weight: .bold))
                    Text("Combo x\(currentCombo)")
                        .font(.brilliant(.bold, size: 12))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [SakuraTheme.catCaramel, SakuraTheme.sakuraDeep],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .shadow(color: SakuraTheme.sakuraDeep.opacity(0.28), radius: 6, y: 2)
                .transition(.scale.combined(with: .opacity))
            } else {
                Text("\(currentStepIndex + 1)/\(max(1, steps.count))")
                    .font(.brilliant(.bold, size: 13))
                    .foregroundColor(SakuraTheme.catCocoa.opacity(0.75))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.85))
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1)
                    )
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 10)
        .animation(.spring(response: 0.38, dampingFraction: 0.65), value: currentCombo)
    }

    private func interactiveQuestionScroll(step: InteractiveLessonStep) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                mascotHeaderCard

                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 8) {
                        Label(subject.title, systemImage: subject.systemIcon)
                            .font(.brilliant(.bold, size: 12))
                            .foregroundColor(subjectAccentColor)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                Capsule()
                                    .fill(subjectAccentColor.opacity(0.12))
                            )

                        Spacer()

                        Text("Câu \(currentStepIndex + 1)/\(steps.count)")
                            .font(.brilliant(.bold, size: 12))
                            .foregroundColor(BrilliantColors.inkSecondary)
                    }

                    Text(step.title)
                        .font(.brilliant(.bold, size: 21))
                        .foregroundColor(SakuraTheme.catCocoa)

                    Text(step.prompt)
                        .font(.brilliant(.regular, size: 16))
                        .foregroundColor(SakuraTheme.catCocoa.opacity(0.92))
                        .lineSpacing(4)

                    if let diagram = step.visualDiagramText, !diagram.isEmpty {
                        Text(diagram)
                            .font(.system(size: 15, weight: .semibold, design: .monospaced))
                            .foregroundColor(SakuraTheme.catCocoa)
                            .multilineTextAlignment(.center)
                            .padding(14)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(SakuraTheme.sakuraBlush.opacity(0.65))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
                            )
                    }
                }
                .padding(18)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Color.white.opacity(0.96))
                        .shadow(color: SakuraTheme.catCocoa.opacity(0.06), radius: 10, y: 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
                )
                .modifier(ShakeEffect(shakes: CGFloat(wrongShakeCount * 2)))

                VStack(spacing: 10) {
                    ForEach(Array(step.options.enumerated()), id: \.element.id) { idx, option in
                        answerOptionRow(index: idx, option: option)
                    }
                }

                if !isChecked {
                    hintSection(hint: step.hint)
                } else {
                    explanationBanner(step: step)
                }
            }
            .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
            .padding(.top, 6)
            .padding(.bottom, 22)
        }
    }

    private var mascotHeaderCard: some View {
        HStack(spacing: 12) {
            ZStack(alignment: .topTrailing) {
                AnimatedCatMascotView(mood: catMood, size: 74, showSakuraFlower: true)
                    .modifier(ShakeEffect(shakes: CGFloat(wrongShakeCount * 2)))

                if showFloatingXP {
                    Text("+\(stepXPValue) XP")
                        .font(.brilliant(.bold, size: 14))
                        .foregroundColor(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(SakuraTheme.matchaSage)
                        )
                        .shadow(color: SakuraTheme.matchaSage.opacity(0.35), radius: 4, y: 2)
                        .offset(x: 12, y: floatingXPOffset)
                        .opacity(floatingXPOpacity)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(node.title)
                    .font(.brilliant(.bold, size: 13))
                    .foregroundColor(SakuraTheme.sakuraDeep)
                Text(mascotSpeech)
                    .font(.brilliant(.medium, size: 14))
                    .foregroundColor(SakuraTheme.catCocoa)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.92))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
            )
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.72), value: isChecked)
    }

    private func answerOptionRow(index: Int, option: InteractiveQuestionOption) -> some View {
        let isSelected = selectedOptionId == option.id
        let letters = ["A", "B", "C", "D"]
        let badgeLetter = index < letters.count ? letters[index] : "\(index + 1)"

        return Button {
            guard !isChecked else { return }
            SoundEngine.shared.play(.lightweightChoice)
            HapticClient.shared.play(.systemImpactLight)
            withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                selectedOptionId = option.id
            }
        } label: {
            HStack(spacing: 12) {
                Text(badgeLetter)
                    .font(.brilliant(.bold, size: 14))
                    .foregroundColor(optionBadgeForeground(option: option, isSelected: isSelected))
                    .frame(width: 30, height: 30)
                    .background(
                        Circle()
                            .fill(optionBadgeBackground(option: option, isSelected: isSelected))
                    )

                Text(option.text)
                    .font(.brilliant(.bold, size: 15))
                    .foregroundColor(SakuraTheme.catCocoa)
                    .multilineTextAlignment(.leading)

                Spacer()

                optionTrailingIcon(option: option, isSelected: isSelected)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(optionBackground(option: option, isSelected: isSelected))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(optionBorderColor(option: option, isSelected: isSelected), lineWidth: isSelected ? 2.2 : 1.5)
            )
            .shadow(color: SakuraTheme.catCocoa.opacity(isSelected ? 0.08 : 0.03), radius: 5, y: 2)
            .scaleEffect(isSelected && !isChecked ? 1.015 : 1.0)
        }
        .buttonStyle(WarmBouncyButtonStyle())
        .disabled(isChecked)
    }

    @ViewBuilder
    private func optionTrailingIcon(option: InteractiveQuestionOption, isSelected: Bool) -> some View {
        if isChecked {
            if option.isCorrect {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(SakuraTheme.matchaSage)
            } else if isSelected {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(BrilliantColors.brandRed)
            } else {
                Image(systemName: "circle")
                    .font(.system(size: 19))
                    .foregroundColor(SakuraTheme.warmBorder)
            }
        } else {
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 20))
                .foregroundColor(isSelected ? subjectAccentColor : SakuraTheme.warmBorder)
        }
    }

    private func optionBackground(option: InteractiveQuestionOption, isSelected: Bool) -> Color {
        if isChecked {
            if isSelected && option.isCorrect {
                return SakuraTheme.matchaSage.opacity(0.14)
            }
            if isSelected && !option.isCorrect {
                return BrilliantColors.brandRed.opacity(0.11)
            }
            if option.isCorrect {
                return SakuraTheme.matchaSage.opacity(0.08)
            }
            return Color.white.opacity(0.88)
        }
        return isSelected ? subjectAccentColor.opacity(0.11) : Color.white.opacity(0.95)
    }

    private func optionBorderColor(option: InteractiveQuestionOption, isSelected: Bool) -> Color {
        if isChecked {
            if option.isCorrect {
                return SakuraTheme.matchaSage
            }
            if isSelected && !option.isCorrect {
                return BrilliantColors.brandRed
            }
            return SakuraTheme.warmBorder
        }
        return isSelected ? subjectAccentColor : SakuraTheme.warmBorder
    }

    private func optionBadgeBackground(option: InteractiveQuestionOption, isSelected: Bool) -> Color {
        if isChecked {
            if option.isCorrect { return SakuraTheme.matchaSage }
            if isSelected { return BrilliantColors.brandRed }
            return SakuraTheme.sakuraBlush
        }
        return isSelected ? subjectAccentColor : SakuraTheme.sakuraBlush
    }

    private func optionBadgeForeground(option: InteractiveQuestionOption, isSelected: Bool) -> Color {
        if isChecked {
            return (option.isCorrect || isSelected) ? .white : SakuraTheme.catCocoa
        }
        return isSelected ? .white : SakuraTheme.catCocoa
    }

    private func hintSection(hint: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                SoundEngine.shared.play(.hint)
                HapticClient.shared.play(.systemImpactLight)
                withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                    showHint.toggle()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(SakuraTheme.amberChemistry)
                    Text(showHint ? "Ẩn gợi ý từ Mèo Sakura" : "Gợi ý từ Mèo Sakura")
                        .font(.brilliant(.bold, size: 14))
                        .foregroundColor(SakuraTheme.catCocoa)
                    Spacer()
                    Image(systemName: showHint ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(SakuraTheme.catCocoa.opacity(0.65))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(SakuraTheme.amberChemistry.opacity(0.12))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(SakuraTheme.amberChemistry.opacity(0.32), lineWidth: 1)
                )
            }
            .buttonStyle(WarmBouncyButtonStyle())

            if showHint {
                Text(hint)
                    .font(.brilliant(.regular, size: 14))
                    .foregroundColor(SakuraTheme.catCocoa)
                    .lineSpacing(3)
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.white.opacity(0.95))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(SakuraTheme.amberChemistry.opacity(0.35), lineWidth: 1.2)
                    )
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private func explanationBanner(step: InteractiveLessonStep) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: isCorrectChoice ? "sparkles" : "pawprint.fill")
                    .foregroundColor(isCorrectChoice ? SakuraTheme.matchaSage : SakuraTheme.sakuraDeep)
                Text(isCorrectChoice ? "Chính xác! +\(stepXPValue) XP" : "Chưa đúng rồi, mèo giải thích nhé!")
                    .font(.brilliant(.bold, size: 15))
                    .foregroundColor(isCorrectChoice ? SakuraTheme.matchaSage : SakuraTheme.sakuraDeep)
            }

            Text(step.explanation)
                .font(.brilliant(.regular, size: 14))
                .foregroundColor(SakuraTheme.catCocoa)
                .lineSpacing(3)

            if let aiExplanation {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(SakuraTheme.sakuraDeep)
                        Text("Mèo Sakura AI giải thích thêm")
                            .font(.brilliant(.bold, size: 13))
                            .foregroundColor(SakuraTheme.sakuraDeep)
                    }
                    Text(aiExplanation)
                        .font(.brilliant(.regular, size: 13))
                        .foregroundColor(SakuraTheme.catCocoa)
                        .lineSpacing(3)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.white.opacity(0.92))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(SakuraTheme.sakuraPink.opacity(0.45), lineWidth: 1)
                )
            } else {
                Button {
                    SoundEngine.shared.play(.lightweightChoice)
                    HapticClient.shared.play(.systemImpactLight)
                    requestAIExplanation(for: step)
                } label: {
                    HStack(spacing: 6) {
                        if isLoadingAI {
                            ProgressView()
                                .tint(SakuraTheme.sakuraDeep)
                        } else {
                            Image(systemName: "wand.and.stars")
                                .font(.system(size: 12, weight: .bold))
                        }
                        Text(isLoadingAI ? "Mèo AI đang suy nghĩ..." : "Hỏi Mèo Sakura AI giải thích dễ hiểu hơn")
                            .font(.brilliant(.bold, size: 13))
                    }
                    .foregroundColor(SakuraTheme.sakuraDeep)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.white.opacity(0.9))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(SakuraTheme.sakuraPink.opacity(0.5), lineWidth: 1)
                    )
                }
                .buttonStyle(WarmBouncyButtonStyle())
                .disabled(isLoadingAI)

                if let aiError {
                    Text(aiError)
                        .font(.brilliant(.regular, size: 12))
                        .foregroundColor(BrilliantColors.inkSecondary)
                }
            }
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill((isCorrectChoice ? SakuraTheme.matchaSage : SakuraTheme.sakuraPink).opacity(0.14))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder((isCorrectChoice ? SakuraTheme.matchaSage : SakuraTheme.sakuraDeep).opacity(0.45), lineWidth: 1.5)
        )
        .transition(.opacity.combined(with: .scale(scale: 0.97)))
    }

    private var bottomActionBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(SakuraTheme.warmBorder.opacity(0.75))
                .frame(height: 1)

            let buttonTitle: String = {
                if !isChecked { return "Kiểm tra" }
                return currentStepIndex + 1 < steps.count ? "Tiếp tục" : "Xem kết quả"
            }()

            let activeFill: Color = {
                if selectedOptionId == nil { return BrilliantColors.brandGray.opacity(0.55) }
                if isChecked {
                    return isCorrectChoice ? SakuraTheme.matchaSage : SakuraTheme.catCaramel
                }
                return SakuraTheme.sakuraDeep
            }()

            let activeLip: Color = {
                if selectedOptionId == nil { return BrilliantColors.brandGray.opacity(0.8) }
                if isChecked {
                    return isCorrectChoice ? Color(hex: "#3E8E61") : Color(hex: "#B56F3A")
                }
                return Color(hex: "#A83B66")
            }()

            Button(buttonTitle) {
                if !isChecked {
                    checkSelection()
                } else if currentStepIndex + 1 < steps.count {
                    advanceToNextStep()
                } else {
                    finishLesson()
                }
            }
            .buttonStyle(OffsetButtonStyle(backgroundColor: activeFill, lipColor: activeLip))
            .disabled(selectedOptionId == nil)
            .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
            .padding(.vertical, 12)
            .background(SakuraTheme.creamBackground.opacity(0.95))
        }
    }

    private func checkSelection() {
        guard let step = currentStep,
              let selected = step.options.first(where: { $0.id == selectedOptionId }) else { return }

        withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
            isCorrectChoice = selected.isCorrect
            isChecked = true
        }

        session.recordSubjectAnswer(subject: subject, isCorrect: selected.isCorrect)

        if selected.isCorrect {
            correctCount += 1
            currentCombo += 1
            maxCombo = max(maxCombo, currentCombo)
            session.updateBestCombo(maxCombo)
            SoundEngine.shared.play(currentCombo >= 2 ? .streakInlesson : .gainScoreSmall)
            HapticClient.shared.play(.lessonSuccess)

            showBurst = true
            floatingXPOffset = 4
            floatingXPOpacity = 1.0
            showFloatingXP = true
            withAnimation(.easeOut(duration: 0.85)) {
                floatingXPOffset = -26
                floatingXPOpacity = 0.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                showFloatingXP = false
                showBurst = false
            }
        } else {
            currentCombo = 0
            SoundEngine.shared.play(.missedScore)
            HapticClient.shared.play(.lessonError)
            withAnimation(.default) {
                wrongShakeCount += 1
            }
        }
    }

    private func advanceToNextStep() {
        SoundEngine.shared.play(.continueStep)
        HapticClient.shared.play(.genericButtonTapped)
        withAnimation(.easeInOut(duration: 0.22)) {
            currentStepIndex += 1
            selectedOptionId = nil
            isChecked = false
            isCorrectChoice = false
            showHint = false
            showBurst = false
            showFloatingXP = false
            aiExplanation = nil
            isLoadingAI = false
            aiError = nil
        }
    }

    private func finishLesson() {
        SoundEngine.shared.play(.lessonPassedModern)
        HapticClient.shared.play(.gameICPUnitComplete1)
        session.updateBestCombo(maxCombo)
        let elapsed = max(10, Int(Date().timeIntervalSince(startedAt)))
        let accuracy = Int(round((Double(correctCount) / Double(max(1, steps.count))) * 100.0))
        let earnedXP = max(accuracy > 0 ? 10 : 5, Int((Double(node.xpReward) * Double(accuracy) / 100.0).rounded()))
        let result = session.recordLessonCompletion(
            courseSlug: course.slug,
            chapterSlug: chapterSlug,
            lessonSlug: node.slug,
            lessonTitle: node.title,
            earnedXP: earnedXP,
            accuracyPercent: accuracy,
            durationSeconds: elapsed
        )
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            completedResult = result
        }
    }

    private func resetLesson() {
        SoundEngine.shared.play(.startLesson)
        HapticClient.shared.play(.genericButtonTapped)
        completedResult = nil
        currentStepIndex = 0
        selectedOptionId = nil
        isChecked = false
        isCorrectChoice = false
        showHint = false
        correctCount = 0
        currentCombo = 0
        maxCombo = 0
        wrongShakeCount = 0
        showBurst = false
        showFloatingXP = false
        aiExplanation = nil
        isLoadingAI = false
        aiError = nil
        startedAt = Date()
    }

    private func requestAIExplanation(for step: InteractiveLessonStep) {
        guard !isLoadingAI else { return }
        isLoadingAI = true
        aiError = nil
        let selectedText = step.options.first(where: { $0.id == selectedOptionId })?.text
        let correctText = step.options.first(where: { $0.isCorrect })?.text
        let currentSubject = subject
        let mongoCfg = session.mongoSyncConfig
        Task {
            do {
                let answer = try await GeminiCoachService.shared.explainStep(
                    subject: currentSubject,
                    step: step,
                    selectedOptionText: selectedText,
                    correctOptionText: correctText,
                    mongoConfig: mongoCfg
                )
                isLoadingAI = false
                withAnimation(.easeInOut(duration: 0.2)) {
                    aiExplanation = answer
                }
            } catch {
                isLoadingAI = false
                aiError = "Meo~ Chưa kết nối được Gemini AI lúc này, bạn xem giải thích phía trên nhé!"
            }
        }
    }
}

// MARK: - Warm Sakura Celebration Endstate
// Port of EndstateScreen enum, GamefeelEndstateStreakScreen, LessonEndstateStreakChargeScreen, StreakGoalScreen, GamefeelLeagueEndstateScreen
public struct LessonEndStateView: View {
    @EnvironmentObject private var session: SessionStore
    public let result: CompletedLessonResult
    public let maxCombo: Int
    public let subject: NaturalScienceSubject?
    public let onRedo: () -> Void
    public let onClose: () -> Void

    @State private var showCelebrationBurst: Bool = false
    @State private var animateCardIn: Bool = false

    public init(
        result: CompletedLessonResult,
        maxCombo: Int = 0,
        subject: NaturalScienceSubject? = nil,
        onRedo: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) {
        self.result = result
        self.maxCombo = maxCombo
        self.subject = subject
        self.onRedo = onRedo
        self.onClose = onClose
    }

    public var body: some View {
        ZStack {
            SakuraTheme.creamBackground.ignoresSafeArea()
            SakuraPetalsBackgroundView(petalCount: 18, opacity: 0.5)
                .ignoresSafeArea()
                .allowsHitTesting(false)
            SakuraBurstOverlay(isActive: showCelebrationBurst)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 20) {
                    AnimatedCatMascotView(mood: .cheering, size: 120, showSakuraFlower: true)
                        .scaleEffect(animateCardIn ? 1.0 : 0.78)
                        .opacity(animateCardIn ? 1.0 : 0.0)

                    VStack(spacing: 6) {
                        if let subject {
                            Label(subject.title, systemImage: subject.systemIcon)
                                .font(.brilliant(.bold, size: 12))
                                .foregroundColor(SakuraTheme.sakuraDeep)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 5)
                                .background(Capsule().fill(SakuraTheme.sakuraBlush))
                        }

                        Text("Hoàn thành xuất sắc!")
                            .font(.brilliant(.bold, size: 27))
                            .foregroundColor(SakuraTheme.catCocoa)
                            .multilineTextAlignment(.center)

                        Text(result.lessonTitle)
                            .font(.brilliant(.medium, size: 15))
                            .foregroundColor(BrilliantColors.inkSecondary)
                            .multilineTextAlignment(.center)
                    }

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        endstateMetricCard(
                            title: "XP NHẬN ĐƯỢC",
                            value: "+\(result.earnedXP)",
                            icon: "sparkles",
                            color: SakuraTheme.sakuraDeep
                        )
                        endstateMetricCard(
                            title: "ĐỘ CHÍNH XÁC",
                            value: "\(result.accuracyPercent)%",
                            icon: "checkmark.seal.fill",
                            color: SakuraTheme.matchaSage
                        )
                        endstateMetricCard(
                            title: "COMBO CAO NHẤT",
                            value: "x\(max(0, maxCombo))",
                            icon: "bolt.fill",
                            color: SakuraTheme.catCaramel
                        )
                        endstateMetricCard(
                            title: "CHUỖI NGÀY",
                            value: "\(result.newStreakLength) ngày",
                            icon: "flame.fill",
                            color: SakuraTheme.amberChemistry
                        )
                    }
                    .opacity(animateCardIn ? 1.0 : 0.0)
                    .offset(y: animateCardIn ? 0 : 14)
                }
                .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)

                Spacer()

                VStack(spacing: 10) {
                    Button("Hoàn thành") {
                        SoundEngine.shared.play(.continueTrimmed)
                        HapticClient.shared.play(.genericButtonTapped)
                        onClose()
                    }
                    .buttonStyle(OffsetButtonStyle(
                        backgroundColor: SakuraTheme.sakuraDeep,
                        lipColor: Color(hex: "#A83B66")
                    ))

                    Button {
                        onRedo()
                    } label: {
                        Text("Luyện lại bài này")
                            .font(.brilliant(.bold, size: 15))
                            .foregroundColor(SakuraTheme.catCocoa.opacity(0.8))
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(WarmBouncyButtonStyle())
                }
                .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
                .padding(.bottom, 24)
            }
        }
        .onAppear {
            SoundEngine.shared.play(.streakCelebration)
            HapticClient.shared.play(.streakCalendarMilestone)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.72)) {
                animateCardIn = true
                showCelebrationBurst = true
            }
        }
    }

    private func endstateMetricCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.14))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(color)
            }

            Text(value)
                .font(.brilliant(.bold, size: 22))
                .foregroundColor(SakuraTheme.catCocoa)

            Text(title)
                .font(.brilliant(.bold, size: 11))
                .foregroundColor(BrilliantColors.inkSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.96))
                .shadow(color: SakuraTheme.catCocoa.opacity(0.06), radius: 8, y: 3)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
        )
    }
}

// MARK: - Streak Share Screen (Preserved for Compile Compatibility)
// Port of ShareScreen.swift & ShareViewModel (0x1001e1400, ShareBG1Digit, ShareDigit0..9)
public struct ShareScreen: View {
    @Environment(\.dismiss) private var dismiss
    public let streakCount: Int
    @State private var showActivityController = false

    public init(streakCount: Int) {
        self.streakCount = streakCount
    }

    private var shareMessage: String {
        "Mình đang giữ chuỗi \(streakCount) ngày luyện trí não Khoa học Tự nhiên cùng Mèo Sakura!"
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                AnimatedCatMascotView(mood: .cheering, size: 110, showSakuraFlower: true)
                    .padding(.top, 16)

                Text("\(streakCount) ngày liên tiếp")
                    .font(.brilliant(.bold, size: 28))
                    .foregroundColor(SakuraTheme.catCocoa)

                Text(shareMessage)
                    .font(.brilliant(.regular, size: 15))
                    .foregroundColor(BrilliantColors.inkSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                Button {
                    showActivityController = true
                } label: {
                    Label("Chia sẻ thành tích", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(OffsetButtonStyle(
                    backgroundColor: SakuraTheme.sakuraDeep,
                    lipColor: Color(hex: "#A83B66")
                ))
                .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)

                Spacer()
            }
            .background(SakuraTheme.creamBackground.ignoresSafeArea())
            .navigationTitle("Chia sẻ chuỗi ngày")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Xong") { dismiss() }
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
