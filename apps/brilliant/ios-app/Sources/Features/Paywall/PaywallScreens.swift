import SwiftUI
import UIKit
import AVFoundation
import AVKit

// MARK: - Brilliant Paywall (UIKit Tab Wrapper + Mature Redesign & 7-Day Trial)
// Port of PaywallViewControllerMatureNew (0x10044fcd8), TrialPaywallScreen, PaywallCourses*.nib
public final class PaywallHostingViewController: UIHostingController<PaywallContainerScreen> {
    public init(isPresentedModally: Bool = false) {
        super.init(rootView: PaywallContainerScreen(isModal: isPresentedModally))
    }

    @MainActor required dynamic init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

public struct PaywallContainerScreen: View {
    public let isModal: Bool

    public init(isModal: Bool = false) {
        self.isModal = isModal
    }

    public var body: some View {
        TrialPaywallScreen(isModal: isModal)
    }
}

public struct TrialPaywallScreen: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: SessionStore
    @ObservedObject private var paywallClient = PaywallClient.shared
    public let isModal: Bool

    @State private var selectedProductId: String = "brilliant_premium_trial_0_annual"
    @State private var selectedCategoryIndex: Int = 0
    @State private var showRestoreAlert: Bool = false
    @State private var webDestination: WebSheetDestination?

    private let videoPlayer: AVPlayer? = {
        guard let url = Bundle.main.url(forResource: "Paywall_section2_vid1", withExtension: "mp4")
                ?? Bundle.main.url(forResource: "Paywall_section2_vid1", withExtension: "mp4", subdirectory: "Media") else {
            return nil
        }
        let player = AVPlayer(url: url)
        player.isMuted = true
        return player
    }()

    public init(isModal: Bool = false) {
        self.isModal = isModal
    }

    private var selectedProduct: BrilliantSubscriptionProduct {
        OfflineFixtures.subscriptionProducts.first(where: { $0.id == selectedProductId })
            ?? OfflineFixtures.subscriptionProducts[0]
    }

    public var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        heroSection
                        timelineSection
                        planSelectorSection
                        superchargeBenefitsSection
                        coursesShowcaseSection
                        socialProofSection
                        legalFooterSection
                        Spacer(minLength: 96)
                    }
                    .padding(.horizontal, XSMaxMetrics.compactHorizontalPadding)
                    .padding(.top, 12)
                }
                .background(BrilliantColors.backgroundPrimary.ignoresSafeArea())

                floatingBottomCTA
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isModal {
                    ToolbarItem(placement: .cancellationAction) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .foregroundColor(BrilliantColors.inkPrimary)
                        }
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Restore") {
                        Task { @MainActor in
                            _ = await paywallClient.restorePurchases(session: session)
                            showRestoreAlert = true
                        }
                    }
                    .font(.brilliant(.medium, size: 13))
                }
            }
            .task {
                await paywallClient.loadProducts()
            }
            .alert("Purchases", isPresented: $showRestoreAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(paywallClient.purchaseError ?? "StoreKit entitlement check completed.")
            }
            .sheet(item: $webDestination) { dest in
                WebViewSheet(destination: dest)
            }
        }
    }

    private var heroSection: some View {
        VStack(spacing: 14) {
            ZStack {
                BrilliantAssetImage("Paywall202412_Key", fallbackSystemName: "key.fill")
                    .frame(height: 155)
            }

            Text("Supercharge your learning")
                .font(.brilliant(.bold, size: 28))
                .foregroundColor(BrilliantColors.inkPrimary)
                .multilineTextAlignment(.center)

            Text("Unlock all 100+ interactive STEM courses, daily challenges, and guided paths across iOS & web.")
                .font(.brilliant(.regular, size: 15))
                .foregroundColor(BrilliantColors.inkSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)

            if let player = videoPlayer {
                VideoPlayer(player: player)
                    .frame(height: 185)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(BrilliantColors.borderSubtle, lineWidth: 1.5)
                    )
                    .onAppear {
                        player.play()
                    }
                    .onDisappear {
                        player.pause()
                    }
            }
        }
    }

    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("How your 7-day free trial works")
                .font(.brilliant(.bold, size: 18))
                .foregroundColor(BrilliantColors.inkPrimary)

            timelineRow(icon: "TrialPaywall202503_lock", title: "Today: Instant Full Access", subtitle: "Unlock every Math, Data, AI, CS, and Science course.")
            timelineRow(icon: "TrialPaywall202503_reminder", title: "Day 5: Trial Reminder", subtitle: "We’ll notify you 48 hours before your trial ends.")
            timelineRow(icon: "TrialPaywall202503_calendar", title: "Day 7: Subscription Begins", subtitle: "Cancel anytime in App Store settings before Day 7 for $0.")
        }
        .padding(16)
        .cardWithShadow(cornerRadius: 18, shadowOffset: 3)
    }

    private func timelineRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            BrilliantAssetImage(icon, fallbackSystemName: "checkmark.circle.fill")
                .frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.brilliant(.bold, size: 14))
                    .foregroundColor(BrilliantColors.inkPrimary)
                Text(subtitle)
                    .font(.brilliant(.regular, size: 13))
                    .foregroundColor(BrilliantColors.inkSecondary)
            }
        }
    }

    private var planSelectorSection: some View {
        VStack(spacing: 10) {
            ForEach(OfflineFixtures.subscriptionProducts) { plan in
                let selected = selectedProductId == plan.id
                Button {
                    SoundEngine.shared.play(.lightweightChoice)
                    HapticClient.shared.play(.systemImpactLight)
                    selectedProductId = plan.id
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 8) {
                                Text(plan.displayName)
                                    .font(.brilliant(.bold, size: 15))
                                    .foregroundColor(BrilliantColors.inkPrimary)
                                if let badge = plan.discountBadge {
                                    Text(badge)
                                        .font(.brilliant(.bold, size: 10))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 3)
                                        .background(Capsule().fill(BrilliantColors.brandGreen))
                                }
                            }
                            Text(plan.subtitle)
                                .font(.brilliant(.regular, size: 12))
                                .foregroundColor(BrilliantColors.inkSecondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(plan.monthlyEquivalentDisplay)
                                .font(.brilliant(.bold, size: 15))
                                .foregroundColor(BrilliantColors.inkPrimary)
                            Text(plan.priceDisplay)
                                .font(.brilliant(.regular, size: 12))
                                .foregroundColor(BrilliantColors.inkSecondary)
                        }
                    }
                    .padding(14)
                    .cardWithShadow(
                        cornerRadius: 16,
                        borderColor: selected ? BrilliantColors.brandGreen : BrilliantColors.borderSubtle,
                        shadowOffset: 3
                    )
                }
            }
        }
    }

    private var superchargeBenefitsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            benefitRow(icon: "PaywallSupercharge_70Courses", text: "100+ courses in math, programming, data analysis, computer science, and more")
            benefitRow(icon: "PaywallSupercharge_NoIAP", text: "No in-app purchases or ads")
            benefitRow(icon: "PaywallSupercharge_NewContent", text: "New content added regularly")
            benefitRow(icon: "PaywallSupercharge_OneSub", text: "One subscription across all devices")
        }
        .padding(16)
        .cardWithShadow(cornerRadius: 18, shadowOffset: 3)
    }

    private func benefitRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            BrilliantAssetImage(icon, fallbackSystemName: "checkmark.seal.fill")
                .frame(width: 24, height: 24)
            Text(text)
                .font(.brilliant(.regular, size: 14))
                .foregroundColor(BrilliantColors.inkPrimary)
        }
    }

    // Exact 6 tabs from PaywallCourses*.nib
    private var coursesShowcaseSection: some View {
        let categories = OfflineFixtures.paywallCategories
        let active = categories[selectedCategoryIndex]

        return VStack(alignment: .leading, spacing: 12) {
            (Text(active.prefixText).font(.brilliant(.regular, size: 20))
             + Text(active.highlightText).font(.brilliant(.bold, size: 20)))
            .foregroundColor(BrilliantColors.inkPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(categories.enumerated()), id: \.offset) { idx, cat in
                        Button(cat.label) {
                            SoundEngine.shared.play(.lightweightChoice)
                            selectedCategoryIndex = idx
                        }
                        .buttonStyle(PillButtonStyle(isSelected: selectedCategoryIndex == idx, accentColor: BrilliantColors.inkPrimary))
                    }
                }
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(active.items, id: \.title) { item in
                    HStack(spacing: 8) {
                        BrilliantAssetImage(item.icon, fallbackSystemName: "book.fill")
                            .frame(width: 22, height: 22)
                        Text(item.title)
                            .font(.brilliant(.regular, size: 12))
                            .foregroundColor(BrilliantColors.inkPrimary)
                            .lineLimit(2)
                        Spacer(minLength: 0)
                    }
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(BrilliantColors.backgroundSecondary))
                }
            }
        }
        .padding(16)
        .cardWithShadow(cornerRadius: 18, shadowOffset: 3)
    }

    private var socialProofSection: some View {
        VStack(spacing: 14) {
            BrilliantAssetImage("PaywallStores", fallbackSystemName: "award.fill")
                .frame(height: 30)

            HStack(spacing: 14) {
                BrilliantAssetImage("PaywallMIT", fallbackSystemName: "graduationcap")
                    .frame(height: 18)
                BrilliantAssetImage("PaywallCaltech", fallbackSystemName: "graduationcap")
                    .frame(height: 18)
                BrilliantAssetImage("PaywallGoogle", fallbackSystemName: "building.2")
                    .frame(height: 18)
                BrilliantAssetImage("PaywallMicrosoft", fallbackSystemName: "building.2")
                    .frame(height: 18)
            }
            .opacity(0.85)
        }
        .padding(.vertical, 6)
    }

    private var legalFooterSection: some View {
        VStack(spacing: 8) {
            Text("\(selectedProduct.priceDisplay) (\(selectedProduct.billingPeriodLabel)). Your Brilliant Premium subscription will automatically renew unless cancelled at least 24 hours before the end of your current period.")
                .font(.brilliant(.regular, size: 11))
                .foregroundColor(BrilliantColors.inkSecondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 16) {
                Button("Terms of Use") {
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
    }

    private var floatingBottomCTA: some View {
        VStack(spacing: 6) {
            Button(selectedProduct.trialDescription != nil ? "Start 7-day free trial" : "Subscribe now") {
                SoundEngine.shared.play(.continueTrimmed)
                HapticClient.shared.play(.genericButtonTapped)
                Task { @MainActor in
                    let ok = await paywallClient.purchase(productId: selectedProductId, session: session)
                    if !ok, let err = paywallClient.purchaseError {
                        session.showToast(err, isError: true)
                    } else if ok && isModal {
                        dismiss()
                    }
                }
            }
            .buttonStyle(OffsetButtonStyle())
        }
        .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(BrilliantColors.backgroundPrimary.opacity(0.96))
    }
}
