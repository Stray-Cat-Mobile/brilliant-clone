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
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = UIColor(SakuraTheme.creamBackground)
        navAppearance.shadowColor = UIColor(SakuraTheme.warmBorder).withAlphaComponent(0.6)
        navAppearance.titleTextAttributes = [
            .font: BrilliantTypography.uiFont(.bold, size: 17),
            .foregroundColor: UIColor(SakuraTheme.catCocoa)
        ]
        navAppearance.largeTitleTextAttributes = [
            .font: BrilliantTypography.uiFont(.bold, size: 30),
            .foregroundColor: UIColor(SakuraTheme.catCocoa)
        ]
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().tintColor = UIColor(SakuraTheme.sakuraDeep)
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
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var session = SessionStore.shared
    @State private var showLaunchSplash: Bool = true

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
                        .zIndex(2)
                }

                if let toast = session.activeToast {
                    StatusToastBanner(message: toast.message, isError: toast.isError)
                        .padding(.horizontal, 16)
                        .padding(.top, 10)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .zIndex(3)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: session.isAuthenticated)
            .animation(.easeInOut(duration: 0.2), value: session.activeToast?.message)
            .task {
                session.refreshStreakForCurrentDate()
                session.scheduleBackgroundMongoSync()
            }
            .onChange(of: scenePhase) { newPhase in
                if newPhase == .active {
                    session.refreshStreakForCurrentDate()
                    session.scheduleBackgroundMongoSync()
                }
            }
            .onAppear {
                guard showLaunchSplash else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                    withAnimation(.easeOut(duration: 0.35)) {
                        showLaunchSplash = false
                    }
                }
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
        case .home, .lesson, .login, .passwordReset, .confirmEmail, .leagues, .paywall, .paywallGroupPlans, .paywallSuccess:
            session.selectedTabIndex = 0
        case .courses:
            session.selectedTabIndex = 1
        case .course(let slug):
            session.pendingDeepLinkCourseSlug = slug
            session.selectedTabIndex = 1
        case .accountSettings, .notificationPreferences:
            session.selectedTabIndex = 2
        case .logout:
            session.logOut()
        case .externalWeb:
            session.selectedTabIndex = 0
        }
        session.selectedTabIndex = min(max(0, session.selectedTabIndex), 2)
    }
}

public struct LaunchScreenSplashView: View {
    @State private var appearScale: CGFloat = 0.92

    public init() {}

    public var body: some View {
        ZStack {
            SakuraTheme.creamBackground.ignoresSafeArea()
            SakuraPetalsBackgroundView(petalCount: 14, opacity: 0.5)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                AnimatedCatMascotView(mood: .happy, size: 110, showSakuraFlower: true)
                    .scaleEffect(appearScale)

                VStack(spacing: 6) {
                    Text("Sakura Neko Brain")
                        .font(.brilliant(.bold, size: 28))
                        .foregroundColor(SakuraTheme.sakuraDeep)

                    Text("Luyện trí não Toán · Lý · Hoá · Sinh")
                        .font(.brilliant(.medium, size: 15))
                        .foregroundColor(SakuraTheme.catCocoa.opacity(0.8))
                }
            }
            .padding(24)
        }
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.72)) {
                appearScale = 1.0
            }
        }
    }
}
