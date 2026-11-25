# Brilliant (Clone)

1:1 native Swift rebuild targeting **iPhone XS Max (iPhone11,6 / 414x896 @3x / arm64)** on **iOS 16.1.1**.

## Project Metadata
- **Slug**: `brilliant`
- **XcodeGen Target**: `Brilliant`
- **Rebuild Version**: `v8.32.2` (`3753`) — auto-incremented on every CI run/re-run
- **Original Source Version**: `8.32.1` (`com.brilliant.Brilliant`)
- **Rebuild Bundle Identifier**: `com.rebuild.brilliant`
- **Deployment Target**: `iOS 16.0` (`arm64`, `SWIFT_VERSION: 5.0`)
- **Signing Mode**: `unsigned-adhoc-trollstore-sideloadly` (unsigned / inside-out ad-hoc signed `.ipa` for TrollStore 2, Sideloadly, AltStore, SideStore)

## Layout
- `apps/brilliant/ios-app/` — XcodeGen `project.yml`, Swift `Sources/`, resources, and `Tests/`
- `apps/brilliant/analysis/` — Static inventory, `ARCHITECTURE-MAP.md`, metadata, and disassembly evidence
- `.github/workflows/ios-build-ipa.yml` — Automated macOS CI pipeline building the `arm64` `.ipa` & publishing direct `.ipa` releases (`latest-brilliant`)

## Versioning, Verification & Local Project Generation
```bash
python3 tools/bump-ios-version.py brilliant
python3 tools/verify-ios-parity.py brilliant --ci
xcodegen generate --spec apps/brilliant/ios-app/project.yml --project apps/brilliant/ios-app
```
