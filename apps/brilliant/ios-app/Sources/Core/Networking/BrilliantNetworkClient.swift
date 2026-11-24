import Combine
import Foundation
import StoreKit
import WebKit

// MARK: - HTTP Headers & Cookie Client
// Port of HttpHeaders.swift (0x10155f110) & CookieClient.swift (0x10155c9a0, 0x100065cbc)
public enum BrilliantHttpHeaders {
    public static func defaultHeaders(appVersion: String = "8.32.1") -> [String: String] {
        [
            "X-b-app-version": "ios-\(appVersion)",
            "Accept": "application/json",
            "Content-Type": "application/json",
            "User-Agent": "Brilliant-iOS/\(appVersion) (iPhone XS Max; iOS 16.1.1)"
        ]
    }

    public static func apply(to request: inout URLRequest, appVersion: String = "8.32.1") {
        guard let url = request.url, (url.host ?? "").contains("brilliant.org") else { return }
        for (k, v) in defaultHeaders(appVersion: appVersion) {
            if request.value(forHTTPHeaderField: k) == nil {
                request.setValue(v, forHTTPHeaderField: k)
            }
        }
    }
}

public final class CookieClient {
    public static let shared = CookieClient()

    private init() {}

    @MainActor
    public func syncDeviceCookie(to webView: WKWebView? = nil, baseURL: URL) async {
        let host = baseURL.host ?? "brilliant.org"
        var props: [HTTPCookiePropertyKey: Any] = [
            .name: "brilliant_device_id",
            .value: UserDefaultsClient.shared.deviceId,
            .domain: host.hasPrefix("brilliant.org") ? ".brilliant.org" : host,
            .path: "/",
            .secure: "TRUE"
        ]
        if let cookie = HTTPCookie(properties: props) {
            HTTPCookieStorage.shared.setCookie(cookie)
            if let store = webView?.configuration.websiteDataStore.httpCookieStore {
                await store.setCookie(cookie)
            }
        }
        props.removeAll()
    }
}

// MARK: - Brilliant REST & GraphQL Client
// Port of BrilliantApi.swift (0x10155ecc0, 0x1000608e0) & GraphQL operations (brilliant-graphql.txt)
public enum BrilliantEndpoint: String {
    case appleTokenLogin = "/api/v1/apple-token-login/"
    case fbTokenLogin = "/api/v2/fb-token-login/"
    case googleTokenLogin = "/api/v2/google-token-login/"
    case login = "/api/v2/login/"
    case signup = "/api/v2/signup/"
    case socialSignup = "/api/v2/social-signup/"
    case userSelf = "/api/v3/user-self/"
    case desktopTransitionEmail = "/api/v3/trigger-mobile-to-desktop-transition-email/"
    case leaguesCurrent = "/api/v4/leagues/current/"
    case leaguesDismissWelcome = "/api/v4/leagues/welcome_to_leagues_dismissed/"
    case leaguesViewedEndstate = "/api/v4/leagues/viewed_endstate/"
    case profileStreakAnimation = "/api/v1/profile_card/streak-animation"
    case profileViewedStreakCharge = "/api/v1/profile_card/viewed-streak-charge/"
}

public enum BrilliantGraphQLOperation: String, CaseIterable {
    case me = "Me"
    case homeData = "HomeData"
    case homeDataV3 = "HomeDataV3"
    case gamifiedLoggedInHome = "GamifiedLoggedInHome"
    case homeV2CourseDisplay = "HomeV2CourseDisplay"
    case homeV2RecommendedCourses = "HomeV2RecommendedCourses"
    case courseList = "CourseList"
    case course = "Course"
    case gameICP = "GameICP"
    case leaguesLeaderboard = "LeaguesLeaderboard"
    case dailyStreak = "DailyStreak"
    case streakStats = "StreakStats"
    case nuxQuestions = "NuxQuestions"
    case suggestedNuxContent = "SuggestedNuxContent"
    case userSettings = "UserSettings"
    case moreTab = "MoreTab"
    case saveNuxAnswers = "SaveNuxAnswers"
    case enrollInLLPFromNUX = "EnrollInLLP"
    case resetLessonUserState = "ResetLessonUserState"
}

public enum NetworkError: LocalizedError {
    case invalidURL
    case nonClientNetworkError(Error)
    case httpStatus(Int, String?)

    public var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid server URL."
        case .nonClientNetworkError(let err): return err.localizedDescription
        case .httpStatus(let code, let detail): return detail ?? "Server responded with status \(code)."
        }
    }
}

public actor BrilliantApi {
    public static let shared = BrilliantApi()
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func post(endpoint: BrilliantEndpoint, body: [String: Any] = [:]) async throws -> Data {
        let baseURL = await MainActor.run { ServerManager.shared.baseURL }
        guard let url = URL(string: endpoint.rawValue, relativeTo: baseURL)?.absoluteURL else {
            throw NetworkError.invalidURL
        }
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.httpMethod = "POST"
        BrilliantHttpHeaders.apply(to: &request)
        if !body.isEmpty {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        let (data, response) = try await session.data(for: request)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw NetworkError.httpStatus(http.statusCode, String(data: data, encoding: .utf8))
        }
        return data
    }

    public func executeGraphQL(operation: BrilliantGraphQLOperation, query: String, variables: [String: Any] = [:]) async throws -> Data {
        let graphqlURL = await MainActor.run { ServerManager.shared.graphqlURL }
        var request = URLRequest(url: graphqlURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.httpMethod = "POST"
        BrilliantHttpHeaders.apply(to: &request)
        let payload: [String: Any] = [
            "operationName": operation.rawValue,
            "query": query,
            "variables": variables
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        let (data, response) = try await session.data(for: request)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw NetworkError.httpStatus(http.statusCode, nil)
        }
        return data
    }
}

// MARK: - URL Deep Link Router
// Port of UrlRouter.swift (0x100531fa0..0x100539360)
public enum DeepLinkDestination: Equatable, Sendable {
    case home
    case courses
    case course(slug: String)
    case lesson(courseSlug: String, lessonSlug: String)
    case leagues
    case paywall
    case paywallGroupPlans
    case paywallSuccess
    case accountSettings
    case notificationPreferences
    case login
    case passwordReset
    case confirmEmail
    case logout
    case externalWeb(URL)
}

public enum UrlRouter {
    // Exact regex routes recovered from UrlRouter.summary.txt
    public static func resolve(_ url: URL) -> DeepLinkDestination {
        if url.scheme == "brilliant" {
            let path = "/" + [url.host, url.path].compactMap { $0 }.joined(separator: "")
            return resolvePath(path, originalURL: url)
        }
        return resolvePath(url.path.isEmpty ? "/" : url.path, originalURL: url)
    }

    public static func resolvePath(_ path: String, originalURL: URL? = nil) -> DeepLinkDestination {
        let normalized = path.trimmingCharacters(in: .whitespacesAndNewlines)
        if matches("^/premium/success/?", normalized) { return .paywallSuccess }
        if matches("^/premium/group-plans/?", normalized) { return .paywallGroupPlans }
        if matches("^/(premium|subscribe)/?", normalized) || matches("^/give-premium/?", normalized) { return .paywall }
        if matches("^/account/password/reset/?", normalized) { return .passwordReset }
        if matches("^/account/logout/?", normalized) { return .logout }
        if matches("^/account/confirm-email/?", normalized) { return .confirmEmail }
        if matches("^/account/login/?", normalized) { return .login }
        if matches("^/profile/all-notification-preferences/?", normalized) { return .notificationPreferences }
        if matches("^/(account|profile)/?", normalized) { return .accountSettings }
        if matches("^/leagues/?", normalized) { return .leagues }
        if matches("^/courses/?$", normalized) { return .courses }
        if normalized.hasPrefix("/courses/") {
            let comps = normalized.split(separator: "/").map(String.init)
            if comps.count >= 2 {
                return .course(slug: comps[1])
            }
        }
        if let fallbackURL = originalURL {
            return .externalWeb(fallbackURL)
        }
        return .home
    }

    private static func matches(_ pattern: String, _ text: String) -> Bool {
        text.range(of: pattern, options: .regularExpression) != nil
    }
}

// MARK: - StoreKit Paywall Client
// Port of PaywallClient.swift (0x10155dbd0) & Brilliant: Learn interactively.storekit
@MainActor
public final class PaywallClient: ObservableObject {
    public static let shared = PaywallClient()

    @Published public private(set) var products: [Product] = []
    @Published public private(set) var isLoading: Bool = false
    @Published public private(set) var purchaseError: String?

    // Verified product IDs from Brilliant: Learn interactively.storekit
    public static let productIdentifiers: [String] = [
        "brilliant_production_annual",
        "brilliant_production_monthly",
        "brilliant_premium_trial_0_annual",
        "brilliant_premium_discount_0_annual",
        "brilliant_premium_discount_20_annual",
        "brilliant_premium_discount_50_annual",
        "rc_trial_0_annual",
        "rc_standard_0_annual",
        "rc_standard_0_monthly"
    ]

    public func loadProducts() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            products = try await Product.products(for: Self.productIdentifiers)
        } catch {
            // Keep catalog fallback visible cleanly when running unsigned without StoreKit sandbox
        }
    }

    public func purchase(productId: String, session: SessionStore) async -> Bool {
        purchaseError = nil
        if let skProduct = products.first(where: { $0.id == productId }) {
            do {
                let result = try await skProduct.purchase()
                switch result {
                case .success(let verification):
                    if case .verified(let tx) = verification {
                        await tx.finish()
                        session.user.isPremium = true
                        session.activeProductIdentifier = productId
                        session.persist()
                        SoundEngine.shared.play(.streakCelebration)
                        HapticClient.shared.play(.lessonSuccess)
                        return true
                    }
                    purchaseError = "Transaction could not be verified by the App Store."
                    return false
                case .pending:
                    purchaseError = "Purchase is pending parental or StoreKit approval."
                    return false
                case .userCancelled:
                    return false
                @unknown default:
                    return false
                }
            } catch {
                purchaseError = error.localizedDescription
                return false
            }
        }
        purchaseError = "App Store Connect product '\(productId)' is unavailable in unsigned sideload builds without an active StoreKit configuration."
        return false
    }

    public func restorePurchases(session: SessionStore) async -> Bool {
        purchaseError = nil
        do {
            try await AppStore.sync()
            var hasActiveEntitlement = false
            for await entitlement in Transaction.currentEntitlements {
                if case .verified(let tx) = entitlement, tx.revocationDate == nil {
                    session.activeProductIdentifier = tx.productID
                    hasActiveEntitlement = true
                }
            }
            session.user.isPremium = hasActiveEntitlement
            session.persist()
            if !hasActiveEntitlement {
                purchaseError = "No active Brilliant Premium App Store purchases were found for this Apple ID."
            }
            return hasActiveEntitlement
        } catch {
            purchaseError = error.localizedDescription
            return false
        }
    }
}
