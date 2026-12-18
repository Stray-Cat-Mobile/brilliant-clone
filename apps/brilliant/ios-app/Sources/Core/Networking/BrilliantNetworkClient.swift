import Foundation

// MARK: - HTTP Headers Client
// Port of HttpHeaders.swift (0x10155f110)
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
