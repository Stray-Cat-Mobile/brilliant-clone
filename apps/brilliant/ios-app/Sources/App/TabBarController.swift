import SwiftUI
import UIKit

// MARK: - Sakura Neko Root TabBarController
// Port of TabBarController.swift (0x1000c4068..0x1000c67b0)
// Simplified 3-tab Vietnamese Natural Sciences brain-training layout:
//   0: Luyện nhanh (HomeScreen)
//   1: Môn học (CourseDirectoryScreen)
//   2: Hồ sơ mèo (MoreTabView)
public final class BrilliantTabBarController: UITabBarController, UITabBarControllerDelegate {
    private let session: SessionStore
    private var onSelectIndex: (Int) -> Void

    public init(session: SessionStore, onSelectIndex: @escaping (Int) -> Void) {
        self.session = session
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
        rebuildTabs()
    }

    private func configureAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = BrilliantColors.tabBarBackgroundUI
        appearance.shadowColor = UIColor(SakuraTheme.warmBorder).withAlphaComponent(0.75)

        let normalAttrs: [NSAttributedString.Key: Any] = [
            .foregroundColor: BrilliantColors.tabBarUnselectedUI,
            .font: BrilliantTypography.uiFont(.medium, size: 11)
        ]
        let selectedAttrs: [NSAttributedString.Key: Any] = [
            .foregroundColor: BrilliantColors.tabBarTintUI,
            .font: BrilliantTypography.uiFont(.bold, size: 11)
        ]

        [appearance.stackedLayoutAppearance, appearance.inlineLayoutAppearance, appearance.compactInlineLayoutAppearance].forEach { itemAppearance in
            itemAppearance.normal.iconColor = BrilliantColors.tabBarUnselectedUI
            itemAppearance.normal.titleTextAttributes = normalAttrs
            itemAppearance.selected.iconColor = BrilliantColors.tabBarTintUI
            itemAppearance.selected.titleTextAttributes = selectedAttrs
        }

        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.tintColor = BrilliantColors.tabBarTintUI
        tabBar.unselectedItemTintColor = BrilliantColors.tabBarUnselectedUI
    }

    public func rebuildTabs() {
        let homeVC = makeHostedController(
            rootView: AnyView(HomeScreen().environmentObject(session)),
            title: "Luyện nhanh",
            systemName: "sparkles",
            tag: 0
        )

        let coursesVC = makeHostedController(
            rootView: AnyView(CourseDirectoryScreen().environmentObject(session)),
            title: "Môn học",
            systemName: "books.vertical.fill",
            tag: 1
        )

        let profileVC = makeHostedController(
            rootView: AnyView(MoreTabView().environmentObject(session)),
            title: "Hồ sơ mèo",
            systemName: "pawprint.fill",
            tag: 2
        )

        setViewControllers([homeVC, coursesVC, profileVC], animated: false)
    }

    public func syncIfNeeded(selectedIndex: Int) {
        guard let count = viewControllers?.count, count > 0 else { return }
        let clamped = min(max(0, selectedIndex), count - 1)
        if self.selectedIndex != clamped {
            self.selectedIndex = clamped
        }
    }

    private func makeHostedController(
        rootView: AnyView,
        title: String,
        systemName: String,
        tag: Int
    ) -> UIHostingController<AnyView> {
        let controller = UIHostingController(rootView: rootView)
        let image = UIImage(systemName: systemName)?.withRenderingMode(.alwaysTemplate)
        let item = UITabBarItem(title: title, image: image, selectedImage: image)
        item.tag = tag
        controller.tabBarItem = item
        return controller
    }

    public func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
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
        uiViewController.syncIfNeeded(selectedIndex: session.selectedTabIndex)
    }
}
