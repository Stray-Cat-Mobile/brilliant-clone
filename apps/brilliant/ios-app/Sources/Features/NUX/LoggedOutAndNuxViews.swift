import SwiftUI
import AuthenticationServices
import UserNotifications

// MARK: - NUX ViewModel (ObservableObject for iOS 16.1.1)
// Port of NuxScreenFeature.swift (0x100425aac) & NUXClient.swift (0x100398394)
@MainActor
public final class NuxViewModel: ObservableObject {
    @Published public var currentPage: NuxPage = .preSignupTourIntro
    @Published public var tourIndex: Int = 0
    @Published public var choices = NuxUserChoices()
    @Published public var firstName: String = ""
    @Published public var email: String = ""
    @Published public var password: String = ""
    @Published public var showServerPicker: Bool = false

    public let orderedFlow: [NuxPage] = [
        .preSignupTourIntro,
        .kojiIntro,
        .persona,
        .interest,
        .topic,
        .comfortLevel,
        .skillsSlide,
        .dailyLearningGoal,
        .habitTime,
        .pushNotificationFirst,
        .testimonialSlide,
        .tryLol,
        .learningPath,
        .signUp
    ]

    public var progressFraction: Double {
        guard let idx = orderedFlow.firstIndex(of: currentPage), orderedFlow.count > 1 else { return 0.1 }
        return Double(idx + 1) / Double(orderedFlow.count)
    }

    public func advance() {
        SoundEngine.shared.play(.continueTrimmed)
        HapticClient.shared.play(.genericButtonTapped)
        if currentPage == .topic {
            choices.recommendedLearningPathSlug = recommendedSlug(for: choices.topic)
        }
        guard let idx = orderedFlow.firstIndex(of: currentPage), idx + 1 < orderedFlow.count else { return }
        withAnimation(.easeInOut(duration: 0.25)) {
            currentPage = orderedFlow[idx + 1]
        }
    }

    public func goBack() {
        SoundEngine.shared.play(.skipStep)
        guard let idx = orderedFlow.firstIndex(of: currentPage), idx > 0 else { return }
        withAnimation(.easeInOut(duration: 0.25)) {
            currentPage = orderedFlow[idx - 1]
        }
    }

    private func recommendedSlug(for topic: NuxTopic) -> String {
        switch topic {
        case .math: return "foundational-math"
        case .computerScience: return "computer-science"
        case .dataScience: return "data-analysis"
        case .science: return "scientific-thinking"
        }
    }
}

// MARK: - Logged Out Landing View
// Port of LoggedOut.swift (0x10040aeec)
public struct LoggedOutView: View {
    @EnvironmentObject private var session: SessionStore
    @StateObject private var nuxVM = NuxViewModel()
    @State private var showNUX = false
    @State private var showLogin = false
    @State private var showServerPicker = false

    private let slides: [(image: String, title: String, subtitle: String)] = [
        ("tour_slide1_new", "Learn efficiently", "Master concepts in 15 minutes a day through interactive problem solving."),
        ("tour_slide2", "Master the essentials", "Build intuition in math, data, AI, and computer science step by step."),
        ("tour_slide3", "Apply your learnings", "Solve real-world challenges with bite-sized lessons designed by experts.")
    ]

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                BrilliantAssetImage("nux_logo", fallbackSystemName: "circle.hexagongrid.fill")
                    .frame(height: 28)
                    .onLongPressGesture(minimumDuration: 1.0) {
                        HapticClient.shared.play(.tabControlToggle)
                        showServerPicker = true
                    }
                Spacer()
            }
            .padding(.top, 18)
            .padding(.bottom, 8)

            TabView(selection: $nuxVM.tourIndex) {
                ForEach(Array(slides.enumerated()), id: \.offset) { idx, slide in
                    VStack(spacing: 20) {
                        Spacer(minLength: 10)
                        BrilliantAssetImage(slide.image, fallbackSystemName: "atom")
                            .frame(maxWidth: 320, maxHeight: 300)
                            .padding(.horizontal, 24)

                        VStack(spacing: 10) {
                            Text(slide.title)
                                .font(.brilliant(.bold, size: 28))
                                .foregroundColor(BrilliantColors.inkPrimary)
                                .multilineTextAlignment(.center)

                            Text(slide.subtitle)
                                .font(.brilliant(.regular, size: 16))
                                .foregroundColor(BrilliantColors.inkSecondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                                .padding(.horizontal, 28)
                        }
                        Spacer(minLength: 16)
                    }
                    .tag(idx)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            VStack(spacing: 12) {
                Button("Get started") {
                    SoundEngine.shared.play(.continueTrimmed)
                    HapticClient.shared.play(.genericButtonTapped)
                    nuxVM.currentPage = .kojiIntro
                    showNUX = true
                }
                .buttonStyle(OffsetButtonStyle())

                Button("I already have an account") {
                    SoundEngine.shared.play(.lightweightChoice)
                    showLogin = true
                }
                .buttonStyle(BrilliantOutlineButtonStyle())
            }
            .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
            .padding(.bottom, 22)
        }
        .background(BrilliantColors.backgroundPrimary.ignoresSafeArea())
        .fullScreenCover(isPresented: $showNUX) {
            NuxScreen(viewModel: nuxVM)
        }
        .sheet(isPresented: $showLogin) {
            LoginScreen()
        }
        .sheet(isPresented: $showServerPicker) {
            ServerPickerView()
        }
    }
}

// MARK: - NUX Guided Flow Container
// Port of NuxScreen.swift (0x10040fa2c) & NuxPages (0x10041d0dc)
public struct NuxScreen: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: SessionStore
    @ObservedObject public var viewModel: NuxViewModel

    public init(viewModel: NuxViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(spacing: 0) {
            // Top progress header
            HStack(spacing: 12) {
                Button {
                    if viewModel.currentPage == .kojiIntro {
                        dismiss()
                    } else {
                        viewModel.goBack()
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(BrilliantColors.inkPrimary)
                        .frame(width: 36, height: 36)
                }

                CustomProgressView(progress: viewModel.progressFraction, fillColor: BrilliantColors.brandGreen, height: 10)

                Spacer().frame(width: 24)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 8)

            // Active page content
            Group {
                switch viewModel.currentPage {
                case .preSignupTourIntro, .kojiIntro:
                    NuxIntroView(viewModel: viewModel)
                case .persona:
                    personaQuestionView
                case .interest:
                    interestQuestionView
                case .goalSlide, .skillsSlide, .prop3:
                    NuxTransitionView(
                        title: "We’ll build your personal learning path",
                        subtitle: "Just 15 minutes a day of interactive challenges sharpens quantitative thinking 6x faster than passive lectures.",
                        assetName: "koji_clipboard",
                        ctaTitle: "Continue"
                    ) {
                        viewModel.advance()
                    }
                case .topic:
                    topicQuestionView
                case .comfortLevel:
                    comfortQuestionView
                case .dailyLearningGoal:
                    dailyGoalQuestionView
                case .habitTime:
                    habitTimeQuestionView
                case .pushNotificationFirst:
                    PushNotificationScreen(viewModel: viewModel)
                case .testimonialSlide:
                    testimonialView
                case .tryLol:
                    TryLolView(onComplete: { viewModel.advance() })
                case .learningPath, .lolLessonChoice:
                    LLPNuxRecommendationsScreen(viewModel: viewModel)
                case .signUp, .paywall:
                    SignUpScreen(viewModel: viewModel, onFinished: {
                        dismiss()
                    })
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(BrilliantColors.backgroundPrimary.ignoresSafeArea())
    }

    private var personaQuestionView: some View {
        NuxQuestionShell(
            prompt: "Which best describes you?",
            canContinue: viewModel.choices.persona != nil,
            onContinue: { viewModel.advance() }
        ) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(NuxPersona.allCases) { item in
                    NuxChoiceCard(
                        title: item.title,
                        assetName: item.assetName,
                        isSelected: viewModel.choices.persona == item
                    ) {
                        SoundEngine.shared.play(.lightweightChoice)
                        HapticClient.shared.play(.systemImpactLight)
                        viewModel.choices.persona = item
                    }
                }
            }
        }
    }

    private var interestQuestionView: some View {
        NuxQuestionShell(
            prompt: "What brings you to Brilliant?",
            subtitle: "Select all that apply",
            canContinue: !viewModel.choices.interests.isEmpty,
            onContinue: { viewModel.advance() }
        ) {
            VStack(spacing: 10) {
                ForEach(NuxInterest.allCases) { interest in
                    let selected = viewModel.choices.interests.contains(interest)
                    NuxRowCard(title: interest.title, assetName: interest.assetName, isSelected: selected) {
                        SoundEngine.shared.play(.lightweightChoice)
                        HapticClient.shared.play(.systemImpactLight)
                        if let idx = viewModel.choices.interests.firstIndex(of: interest) {
                            viewModel.choices.interests.remove(at: idx)
                        } else {
                            viewModel.choices.interests.append(interest)
                        }
                    }
                }
            }
        }
    }

    private var topicQuestionView: some View {
        NuxQuestionShell(
            prompt: "Where would you like to start?",
            canContinue: true,
            onContinue: { viewModel.advance() }
        ) {
            VStack(spacing: 12) {
                ForEach(NuxTopic.allCases) { topic in
                    NuxRowCard(
                        title: topic.title,
                        assetName: topic.assetName,
                        isSelected: viewModel.choices.topic == topic
                    ) {
                        SoundEngine.shared.play(.lightweightChoice)
                        HapticClient.shared.play(.systemImpactLight)
                        viewModel.choices.topic = topic
                    }
                }
            }
        }
    }

    private var comfortQuestionView: some View {
        NuxQuestionShell(
            prompt: "What’s your comfort level in \(viewModel.choices.topic.title)?",
            canContinue: true,
            onContinue: { viewModel.advance() }
        ) {
            VStack(spacing: 12) {
                ForEach(NuxComfortLevel.allCases) { level in
                    NuxRowCard(
                        title: level.title,
                        assetName: level.assetName,
                        isSelected: viewModel.choices.comfortLevel == level
                    ) {
                        SoundEngine.shared.play(.lightweightChoice)
                        HapticClient.shared.play(.systemImpactLight)
                        viewModel.choices.comfortLevel = level
                    }
                }
            }
        }
    }

    private var dailyGoalQuestionView: some View {
        NuxQuestionShell(
            prompt: "Choose your daily learning goal",
            canContinue: true,
            onContinue: { viewModel.advance() }
        ) {
            VStack(spacing: 12) {
                ForEach(NuxDailyGoal.allCases) { goal in
                    NuxRowCard(
                        title: goal.title,
                        trailingText: goal.subtitle,
                        assetName: goal.assetName,
                        isSelected: viewModel.choices.dailyGoalMinutes == goal
                    ) {
                        SoundEngine.shared.play(.lightweightChoice)
                        HapticClient.shared.play(.systemImpactLight)
                        viewModel.choices.dailyGoalMinutes = goal
                    }
                }
            }
        }
    }

    private var habitTimeQuestionView: some View {
        NuxQuestionShell(
            prompt: "When do you prefer to learn?",
            canContinue: true,
            onContinue: { viewModel.advance() }
        ) {
            VStack(spacing: 12) {
                ForEach(NuxHabitTime.allCases) { habit in
                    NuxRowCard(
                        title: habit.title,
                        assetName: habit.assetName,
                        isSelected: viewModel.choices.habitTime == habit
                    ) {
                        SoundEngine.shared.play(.lightweightChoice)
                        HapticClient.shared.play(.systemImpactLight)
                        viewModel.choices.habitTime = habit
                    }
                }
            }
        }
    }

    private var testimonialView: some View {
        NuxQuestionShell(
            prompt: "Join 10M+ learners building intuition",
            canContinue: true,
            onContinue: { viewModel.advance() }
        ) {
            VStack(spacing: 14) {
                HStack(spacing: 4) {
                    ForEach(0..<5, id: \.self) { _ in
                        BrilliantAssetImage("rating_star", fallbackSystemName: "star.fill")
                            .frame(width: 22, height: 22)
                    }
                }
                ForEach(OfflineFixtures.testimonials) { t in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(t.quote)
                            .font(.brilliant(.regular, size: 14))
                            .foregroundColor(BrilliantColors.inkPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(t.author)
                            .font(.brilliant(.bold, size: 13))
                            .foregroundColor(BrilliantColors.inkSecondary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardWithShadow(cornerRadius: 14, shadowOffset: 2)
                }
            }
        }
    }
}

public struct NuxIntroView: View {
    @ObservedObject var viewModel: NuxViewModel

    public var body: some View {
        VStack(spacing: 24) {
            Spacer()
            BrilliantAssetImage("Paywall202412_Koji", fallbackSystemName: "sparkles")
                .frame(width: 110, height: 110)

            Text("Hi! I’m Koji.\nAnswer a few quick questions so we can tailor your path.")
                .font(.brilliant(.bold, size: 24))
                .foregroundColor(BrilliantColors.inkPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            Spacer()
            Button("Let’s go") {
                viewModel.advance()
            }
            .buttonStyle(OffsetButtonStyle())
            .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
            .padding(.bottom, 24)
        }
    }
}

public struct NuxTransitionView: View {
    let title: String
    let subtitle: String
    let assetName: String
    let ctaTitle: String
    let onContinue: () -> Void

    public var body: some View {
        VStack(spacing: 24) {
            Spacer()
            BrilliantAssetImage(assetName, fallbackSystemName: "checkmark.seal.fill")
                .frame(width: 170, height: 170)

            VStack(spacing: 12) {
                Text(title)
                    .font(.brilliant(.bold, size: 24))
                    .foregroundColor(BrilliantColors.inkPrimary)
                    .multilineTextAlignment(.center)
                Text(subtitle)
                    .font(.brilliant(.regular, size: 16))
                    .foregroundColor(BrilliantColors.inkSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }
            Spacer()
            Button(ctaTitle, action: onContinue)
                .buttonStyle(OffsetButtonStyle())
                .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
                .padding(.bottom, 24)
        }
    }
}

public struct PushNotificationScreen: View {
    @ObservedObject var viewModel: NuxViewModel

    public var body: some View {
        VStack(spacing: 22) {
            Spacer()
            BrilliantAssetImage("PushNotifModal_learningHabit", fallbackSystemName: "bell.badge.fill")
                .frame(width: 150, height: 110)

            Text("Make learning a daily habit")
                .font(.brilliant(.bold, size: 24))
                .foregroundColor(BrilliantColors.inkPrimary)
                .multilineTextAlignment(.center)

            Text("We’ll send a gentle nudge around \(viewModel.choices.habitTime.defaultHour):00 so you keep your streak alive.")
                .font(.brilliant(.regular, size: 16))
                .foregroundColor(BrilliantColors.inkSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            BrilliantAssetImage("push_alert", fallbackSystemName: "app.badge")
                .frame(maxWidth: 270)
                .padding(.horizontal, 20)

            Spacer()

            VStack(spacing: 10) {
                Button("Turn on reminders") {
                    viewModel.choices.notificationsEnabled = true
                    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in
                        DispatchQueue.main.async {
                            viewModel.advance()
                        }
                    }
                }
                .buttonStyle(OffsetButtonStyle())

                Button("Not now") {
                    viewModel.choices.notificationsEnabled = false
                    viewModel.advance()
                }
                .font(.brilliant(.medium, size: 15))
                .foregroundColor(BrilliantColors.inkSecondary)
                .padding(.vertical, 8)
            }
            .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
            .padding(.bottom, 20)
        }
    }
}

// MARK: - Try Sample Lesson Mini-Puzzle
// Port of TryLolView.swift (0x1003f2f38)
public struct TryLolView: View {
    let onComplete: () -> Void
    @State private var selectedOptionId: String?
    @State private var submittedCorrect = false

    private let step = InteractiveLessonStep(
        id: "nux-sample",
        title: "Quick Logic Warm-up",
        prompt: "A bat and a ball cost $1.10 total. The bat costs $1.00 more than the ball. How much does the ball cost?",
        visualDiagramText: "Bat + Ball = $1.10   |   Bat − Ball = $1.00",
        hint: "If the ball were $0.10, the bat ($1.10) + ball ($0.10) would total $1.20.",
        explanation: "Let Ball = x. Then x + (x + $1.00) = $1.10 -> 2x = $0.10 -> Ball = $0.05 (5 cents).",
        options: [
            InteractiveQuestionOption(id: "a", text: "$0.10 (10¢)", isCorrect: false),
            InteractiveQuestionOption(id: "b", text: "$0.05 (5¢)", isCorrect: true),
            InteractiveQuestionOption(id: "c", text: "$0.15 (15¢)", isCorrect: false)
        ]
    )

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Try your first interactive problem")
                    .font(.brilliant(.bold, size: 22))
                    .foregroundColor(BrilliantColors.inkPrimary)

                Text(step.prompt)
                    .font(.brilliant(.regular, size: 16))
                    .foregroundColor(BrilliantColors.inkPrimary)
                    .lineSpacing(4)

                if let diagram = step.visualDiagramText {
                    Text(diagram)
                        .font(.brilliant(.medium, size: 14))
                        .foregroundColor(BrilliantColors.brandBlue)
                        .padding(14)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(BrilliantColors.brandBlue.opacity(0.08))
                        )
                }

                VStack(spacing: 10) {
                    ForEach(step.options) { opt in
                        let isSelected = selectedOptionId == opt.id
                        Button {
                            selectedOptionId = opt.id
                            if opt.isCorrect {
                                submittedCorrect = true
                                SoundEngine.shared.play(.lessonPassedModern)
                                HapticClient.shared.play(.lessonSuccess)
                            } else {
                                SoundEngine.shared.play(.missedScore)
                                HapticClient.shared.play(.lessonError)
                            }
                        } label: {
                            HStack {
                                Text(opt.text)
                                    .font(.brilliant(.bold, size: 16))
                                    .foregroundColor(BrilliantColors.inkPrimary)
                                Spacer()
                                if isSelected {
                                    Image(systemName: opt.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                                        .foregroundColor(opt.isCorrect ? BrilliantColors.brandGreen : BrilliantColors.brandRed)
                                }
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(isSelected ? (opt.isCorrect ? BrilliantColors.brandGreen.opacity(0.12) : BrilliantColors.brandRed.opacity(0.12)) : BrilliantColors.cardSurface)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .strokeBorder(isSelected ? (opt.isCorrect ? BrilliantColors.brandGreen : BrilliantColors.brandRed) : BrilliantColors.borderSubtle, lineWidth: 2)
                            )
                        }
                    }
                }

                if selectedOptionId != nil {
                    Text(submittedCorrect ? step.explanation : step.hint)
                        .font(.brilliant(.regular, size: 14))
                        .foregroundColor(submittedCorrect ? BrilliantColors.brandGreenDark : BrilliantColors.brandOrange)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill((submittedCorrect ? BrilliantColors.brandGreen : BrilliantColors.brandOrange).opacity(0.10))
                        )
                }

                Spacer(minLength: 20)

                Button(submittedCorrect ? "See my learning path" : "Continue") {
                    onComplete()
                }
                .buttonStyle(OffsetButtonStyle())
            }
            .padding(XSMaxMetrics.standardHorizontalPadding)
        }
    }
}

// MARK: - NUX Learning Path Recommendations
// Port of LLPNuxRecommendationsScreen.swift (0x1002f728c) & LLPNuxDetailsScreen.swift
public struct LLPNuxRecommendationsScreen: View {
    @EnvironmentObject private var session: SessionStore
    @ObservedObject var viewModel: NuxViewModel

    public var body: some View {
        NuxQuestionShell(
            prompt: "Your recommended learning path",
            subtitle: "Tailored from your goals & level",
            canContinue: true,
            ctaTitle: "Lock in path & continue",
            onContinue: { viewModel.advance() }
        ) {
            VStack(spacing: 14) {
                ForEach(session.learningPaths) { path in
                    let selected = viewModel.choices.recommendedLearningPathSlug == path.slug
                    Button {
                        SoundEngine.shared.play(.lightweightChoice)
                        HapticClient.shared.play(.systemImpactLight)
                        viewModel.choices.recommendedLearningPathSlug = path.slug
                    } label: {
                        HStack(spacing: 14) {
                            BrilliantAssetImage(path.iconName, fallbackSystemName: "map.fill")
                                .frame(width: 44, height: 44)
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(path.title)
                                        .font(.brilliant(.bold, size: 16))
                                        .foregroundColor(BrilliantColors.inkPrimary)
                                    if path.slug == "foundational-math" && viewModel.choices.topic == .math ||
                                        viewModel.choices.recommendedLearningPathSlug == path.slug {
                                        Text("RECOMMENDED")
                                            .font(.brilliant(.bold, size: 10))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 3)
                                            .background(Capsule().fill(path.colorScheme.color))
                                    }
                                }
                                Text(path.subtitle)
                                    .font(.brilliant(.regular, size: 13))
                                    .foregroundColor(BrilliantColors.inkSecondary)
                                    .multilineTextAlignment(.leading)
                            }
                            Spacer()
                            Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(selected ? BrilliantColors.brandGreen : BrilliantColors.borderSubtle)
                        }
                        .padding(14)
                        .cardWithShadow(
                            cornerRadius: 16,
                            borderColor: selected ? path.colorScheme.color : BrilliantColors.borderSubtle,
                            shadowOffset: 3
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Sign Up & Login Screens
// Port of SignUpScreen.swift, SignUpEmailScreen.swift, LoginScreen.swift
public struct SignUpScreen: View {
    @EnvironmentObject private var session: SessionStore
    @ObservedObject var viewModel: NuxViewModel
    let onFinished: () -> Void
    @State private var showEmailForm = false
    @State private var webDestination: WebSheetDestination?

    public var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                BrilliantAssetImage("koji_opt_in", fallbackSystemName: "person.crop.circle.badge.plus")
                    .frame(height: 150)
                    .padding(.top, 10)

                Text("Save your progress")
                    .font(.brilliant(.bold, size: 26))
                    .foregroundColor(BrilliantColors.inkPrimary)

                Text("Create a free profile to sync your learning path, streak, and XP across devices.")
                    .font(.brilliant(.regular, size: 15))
                    .foregroundColor(BrilliantColors.inkSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)

                SignInWithAppleButton(.signUp) { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { result in
                    switch result {
                    case .success(let auth):
                        let cred = auth.credential as? ASAuthorizationAppleIDCredential
                        let given = cred?.fullName?.givenName ?? viewModel.firstName
                        let addr = cred?.email ?? viewModel.email
                        session.completeOnboarding(with: viewModel.choices, firstName: given, email: addr, isProvisional: false)
                        onFinished()
                    case .failure:
                        session.completeOnboarding(with: viewModel.choices, firstName: "Learner", email: "", isProvisional: true)
                        onFinished()
                    }
                }
                .signInWithAppleButtonStyle(.black)
                .frame(height: 50)
                .cornerRadius(14)

                Button {
                    showEmailForm.toggle()
                } label: {
                    HStack {
                        Image(systemName: "envelope.fill")
                        Text("Sign up with email")
                    }
                }
                .buttonStyle(BrilliantOutlineButtonStyle())

                if showEmailForm {
                    VStack(spacing: 12) {
                        TextField("First name", text: $viewModel.firstName)
                            .textFieldStyle(.roundedBorder)
                        TextField("Email address", text: $viewModel.email)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .textFieldStyle(.roundedBorder)
                        SecureField("Password", text: $viewModel.password)
                            .textFieldStyle(.roundedBorder)

                        Button("Create free account") {
                            session.completeOnboarding(
                                with: viewModel.choices,
                                firstName: viewModel.firstName,
                                email: viewModel.email,
                                isProvisional: false
                            )
                            SoundEngine.shared.play(.streakCelebration)
                            onFinished()
                        }
                        .buttonStyle(OffsetButtonStyle())
                    }
                    .padding(.top, 4)
                }

                Button("Skip for now (Provisional mode)") {
                    session.completeOnboarding(
                        with: viewModel.choices,
                        firstName: viewModel.firstName.isEmpty ? "Alex" : viewModel.firstName,
                        email: "",
                        isProvisional: true
                    )
                    onFinished()
                }
                .font(.brilliant(.medium, size: 15))
                .foregroundColor(BrilliantColors.inkSecondary)
                .padding(.top, 4)

                // Exact copy citation from 0x1003b2164
                VStack(spacing: 4) {
                    Text("By tapping 'Sign up', I agree to Brilliant's")
                        .font(.brilliant(.regular, size: 12))
                        .foregroundColor(BrilliantColors.inkSecondary)
                    HStack(spacing: 12) {
                        Button("Terms") {
                            if let url = URL(string: "https://brilliant.org/terms-of-use/") {
                                webDestination = WebSheetDestination(url: url, title: "Terms of Use")
                            }
                        }
                        Button("Privacy Policy") {
                            if let url = URL(string: "https://brilliant.org/privacy_policy/") {
                                webDestination = WebSheetDestination(url: url, title: "Privacy Policy")
                            }
                        }
                    }
                    .font(.brilliant(.bold, size: 12))
                    .foregroundColor(BrilliantColors.brandBlue)
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
            .padding(.bottom, 28)
        }
        .sheet(item: $webDestination) { dest in
            WebViewSheet(destination: dest)
        }
    }
}

public struct LoginScreen: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: SessionStore
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    public init() {}

    public var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                BrilliantAssetImage("nux_logo", fallbackSystemName: "circle.hexagongrid.fill")
                    .frame(height: 26)
                    .padding(.top, 16)

                Text("Welcome back")
                    .font(.brilliant(.bold, size: 24))
                    .foregroundColor(BrilliantColors.inkPrimary)

                VStack(spacing: 12) {
                    TextField("Email or username", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .textFieldStyle(.roundedBorder)

                    SecureField("Password", text: $password)
                        .textFieldStyle(.roundedBorder)
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(.brilliant(.regular, size: 13))
                        .foregroundColor(BrilliantColors.brandRed)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Button(isSubmitting ? "Signing in..." : "Log in") {
                    guard !email.trimmingCharacters(in: .whitespaces).isEmpty else {
                        errorMessage = NSLocalizedString("errorEmailRequired", comment: "Email required")
                        return
                    }
                    isSubmitting = true
                    Task { @MainActor in
                        // Attempt remote login, gracefully allow local signed session if offline
                        _ = try? await BrilliantApi.shared.post(
                            endpoint: .login,
                            body: ["email": email, "password": password]
                        )
                        session.signInDemoOrRemote(email: email, name: email.components(separatedBy: "@").first ?? "Learner")
                        SoundEngine.shared.play(.continueTrimmed)
                        isSubmitting = false
                        dismiss()
                    }
                }
                .buttonStyle(OffsetButtonStyle())
                .disabled(isSubmitting)

                Button("Continue offline as Alex") {
                    session.signInDemoOrRemote(email: "learner@brilliant.org", name: "Alex")
                    dismiss()
                }
                .font(.brilliant(.medium, size: 15))
                .foregroundColor(BrilliantColors.brandBlue)

                Spacer()
            }
            .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Dev Server Picker
// Port of ServerPicker.swift (0x10044234c) & ServerPickerViewController.nib
public struct ServerPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var serverManager = ServerManager.shared
    @State private var customURL: String = ""

    public init() {}

    public var body: some View {
        NavigationStack {
            List {
                Section("Active Environment") {
                    Text(serverManager.currentBaseURLString)
                        .font(.brilliant(.medium, size: 14))
                        .foregroundColor(BrilliantColors.brandBlue)
                }

                Section("Custom Address") {
                    HStack {
                        TextField("https://localhost/", text: $customURL)
                            .keyboardType(.URL)
                            .textInputAutocapitalization(.never)
                        Button("Use") {
                            serverManager.setServer(urlString: customURL)
                        }
                        .font(.brilliant(.bold, size: 14))
                    }
                }

                Section("or Pick a server") {
                    ForEach(ServerManager.defaultPresetServers, id: \.url) { item in
                        Button {
                            serverManager.setServer(urlString: item.url)
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(item.name).font(.brilliant(.medium, size: 16))
                                    Text(item.url).font(.brilliant(.regular, size: 12)).foregroundColor(BrilliantColors.inkSecondary)
                                }
                                Spacer()
                                if serverManager.currentBaseURLString == item.url {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(BrilliantColors.brandGreen)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Server Picker")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Reusable NUX Choice Components
private struct NuxQuestionShell<Content: View>: View {
    let prompt: String
    var subtitle: String? = nil
    let canContinue: Bool
    var ctaTitle: String = "Continue"
    let onContinue: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(prompt)
                        .font(.brilliant(.bold, size: 24))
                        .foregroundColor(BrilliantColors.inkPrimary)
                    if let subtitle {
                        Text(subtitle)
                            .font(.brilliant(.regular, size: 14))
                            .foregroundColor(BrilliantColors.inkSecondary)
                    }
                    content()
                        .padding(.top, 6)
                }
                .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }

            Button(ctaTitle, action: onContinue)
                .buttonStyle(OffsetButtonStyle(
                    backgroundColor: canContinue ? BrilliantColors.brandGreen : BrilliantColors.brandGray,
                    lipColor: canContinue ? BrilliantColors.brandGreenDark : Color(hex: "#737373")
                ))
                .disabled(!canContinue)
                .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
                .padding(.vertical, 14)
        }
    }
}

private struct NuxChoiceCard: View {
    let title: String
    let assetName: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                BrilliantAssetImage(assetName, fallbackSystemName: "person.fill")
                    .frame(width: 44, height: 44)
                Text(title)
                    .font(.brilliant(.bold, size: 15))
                    .foregroundColor(BrilliantColors.inkPrimary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, minHeight: 112)
            .padding(12)
            .cardWithShadow(
                cornerRadius: 16,
                borderColor: isSelected ? BrilliantColors.brandGreen : BrilliantColors.borderSubtle,
                shadowOffset: 3
            )
        }
    }
}

private struct NuxRowCard: View {
    let title: String
    var trailingText: String? = nil
    let assetName: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                BrilliantAssetImage(assetName, fallbackSystemName: "star.fill")
                    .frame(width: 40, height: 40)
                Text(title)
                    .font(.brilliant(.bold, size: 15))
                    .foregroundColor(BrilliantColors.inkPrimary)
                    .multilineTextAlignment(.leading)
                Spacer()
                if let trailingText {
                    Text(trailingText)
                        .font(.brilliant(.medium, size: 13))
                        .foregroundColor(BrilliantColors.inkSecondary)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .cardWithShadow(
                cornerRadius: 14,
                borderColor: isSelected ? BrilliantColors.brandGreen : BrilliantColors.borderSubtle,
                shadowOffset: 3
            )
        }
    }
}
