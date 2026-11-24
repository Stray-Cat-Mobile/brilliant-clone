# iOS App Evidence Inventory — `brilliant`

- **Decryption Status**: **PASS — DECRYPTED (`cryptid == 0`)**: Ready for REA / Ghidra / Hopper / IDA decompilation.
- **App Bundle**: `Brilliant.app`
- **Main Executable**: `Brilliant` (31,792,048 B)
- **CFBundleIdentifier**: `com.brilliant.Brilliant`
- **Display Name**: `Brilliant`
- **Version / Build**: `8.32.1` (`3752`)
- **Original MinimumOSVersion**: `10.0` (Rebuild target: **`iOS 16.0` for iPhone XS Max iOS 16.1.1**)
- **Detected Runtime Stack**: SwiftUI, UIKit, Swift, Objective-C, Metal, CoreData, SQLite
- **Assets.car**: Assets.car (8,241,096 B) — 562 renditions, 432 unique names
- **Exported Localizations**: 264 `.strings`/`.stringsdict` file(s) -> `analysis/metadata/strings-lproj/`

## 1. Main Mach-O Slices & FairPlay Check

| Arch | 64-bit | `cryptid` | Encrypted? | MinOS | SDK |
|---|---|---|---|---|---|
| `arm64` | True | `[0]` | NO (OK) | `16.0.0` | `18.0.0` |

## 2. Embedded Frameworks & Dynamic Libraries

| Framework / Dylib | Size | Archs | Encrypted? | MinOS |
|---|---:|---|---|---|
| `FBSDKCoreKit.framework` | 3,957,872 B | `arm64` | NO | `12.0.0` |
| `RiveRuntime.framework` | 3,747,280 B | `arm64` | NO | `14.0.0` |
| `Shake.framework` | 3,196,592 B | `arm64` | NO | `12.0.0` |
| `FBSDKLoginKit.framework` | 937,072 B | `arm64` | NO | `12.0.0` |
| `FBSDKShareKit.framework` | 817,392 B | `arm64` | NO | `12.0.0` |
| `FBAEMKit.framework` | 607,792 B | `arm64` | NO | `12.0.0` |
| `FBSDKCoreKit_Basics.framework` | 162,672 B | `arm64` | NO | `12.0.0` |
| `BrazeKit.framework` | 35,584 B | `arm64` | NO | `100.0.0` |
| `Sentry.framework` | 35,536 B | `arm64` | NO | `100.0.0` |

## 3. Permissions, URL Schemes, Extensions & Resources

- **Permissions (`NS*UsageDescription`)**: `NSPhotoLibraryUsageDescription`
- **URL Schemes (`CFBundleURLTypes`)**: `brilliant`, `com.brilliant.Brilliant`, `fb326254770799145`, `com.googleusercontent.apps.252005599926-dvnghqjpov2fj5rp465an0vsoqag3fp0`
- **App Extensions (`PlugIns/*.appex`)**: `PlugIns/CustomPushNote.appex`
- **Bundled Fonts**: `CoFoBrilliant-Bold.otf`, `CoFoBrilliant-BoldItalic.otf`, `CoFoBrilliant-Italic.otf`, `CoFoBrilliant-Medium.otf`, `CoFoBrilliant-MediumItalic.otf`, `CoFoBrilliant-Regular.otf`, `CoFoRobert-Medium.otf`, `CoFoRobert-MediumItalic.otf`, `Frameworks/Shake.framework/Roobert-Bold.otf`, `Frameworks/Shake.framework/Roobert-Medium.otf`, `GoogleSignIn_GoogleSignIn.bundle/Roboto-Bold.ttf`, `braze-swift-sdk_BrazeUI.bundle/FontAwesome.otf`
- **CoreData / Databases**: *(none)*
- **Interface Builder (`.nib` / `.storyboardc`)**: 17 item(s) — samples: `Frameworks/Shake.framework/SHKScreenshotVC.storyboardc`, `Frameworks/Shake.framework/SHKScreenshotVC.storyboardc/ScreenshotID.nib`, `Frameworks/Shake.framework/SHKScreenshotVC.storyboardc/x0n-cR-uDu-view-Jlv-bX-B75.nib`, `LaunchScreenViewController.storyboardc`, `LaunchScreenViewController.storyboardc/LaunchScreenViewController.nib`, `LaunchScreenViewController.storyboardc/UK2-sB-Eff-view-0VA-XB-vjG.nib`, `PaywallCoursesAdvancedMath.nib`, `PaywallCoursesCS.nib`, `PaywallCoursesDataScience.nib`, `PaywallCoursesElectives.nib`, `PaywallCoursesFoundationalMath.nib`, `PaywallCoursesScience.nib`

## 4. File Type Breakdown

| Extension | Count |
|---|---:|
| `.strings` | 263 |
| `.plist` | 42 |
| `.m4a` | 39 |
| `.xcprivacy` | 34 |
| `(no-ext)` | 25 |
| `.riv` | 18 |
| `.nib` | 14 |
| `.otf` | 11 |
| `.mp4` | 11 |
| `.png` | 5 |
| `.car` | 4 |
| `.def` | 4 |
| `.json` | 4 |
| `.license` | 3 |
| `.txt` | 2 |
| `.sinf` | 2 |
| `.supf` | 2 |
| `.supp` | 2 |
| `.supx` | 2 |
| `.sketch` | 2 |

## 5. Next Steps (Stage 1 -> Stage 4)
1. Verify **Decryption Status** above is `PASS (cryptid == 0)`.
2. Run REA `open_bundle_resources` (`inspect_plist`, `decode_interface_builder`, `inspect_asset_catalog`, `inspect_keyed_archive`) and `open_binary` (`project_apple_application_graph`, `inspect_macho`, `inspect_signature`, Ghidra/Hopper/IDA).
3. Write `apps/brilliant/analysis/ARCHITECTURE-MAP.md` before coding `ios-app/Sources/`.
