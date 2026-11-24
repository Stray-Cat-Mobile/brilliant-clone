import SwiftUI
import UIKit
import UserNotifications

// MARK: - AppDelegate
// Port of AppDelegate.swift (0x100545b58) & Push Notification handling
public final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    public func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UserDefaultsClient.shared.numberOfAppLaunches += 1
        UNUserNotificationCenter.current().delegate = self
        HapticClient.shared.startup()
        SoundEngine.shared.preload()
        configureNavigationAppearance()
        return true
    }

    private func configureNavigationAppearance() {
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithDefaultBackground()
        navAppearance.titleTextAttributes = [
            .font: BrilliantTypography.uiFont(.bold, size: 17)
        ]
        navAppearance.largeTitleTextAttributes = [
            .font: BrilliantTypography.uiFont(.bold, size: 30)
        ]
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
    }

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .badge])
    }
}

// MARK: - Application Entry Point
@main
public struct BrilliantApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var session = SessionStore.shared
    @State private var showLaunchSplash: Bool = false
    @State private var webDestination: WebSheetDestination?

    public init() {}

    public var body: some Scene {
        WindowGroup {
            ZStack(alignment: .top) {
                if !session.hasCompletedOnboarding && !session.isAuthenticated {
                    LoggedOutView()
                        .environmentObject(session)
                } else {
                    TabBarControllerRepresentable(session: session)
                        .ignoresSafeArea()
                        .environmentObject(session)
                }

                if showLaunchSplash {
                    LaunchScreenSplashView()
                        .transition(.opacity)
                }

                if let toast = session.activeToast {
                    StatusToastBanner(message: toast.message, isError: toast.isError)
                        .padding(.horizontal, 16)
                        .padding(.top, 10)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.25), value: session.isAuthenticated)
            .animation(.easeInOut(duration: 0.2), value: session.activeToast?.message)
            .sheet(isPresented: $session.shouldPresentPaywallSheet) {
                TrialPaywallScreen(isModal: true)
                    .environmentObject(session)
            }
            .sheet(item: $webDestination) { dest in
                WebViewSheet(destination: dest)
            }
            .onOpenURL { url in
                handleIncomingURL(url)
            }
        }
    }

    // Port of AppDelegate application(_:open:) & UrlRouter dispatch (0x10054a0e8, 0x100531fa0)
    private func handleIncomingURL(_ url: URL) {
        let dest = UrlRouter.resolve(url)
        switch dest {
        case .home:
            session.selectedTabIndex = 0
        case .courses:
            session.selectedTabIndex = 1
        case .course(let slug):
            session.pendingDeepLinkCourseSlug = slug
            session.selectedTabIndex = 1
        case .lesson:
            session.selectedTabIndex = 0
        case .leagues:
            session.selectedTabIndex = 2
        case .paywall, .paywallGroupPlans, .paywallSuccess:
            session.shouldPresentPaywallSheet = true
        case .accountSettings, .notificationPreferences:
            session.selectedTabIndex = session.user.isPremium ? 3 : 4
        case .logout:
            session.logOut()
        case .login, .passwordReset, .confirmEmail:
            session.selectedTabIndex = 0
        case .externalWeb(let webURL):
            webDestination = WebSheetDestination(url: webURL, title: "Brilliant")
        }
    }
}

public struct LaunchScreenSplashView: View {
    public var body: some View {
        ZStack {
            BrilliantColors.backgroundPrimary.ignoresSafeArea()
            VStack(spacing: 14) {
                BrilliantAssetImage("nux_logo", fallbackSystemName: "circle.hexagongrid.fill")
                    .frame(height: 36)
            }
        }
    }
}
