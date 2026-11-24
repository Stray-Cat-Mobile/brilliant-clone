import SwiftUI
import UIKit

// MARK: - Brilliant Root TabBarController
// Port of TabBarController.swift (0x1000c4068..0x1000c67b0)
// Exact tabs verified from ARM64:
//   0: Home ("tab_home" @ 0x1002785cc)
//   1: Courses ("tab_courses" @ 0x1000c99a4)
//   2: Leagues ("tab_leagues" @ 0x1002c9a54)
//   3: Premium ("tab_premium" @ 0x10045053c, visible for non-premium)
//   4: Settings ("tab_settings" @ 0x100398058)
public final class BrilliantTabBarController: UITabBarController, UITabBarControllerDelegate {
    private let session: SessionStore
    private var lastIsPremium: Bool
    private var onSelectIndex: (Int) -> Void

    public init(session: SessionStore, onSelectIndex: @escaping (Int) -> Void) {
        self.session = session
        self.lastIsPremium = session.user.isPremium
        self.onSelectIndex = onSelectIndex
        super.init(nibName: nil, bundle: nil)
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
        configureAppearance()
        rebuildTabs(isPremium: session.user.isPremium)
    }

    private func configureAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = BrilliantColors.tabBarBackgroundUI
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.tintColor = BrilliantColors.tabBarTintUI
        tabBar.unselectedItemTintColor = BrilliantColors.tabBarUnselectedUI
    }

    public func rebuildTabs(isPremium: Bool) {
        lastIsPremium = isPremium

        let homeVC = makeHostedController(
            rootView: AnyView(HomeScreen().environmentObject(session)),
            title: "Home",
            assetName: "tab_home",
            fallbackSystemName: "house.fill",
            tag: 0
        )

        let coursesVC = makeHostedController(
            rootView: AnyView(CourseDirectoryScreen().environmentObject(session)),
            title: "Courses",
            assetName: "tab_courses",
            fallbackSystemName: "books.vertical.fill",
            tag: 1
        )

        let leaguesVC = makeHostedController(
            rootView: AnyView(LeaderboardTabView().environmentObject(session)),
            title: "Leagues",
            assetName: "tab_leagues",
            fallbackSystemName: "shield.fill",
            tag: 2
        )

        let settingsVC = makeHostedController(
            rootView: AnyView(MoreTabView().environmentObject(session)),
            title: "Settings",
            assetName: "tab_settings",
            fallbackSystemName: "gearshape.fill",
            tag: 4
        )

        if isPremium {
            setViewControllers([homeVC, coursesVC, leaguesVC, settingsVC], animated: false)
        } else {
            let paywallVC = makeHostedController(
                rootView: AnyView(PaywallContainerScreen(isModal: false).environmentObject(session)),
                title: "Premium",
                assetName: "tab_premium",
                fallbackSystemName: "key.fill",
                tag: 3
            )
            setViewControllers([homeVC, coursesVC, leaguesVC, paywallVC, settingsVC], animated: false)
        }
    }

    public func syncIfNeeded(selectedIndex: Int, isPremium: Bool) {
        if lastIsPremium != isPremium {
            rebuildTabs(isPremium: isPremium)
        }
        guard let count = viewControllers?.count, count > 0 else { return }
        let clamped = min(max(0, selectedIndex), count - 1)
        if self.selectedIndex != clamped {
            self.selectedIndex = clamped
        }
    }

    private func makeHostedController(
        rootView: AnyView,
        title: String,
        assetName: String,
        fallbackSystemName: String,
        tag: Int
    ) -> UIHostingController<AnyView> {
        let controller = UIHostingController(rootView: rootView)
        let image = UIImage(named: assetName) ?? UIImage(systemName: fallbackSystemName)
        let tabImage = image?.withRenderingMode(.alwaysOriginal)
        let item = UITabBarItem(title: title, image: tabImage, selectedImage: tabImage)
        item.tag = tag
        controller.tabBarItem = item
        return controller
    }

    public func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        SoundEngine.shared.play(.tabControlButton)
        HapticClient.shared.play(.tabControlButton)
        UserDefaultsClient.shared.lastTabBarItem = selectedIndex
        onSelectIndex(selectedIndex)
    }
}

public struct TabBarControllerRepresentable: UIViewControllerRepresentable {
    @ObservedObject public var session: SessionStore

    public init(session: SessionStore) {
        self.session = session
    }

    public func makeUIViewController(context: Context) -> BrilliantTabBarController {
        BrilliantTabBarController(session: session) { newIdx in
            DispatchQueue.main.async {
                if session.selectedTabIndex != newIdx {
                    session.selectedTabIndex = newIdx
                }
            }
        }
    }

    public func updateUIViewController(_ uiViewController: BrilliantTabBarController, context: Context) {
        uiViewController.syncIfNeeded(selectedIndex: session.selectedTabIndex, isPremium: session.user.isPremium)
    }
}
