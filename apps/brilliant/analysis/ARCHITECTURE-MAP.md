# Brilliant v8.32.1 (Build 3752) — Reverse-Engineering Architecture Map

**Target Rebuild Profile**: **iPhone XS Max** (`iPhone11,6` / `iPhone11,4`, Apple A12 Bionic `arm64`, 6.5" OLED `414×896 pt @3x` / `1242×2688 px`, Portrait safe areas: Top `44 pt` Notch / Bottom `34 pt` Home Indicator, Landscape safe areas: Left/Right `44 pt` / Bottom `21 pt`, 60 Hz OLED, 4 GB RAM, Face ID) running **iOS 16.1.1**.

---

## 1. Binary & Security Assessment (Verified Evidence)

- **Source IPA**: `apps/brilliant/original/Brilliant-8.32.1.ipa`
- **Main Executable**: `Payload/Brilliant.app/Brilliant` (`31,792,048 bytes`, `arm64`)
  - **FairPlay Encryption**: `cryptid = 0` (`LC_ENCRYPTION_INFO_64`, fully decrypted)
  - **Deployment Target / SDK**: Original binary declares `minos 16.0.0`, `sdk 18.0.0` (Xcode 16.0); `MinimumOSVersion = 16.0`
  - **Bundle Identifier**: Original `com.brilliant.Brilliant` (Parallel rebuild identifier: `com.rebuild.brilliant` per `apps/apps-manifest.json`)
  - **Display Name / Version**: `Brilliant` (`8.32.1`, build `3752`, copyright `© 2012-2025 Brilliant.org`)
  - **PIE / Hardening**: `PIE`, `ARC` (`_objc_retain`), stack canaries (`___stack_chk_fail`), 5 `__mod_init_func` / `__init_offsets` constructors
- **Embedded Frameworks (`9` — all `cryptid = 0`)**:
  - `BrazeKit.framework` (`1.6M`) — CRM / push SDK (stripped in native rebuild)
  - `FBAEMKit.framework`, `FBSDKCoreKit.framework`, `FBSDKCoreKit_Basics.framework`, `FBSDKLoginKit.framework`, `FBSDKShareKit.framework` — Facebook Login & Share (stripped in native rebuild; email/Apple social flows use `AuthenticationServices` + `URLSession`)
  - `RiveRuntime.framework` — Vector state-machine animations (`.riv` replaced cleanly in rebuild with native SwiftUI/CoreAnimation animations + bundled PNG/JSON/MP4 resources)
  - `Sentry.framework` — Crash reporting (stripped; replaced with lightweight local logging)
  - `Shake.framework` — Bug reporting (stripped)
- **App Extension (`1` — `cryptid = 0`)**:
  - `PlugIns/CustomPushNote.appex/CustomPushNote` (`UNNotificationServiceExtension` handling rich push media attachments)
- **Original Entitlements (`entitlements.xml`) vs Ad-Hoc/TrollStore Rebuild**:
  - Original: `aps-environment: production`, `com.apple.developer.applesignin: [Default]`, `com.apple.developer.associated-domains: [applinks:brilliant.org, applinks:brilliantorg.app.link, applinks:brilliantorg-alternate.app.link]`, `com.apple.security.application-groups: [group.com.brilliant.Brilliant]`, `com.apple.developer.usernotifications.time-sensitive: true`, `get-task-allow: false`.
  - Unsigned/Ad-Hoc `.ipa` rebuild keeps `Entitlements.plist` empty (`{}`) or safe subset for **TrollStore 2**, **Sideloadly**, **AltStore**, and **SideStore** without requiring paid Apple Developer provisioning profiles.
- **URL Schemes (`Info.plist`)**: `brilliant`, `com.brilliant.Brilliant`
- **Privacy Strings (`Info.plist`)**: `NSPhotoLibraryUsageDescription`: `"This lets you share screenshots of your streaks!"`
- **Orientations (`Info.plist`)**: Portrait locked on iPhone (`UIInterfaceOrientationPortrait`) with light status bar preference (`UIStatusBarStyleLightContent`); adaptive safe-area geometry still handles iPhone XS Max top `44 pt` / bottom `34 pt`.

---

## 2. Architecture & Runtime Stack (Observed -> Native iOS 16.1.1 Mapping)

### Original Stack (`310` Swift source paths extracted)
- **App Architecture**: Hybrid **UIKit (`AppDelegate`, `TabBarController`, `LaunchScreenViewController`, `LessonContainerViewController`, `WebViewController`, `PaywallViewControllerMatureNew`) + SwiftUI (`UIHostingController` wrappers)** powered by Point-Free **TCA (`ComposableArchitecture`)**, **Apollo iOS GraphQL (`BrilliantGraphQL`)**, **URLSession REST (`BrilliantApi`)**, and **WKWebView JS bridge** (`LessonContainerViewController`).
- **iOS 17+ Trap Identified in Original Binary**:
  - Original binary uses TCA's iOS 17 `ObservationStateRegistrar` (`@Observable`) which causes crashes or compile blocks if built strictly against iOS 16.0–16.1.1 without guards.
  - **Rebuild Architecture Decision**: Reconstruct cleanly in **Swift 5.0 (`IPHONEOS_DEPLOYMENT_TARGET = "16.0"`)** using `ObservableObject` + `@Published` + `@StateObject` / `@ObservedObject` + `NavigationStack` + `PresentationDetents` (all iOS 16.0-native) across four explicit layers:
    1. `Sources/DesignSystem/`: `XSMaxMetrics`, `BrilliantColors` (`ColorScheme` + UI palette), `BrilliantTypography` (`CoFoBrilliant` / `CoFoRobert`), `BrilliantButtons`, `BrilliantContainers` (`CardWithShadow`, `GaugeProgressStyle`, `AnimatedShineView`, `StatusToastModifier`, `WrappingHStack`).
    2. `Sources/Core/`: Models, Storage (`UserDefaultsClient`, `Session`, `ServerManager`), Networking (`BrilliantApi`, `BrilliantGraphQLClient`, `CookieClient`, `UrlRouter`, `AuthenticationClient`), Audio/Haptics (`SoundEngine`, `Haptics`), and rich `OfflineFixtures` derived from extracted GraphQL & IB schemas.
    3. `Sources/App/`: `BrilliantApp.swift`, `AppDelegate.swift`, `TabBarController.swift`, `LaunchScreenViewController.swift`, `RootCoordinator.swift`.
    4. `Sources/Features/`: `NUX/`, `Home/`, `Courses/`, `Lesson/`, `Leagues/`, `Paywall/`, `More/`.

### Third-Party SDK Strip & Native Substitutes
| Original SDK / Dependency | Rebuild Treatment | Rationale |
|---|---|---|
| `FBSDK*` (`CoreKit`, `LoginKit`, `ShareKit`, `AEMKit`) | Removed (`ASWebAuthenticationSession` / native Share sheet) | Avoid Facebook binary bloat & tracking |
| `Amplitude` / `Experiment` / `BranchSDK` / `BrazeKit` / `Sentry` / `Shake` | Replaced with lightweight native `AnalyticsClient` + `ExperimentStore` + local `UNUserNotificationCenter` | Offline reliability & privacy |
| `RevenueCat` | Replaced with Apple `StoreKit` (`StoreKit 1/2`) `PaywallClient` (preserves real StoreKit purchases/restore; zero receipt spoofing) | Pure Apple frameworks |
| `Apollo` GraphQL + `TCA` + `RiveRuntime` | Native `URLSession` GraphQL client (`BrilliantGraphQLClient`), Swift 5 `ObservableObject` state stores, and native SwiftUI/CoreAnimation + `.m4a` + `.mp4` + `.json` media | Zero external package failures in CI |

---

## 3. Navigation & Screen Map (Evidence Citations)

### Root Flow (`AppDelegate.swift` @ `0x100545b58` -> `TabBarController.swift` @ `0x1000c4068`)
1. **Launch**: `LaunchScreenViewController.nib` (`#FFFFFF` / clean logo centering) -> checks `Session` (`isLoggedIn` / provisional user).
2. **Logged-Out / NUX Flow (`LoggedOut.swift` @ `0x10040aeec`, `NuxScreenFeature.swift` @ `0x100425aac`)**:
   - `LoggedOutView` -> `"Get started"` (enters NUX) or `"I already have an account"` (`LoginScreen`).
   - `NuxScreen` (`18` recovered `NuxPage` states in `__swift5_types`):
     1. `preSignupTourIntro` (`tour_slide1_new` / `tour_slide2` / `tour_slide3` — *"Learn efficiently"*, *"Master the essentials"*, *"Apply your learnings"*)
     2. `kojiIntro` (`NuxIntroView`)
     3. `persona` (`student`, `professional`, `lifelongLearner`, `parent`, `teacher`, `other`)
     4. `interest` (`math`, `computerScience`, `dataAnalysis`, `science`, etc.)
     5. `goalSlide`
     6. `topic` (`topic-math`, `topic-computer-science`, `topic-data-science-analysis`, `topic-science`)
     7. `comfortLevel` (`arithmetic`, `basic-algebra`, `algebra`, `calculus`, `beginner`..`advanced`)
     8. `skillsSlide` (`smarter_everyday_slide`)
     9. `dailyLearningGoal` (`Clock-5`, `Clock-10`, `Clock-15`, `Clock-20` mins/day)
     10. `habitTime` (`Morning`, `QuickBreak`, `NightlyRitual`, `AnotherTime`)
     11. `pushNotificationFirst` (`PushNotificationScreen`)
     12. `prop3`
     13. `testimonialSlide` (`William Clements`, `Jacob S.`, `R.T.` quotes @ `0x10155b5a0..0x10155b7e3`)
     14. `tryLol` (`TryLolView` -> interactive sample lesson preview)
     15. `lolLessonChoice` (`NUXLessonLoadingView`)
     16. `signUp` (`SignUpScreen`, `SignUpEmailScreen`, `SignUpSocialScreen`, `LoginScreen`)
     17. `paywall` (`TrialPaywallScreen` / `PaywallViewControllerMatureNew`)
     18. `learningPath` (`LLPNuxRecommendationsScreen` -> `LLPNuxDetailsScreen`)
3. **Logged-In Main TabBar (`UITabBarController`, 5 tabs recovered in ARM64)**:
   - **Tab 0 — `"Home"`** (`tab_home` @ `0x1002785cc..0x100278628`): `HomeHostingController` (`HomeV3` carousel cards + `HomeV2` daily path/streak header + `HomeStreakCalendarView` + `HomeStreakDetailSheet` + `OnDemandPracticeBanner` + `SaleBannerView` / `ContentMeteringBannerView`).
   - **Tab 1 — `"Courses"`** (`tab_courses` @ `0x1000c99a4..0x1000c9a08`): `CourseDirectoryHostingController` -> `CourseDirectoryScreen` (In Progress, Learning Paths `LLPDirectoryView`, Popular/Featured/Electives categories & search) -> `GameICPScreen` (`GameICPGameBoardView` + `GameICPToolTipView` + `ICPNavBarView` + `ICPRestartSheet` + `CourseInfoSectionView`).
   - **Tab 2 — `"Leagues"`** (`tab_leagues` @ `0x1002c9a54..0x1002c9ab8`): `LeaderboardHostingController` -> `LeaderboardTabView` (`LeaderboardLockedView` when `hasUnlockedLeagues == false`, `LeaderboardIntroView` on first unlock, `LeaderboardMainView` with Bronze -> Diamond leagues, `LeaderboardHeaderView`, `LeaderboardRowView`, `LeaderboardWeekEndstateView`).
   - **Tab 3 — `"Premium"`** (`tab_premium` @ `0x10045053c` & `0x1000c5ff8`, shown for non-premium users): `TrialPaywallScreen2` / `PaywallViewControllerMatureNew` (Annual vs Monthly pricing toggle, 6 `PaywallCourses*.nib` category tabs: `Foundational Math`, `Data Science`, `CS`, `Science`, `Advanced Math`, `Electives`, `Supercharge` benefits, testimonials & Trustpilot/awards badges, `Paywall_section*.mp4` previews).
   - **Tab 4 — `"Settings"`** (`tab_settings` @ `0x100398058..0x1003980bc`): `MoreTabHostingController` -> `MoreTabView` (Account badge, Premium subscription status -> `PremiumAccountScreen`, `AccountSettingsScreen` [Name, Age, Password, Email Addresses, Login Methods, Export Data, Deactivate Account], `NotificationsScreen` [Streak reminders/alerts, League updates/alerts, Weekly updates], Sound effects & Haptics toggles, `LegalScreen`, `ForceUpgradeView` / `MaintenanceView`, Dev `ServerPickerView` / `ExperimentsOverrideView`).
4. **Lesson Player & Endstate Pipeline (`LessonContainerViewController.swift` @ `0x100217618`, `WebViewController.swift` @ `0x1000b1b0c`)**:
   - Presents `WKWebView` with injected `CookieClient` session cookies and HTTP header `X-b-app-version: ios-<version>` (`0x10021957c`, `0x1000b2c38`).
   - Listens to WKScriptMessageHandler `"analyticsEvents"` (`closeLesson`, `lessonSetSlug`, `lessonComplete`, `streakAnimationFired`, `blockIndexChanged`, `browseAllCourses`) and intercepts `loadcompletenew://` (`0x1000b5b38`).
   - Supports offline native interactive lesson fallback when unreachable offline, transitioning into the multi-step `LessonEndStateView` (`12` recovered `EndstateScreen` cases: `lessonComplete`, `gamefeelStreak`, `gamefeelLeague`, `streakCharge`, `streakGoal`, `dailyHabit`, `pushOptIn`, `appStoreReview`, `chapterCelebration`, `premiumNudgeVideoAd`, `premiumNudgeMetering`, `premiumNudgeComparison`) + `ShareScreen` (`ShareViewModel` with streak digits & system share sheet).

---

## 4. Design System Ground Truth

### Color Palette (Recovered from `__cstring` `ColorScheme.HexValue` @ `0x10155910a..0x10155914a` & `.nib` resources)
| Token / Case | Hex | Usage |
|---|---|---|
| `ColorScheme.gray` | `#999999` | Muted borders / inactive nodes / neutral tags |
| `ColorScheme.green` | `#29CC57` | Brilliant signature green (CTAs, progress, active badges) |
| `ColorScheme.pear` | `#D8E82E` | Chartreuse / highlight accents |
| `ColorScheme.blue` | `#456DFF` | Logic / CS / Math primary accent |
| `ColorScheme.purple` | `#9D62FF` | Quantum / Electives / Pro badge accent |
| `ColorScheme.orange` | `#FF8D23` | Streak flame / Physics accent |
| `ColorScheme.red` | `#FF5D5D` | Warnings / Errors / Demotion risk |
| `ColorScheme.yellow` | `#F7C325` | Gold medals / XP stars / Streak charge |
| `ColorScheme.pink` | `#FF66FF` | Special highlight accent |
| UI Dark Ink / Surface | `#111111` / `#FFFFFF` / `#F7F7F7` / `#E5E5E5` | Text, cards, subtle light gray background & hairline borders (adaptive Light/Dark) |

### Typography (`Info.plist` `UIAppFonts` + OTF Name Tables)
- **CoFo Brilliant**: `CoFoBrilliant-Regular`, `CoFoBrilliant-Italic`, `CoFoBrilliant-Medium`, `CoFoBrilliant-MediumItalic`, `CoFoBrilliant-Bold`, `CoFoBrilliant-BoldItalic` (`.nib` sizes observed: `30 pt` Bold headers, `20 pt` titles, `17 pt` labels, `16 pt` body/CTA, `14 pt` secondary, `12 pt` small pills/lists).
- **CoFo Robert**: `CoFoRobert-Medium`, `CoFoRobert-MediumItalic` (editorial / STEM display headings & quotes).

### Audio (`Sounds.Event` -> `.m4a`) & Haptics (`Haptics.swift`)
- **39 `.m4a` sound files** mapped to exact `Sounds.Event` enum cases (`click1`..`4`, `tabControlButton`, `tabControlToggle`, `gameboardICPScroll`, `gameboardICPBlorb*`, `gameICPUnitComplete*`, `lessonEndstate*`, `streak*`, `leagues*`, `genericButtonTapped`, etc.).
- **Haptics**: `HapticClient` (`startup`, `play`, `playInLesson`) backed by `UIImpactFeedbackGenerator`, `UINotificationFeedbackGenerator`, and `CoreHaptics` (`CHHapticEngine`) toggleable via `UserDefaults`.

---

## 5. Networking, URL Routing & Persistence

- **Base URL (`Brilliant-URL.plist`)**: `https://brilliant.org` (overridable via `ServerManager` + `RecentServerAddress` / `RecentServerList` / `RecentServerSelected`).
- **GraphQL Endpoint**: `https://brilliant.org/graphql` (`BrilliantGraphQLClient`) with `43` recovered operation names (`Me`, `HomeData`, `HomeDataV3`, `GamifiedLoggedInHome`, `CourseList`, `Course`, `GameICP`, `LeaguesLeaderboard`, `DailyStreak`, `StreakStats`, `NuxQuestions`, `SaveNuxAnswers`, `EnrollInLLP`, `RecommendedLLPs`, `UserSettings`, `MoreTab`, etc.) and `19` fragments.
- **REST Endpoints (`BrilliantApi.swift`)**:
  - Auth: `/api/v1/apple-token-login/`, `/api/v2/login/`, `/api/v2/signup/`, `/api/v2/social-signup/`, `/api/v2/fb-token-login/`, `/api/v2/google-token-login/`
  - User / Desktop: `/api/v3/user-self/`, `/api/v3/trigger-mobile-to-desktop-transition-email/`
  - Leagues: `/api/v4/leagues/current/`, `/api/v4/leagues/welcome_to_leagues_dismissed/`, `/api/v4/leagues/viewed_endstate/`
  - Streak Profile: `/api/v1/profile_card/streak-animation`, `/api/v1/profile_card/viewed-streak-charge/`
- **Deep Link Regex Routes (`UrlRouter.swift` @ `0x100531fa0`)**:
  - `^/premium/success/?`, `^/(premium|subscribe)/?`, `^/premium/group-plans/?`
  - `^/account/password/reset/?`, `^/account/logout/?`, `^/account/confirm-email/?`, `^/(account|profile)/?`, `^/account/login/?`
  - `^/profile/all-notification-preferences/?`, `^/give-premium/?`, `^/accept-(bulk|gift)-subscription/.+?/?`
  - External/web fallback -> `WebViewController` (`help.brilliant.org`, `checkout.brilliant.org`).
- **Persistence Keys (`UserDefaultsClient`)**: `brilliant_device_id`, `lastTabBarItem`, `enable_sound_effects`, `highlight_leagues_tab`, `RecentServerAddress`, `RecentServerList`, `RecentServerSelected`, `numberOfAppLaunches`, `kCacheInvalidations`, `loginPushOptInPresentedTimestampKey`, `event_debugging_enabled`, `cio_identify_data`, `initial_super_properties`.

---

## 6. StoreKit Product Identifiers (`.storekit` Ground Truth)

- **Subscriptions**:
  - `brilliant_production_monthly` (`$9.99/mo`), `brilliant_production_annual` (`$59.99/yr`, `1M` period)
  - `brilliant_premium_discount_{0,20,25,35,50,65}_annual` / `_monthly`
  - `brilliant_premium_trial_0_annual` (`$94.99/yr`, `1W` free trial)
  - `rc_trial_{0,20,30}_annual`, `rc_standard_0_annual`, `rc_standard_0_monthly`
- **Legacy Non-Consumable Packs**: `com.brilliant.monthly`, `com.brilliant.annual`, `com.brilliant.brilliant.subscription.*`, `org.brilliant.*`.

---

## 7. Rebuild Verification Gate

Before declaring completion, the rebuild MUST pass:
1. `/opt/homebrew/bin/python3.13 tools/verify-ios-parity.py brilliant` (`RESULT: PASS`)
2. `/opt/homebrew/bin/python3.13 tools/verify-ios-parity.py brilliant --ci` (`RESULT: PASS`)
3. Swift 5 syntax/parse validation across every `.swift` file in `Sources/` and `Tests/`
4. Local `Info.plist`, `Assets.xcassets`, `Fonts/`, `Media/`, `en.lproj/`, `project.yml`, and GitHub Actions `.github/workflows/ios-build-ipa.yml` readiness check (`IPHONEOS_DEPLOYMENT_TARGET: "16.0"`, `SWIFT_VERSION: "5.0"`, `ARCHS: arm64`, `CODE_SIGNING_ALLOWED: NO`).
