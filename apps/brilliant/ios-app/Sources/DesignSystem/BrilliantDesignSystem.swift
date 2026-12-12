import SwiftUI
import UIKit

// MARK: - Target Hardware Geometry (iPhone XS Max / iOS 16.1.1)
// Evidence: .agents/rules/ios-rebuild-fidelity.md & Info.plist (MinimumOSVersion 16.0)
public enum XSMaxMetrics {
    public static let deviceName = "iPhone XS Max"
    public static let modelIdentifiers = ["iPhone11,6", "iPhone11,4"]
    public static let logicalPointSize = CGSize(width: 414, height: 896)
    public static let backingScaleFactor: CGFloat = 3.0
    public static let pixelResolution = CGSize(width: 1242, height: 2688)
    public static let portraitSafeAreaTop: CGFloat = 44
    public static let portraitSafeAreaBottom: CGFloat = 34
    public static let landscapeSafeAreaHorizontal: CGFloat = 44
    public static let landscapeSafeAreaBottom: CGFloat = 21
    public static let maxRefreshRateHz: Int = 60

    public static var standardHorizontalPadding: CGFloat { 20 }
    public static var compactHorizontalPadding: CGFloat { 16 }
    public static var primaryButtonHeight: CGFloat { 50 }
    public static var cardCornerRadius: CGFloat { 16 }
}

// MARK: - Brilliant Color Scheme Tokens
// Port of Brilliant.ColorScheme & HexValue (__cstring @ 0x10155910a..0x10155914a)
public enum BrilliantColorScheme: String, Codable, CaseIterable, Sendable {
    case gray
    case green
    case pear
    case blue
    case purple
    case orange
    case red
    case yellow
    case pink

    // Exact hex literals observed sequentially at 0x10155910a..0x10155914a
    public var hexString: String {
        switch self {
        case .gray: return "#999999"
        case .green: return "#29CC57"
        case .pear: return "#D8E82E"
        case .blue: return "#456DFF"
        case .purple: return "#9D62FF"
        case .orange: return "#FF8D23"
        case .red: return "#FF5D5D"
        case .yellow: return "#F7C325"
        case .pink: return "#FF66FF"
        }
    }

    public var color: Color {
        Color(hex: hexString)
    }

    public var uiColor: UIColor {
        UIColor(hex: hexString)
    }

    public var shadowColor: Color {
        switch self {
        case .green: return Color(hex: "#1BA642")
        case .blue: return Color(hex: "#2E4FCC")
        case .purple: return Color(hex: "#743FD1")
        case .orange: return Color(hex: "#CF6A0B")
        case .red: return Color(hex: "#C93B3B")
        case .yellow: return Color(hex: "#C7960C")
        case .pear: return Color(hex: "#A5B516")
        case .pink: return Color(hex: "#CC3BCC")
        case .gray: return Color(hex: "#737373")
        }
    }

    public static func from(hexOrName raw: String?) -> BrilliantColorScheme {
        guard let value = raw?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(), !value.isEmpty else {
            return .green
        }
        if let named = BrilliantColorScheme(rawValue: value) {
            return named
        }
        if let matched = allCases.first(where: { $0.hexString.lowercased() == value }) {
            return matched
        }
        return .green
    }
}

// MARK: - Adaptive Light / Dark Design System Palette (Cat & Sakura Warm Theme)
// Evidence: Brilliant-8.32.1 __cstring palette + PaywallViewControllerMatureNew.nib + Assets.xcassets
public enum BrilliantColors {
    public static let brandGreen = BrilliantColorScheme.green.color       // #29CC57
    public static let brandGreenDark = Color(hex: "#1BA642")
    public static let brandBlue = BrilliantColorScheme.blue.color         // #456DFF
    public static let brandPurple = BrilliantColorScheme.purple.color     // #9D62FF
    public static let brandOrange = BrilliantColorScheme.orange.color     // #FF8D23
    public static let brandYellow = BrilliantColorScheme.yellow.color     // #F7C325
    public static let brandRed = BrilliantColorScheme.red.color           // #FF5D5D
    public static let brandPear = BrilliantColorScheme.pear.color         // #D8E82E
    public static let brandPink = BrilliantColorScheme.pink.color         // #FF66FF
    public static let brandGray = BrilliantColorScheme.gray.color         // #999999
    public static let sakuraAccent = Color(hex: "#F07CA4")

    public static let rainbowGradient = LinearGradient(
        colors: [
            Color(hex: "#F48FB1"),
            Color(hex: "#E59A64"),
            Color(hex: "#5EB582"),
            Color(hex: "#5B9BD5")
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    public static let backgroundPrimary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(hex: "#22191D") : UIColor(hex: "#FFF9F5")
    })

    public static let backgroundSecondary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(hex: "#2E2226") : UIColor(hex: "#FFF1EB")
    })

    public static let cardSurface = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(hex: "#2E2226") : UIColor(hex: "#FFFDFB")
    })

    public static let elevatedSurface = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(hex: "#3B2C31") : UIColor(hex: "#FFF1EB")
    })

    public static let inkPrimary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(hex: "#FFF5F7") : UIColor(hex: "#3B262B")
    })

    public static let inkSecondary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(hex: "#CBB0B7") : UIColor(hex: "#8A6D74")
    })

    public static let borderSubtle = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(hex: "#4C373F") : UIColor(hex: "#F3D8E0")
    })

    public static let buttonDarkFill = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(hex: "#FFF5F7") : UIColor(hex: "#3B262B")
    })

    public static let buttonDarkText = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(hex: "#3B262B") : UIColor(hex: "#FFFDFB")
    })

    public static let buttonDarkLip = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(hex: "#E5C9D0") : UIColor(hex: "#241619")
    })

    public static let tabBarBackgroundUI = UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(hex: "#22191D") : UIColor(hex: "#FFF8F5")
    }

    public static let tabBarTintUI = UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(hex: "#F07CA4") : UIColor(hex: "#D95F8C")
    }

    public static let tabBarUnselectedUI = UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(hex: "#9B7E86") : UIColor(hex: "#A68B92")
    }
}

// MARK: - Cat & Sakura Theme Palette
// Evidence: Adapted from BrilliantColors design tokens for Vietnamese Natural Sciences Cat & Sakura theme
public enum SakuraTheme {
    public static let sakuraPink = Color(hex: "#F48FB1")
    public static let sakuraDeep = Color(hex: "#D85C8A")
    public static let sakuraBlush = Color(hex: "#FFE4EE")
    public static let creamBackground = Color(hex: "#FFF9F5")
    public static let catCaramel = Color(hex: "#E59A64")
    public static let catCocoa = Color(hex: "#4A3238")
    public static let matchaSage = Color(hex: "#5EB582")
    public static let skyPhysics = Color(hex: "#5B9BD5")
    public static let amberChemistry = Color(hex: "#F09B45")
    public static let roseMath = Color(hex: "#E66C95")
    public static let warmBorder = Color(hex: "#F2D5DF")

    public static let sakuraHeroGradient = LinearGradient(
        colors: [Color(hex: "#F48FB1"), Color(hex: "#D85C8A")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    public static let softCardGradient = LinearGradient(
        colors: [Color(hex: "#FFFDFB"), Color(hex: "#FFF1EB")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Hex Color Initializers
public extension UIColor {
    convenience init(hex: String, alpha: CGFloat = 1.0) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var intValue: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&intValue)
        let r, g, b, a: CGFloat
        switch cleaned.count {
        case 6:
            r = CGFloat((intValue >> 16) & 0xFF) / 255.0
            g = CGFloat((intValue >> 8) & 0xFF) / 255.0
            b = CGFloat(intValue & 0xFF) / 255.0
            a = alpha
        case 8:
            a = CGFloat((intValue >> 24) & 0xFF) / 255.0
            r = CGFloat((intValue >> 16) & 0xFF) / 255.0
            g = CGFloat((intValue >> 8) & 0xFF) / 255.0
            b = CGFloat(intValue & 0xFF) / 255.0
        default:
            r = 0.161; g = 0.800; b = 0.341; a = alpha
        }
        self.init(red: r, green: g, blue: b, alpha: a)
    }
}

public extension Color {
    init(hex: String, opacity: Double = 1.0) {
        self.init(uiColor: UIColor(hex: hex, alpha: CGFloat(opacity)))
    }
}

// MARK: - Typography (CoFo Brilliant & CoFo Robert)
// Evidence: Info.plist UIAppFonts + OTF PostScript names verified in Resources/Fonts/
public enum BrilliantFontWeight: String, CaseIterable {
    case regular = "CoFoBrilliant-Regular"
    case italic = "CoFoBrilliant-Italic"
    case medium = "CoFoBrilliant-Medium"
    case mediumItalic = "CoFoBrilliant-MediumItalic"
    case bold = "CoFoBrilliant-Bold"
    case boldItalic = "CoFoBrilliant-BoldItalic"
    case robertMedium = "CoFoRobert-Medium"
    case robertMediumItalic = "CoFoRobert-MediumItalic"

    public var systemFallbackWeight: UIFont.Weight {
        switch self {
        case .regular, .italic: return .regular
        case .medium, .mediumItalic, .robertMedium, .robertMediumItalic: return .medium
        case .bold, .boldItalic: return .bold
        }
    }
}

public enum BrilliantTypography {
    public static func uiFont(_ style: BrilliantFontWeight, size: CGFloat) -> UIFont {
        if let custom = UIFont(name: style.rawValue, size: size) {
            return custom
        }
        if style == .robertMedium || style == .robertMediumItalic {
            let desc = UIFont.systemFont(ofSize: size, weight: .medium).fontDescriptor.withDesign(.serif)
            if let serifDesc = desc {
                return UIFont(descriptor: serifDesc, size: size)
            }
        }
        return UIFont.systemFont(ofSize: size, weight: style.systemFallbackWeight)
    }

    public static func font(_ style: BrilliantFontWeight, size: CGFloat) -> Font {
        Font(uiFont(style, size: size))
    }

    public static let heroTitle = font(.bold, size: 30)
    public static let editorialTitle = font(.robertMedium, size: 26)
    public static let titleLarge = font(.bold, size: 24)
    public static let titleMedium = font(.bold, size: 20)
    public static let titleSmall = font(.bold, size: 17)
    public static let headline = font(.medium, size: 17)
    public static let bodyLarge = font(.regular, size: 16)
    public static let bodyMedium = font(.medium, size: 15)
    public static let bodyRegular = font(.regular, size: 15)
    public static let bodySmall = font(.regular, size: 13)
    public static let captionBold = font(.bold, size: 12)
    public static let caption = font(.regular, size: 12)
}

public extension Font {
    static func brilliant(_ weight: BrilliantFontWeight, size: CGFloat) -> Font {
        BrilliantTypography.font(weight, size: size)
    }
}

// MARK: - Brilliant Tactile Button Styles
// Port of ButtonStyles.swift (0x10012b928, 0x10012bdcc, 0x100282480) & BrilliantButtonUIKit.swift (0x10051a150)
public struct OffsetButtonStyle: ButtonStyle {
    public var backgroundColor: Color
    public var foregroundColor: Color
    public var lipColor: Color
    public var cornerRadius: CGFloat
    public var height: CGFloat
    public var lipDepth: CGFloat

    public init(
        backgroundColor: Color = BrilliantColors.brandGreen,
        foregroundColor: Color = .white,
        lipColor: Color = BrilliantColors.brandGreenDark,
        cornerRadius: CGFloat = 14,
        height: CGFloat = 50,
        lipDepth: CGFloat = 4
    ) {
        self.backgroundColor = backgroundColor
        self.foregroundColor = foregroundColor
        self.lipColor = lipColor
        self.cornerRadius = cornerRadius
        self.height = height
        self.lipDepth = lipDepth
    }

    public func makeBody(configuration: Configuration) -> some View {
        let offsetY: CGFloat = configuration.isPressed ? lipDepth : 0
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(lipColor)
                .offset(y: lipDepth)

            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(backgroundColor)
                .offset(y: offsetY)

            configuration.label
                .font(.brilliant(.bold, size: 16))
                .foregroundColor(foregroundColor)
                .offset(y: offsetY)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .padding(.bottom, lipDepth)
        .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

public typealias Primary3DButtonStyle = OffsetButtonStyle

public struct PillButtonStyle: ButtonStyle {
    public var isSelected: Bool
    public var accentColor: Color

    public init(isSelected: Bool = false, accentColor: Color = BrilliantColors.brandBlue) {
        self.isSelected = isSelected
        self.accentColor = accentColor
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.brilliant(.bold, size: 14))
            .foregroundColor(isSelected ? .white : BrilliantColors.inkPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
            .background(
                Capsule()
                    .fill(isSelected ? accentColor : BrilliantColors.backgroundSecondary)
            )
            .overlay(
                Capsule()
                    .strokeBorder(isSelected ? accentColor : BrilliantColors.borderSubtle, lineWidth: 1.5)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

public struct BrilliantOutlineButtonStyle: ButtonStyle {
    public var borderColor: Color = BrilliantColors.borderSubtle
    public var height: CGFloat = 50

    public init(borderColor: Color = BrilliantColors.borderSubtle, height: CGFloat = 50) {
        self.borderColor = borderColor
        self.height = height
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.brilliant(.bold, size: 16))
            .foregroundColor(BrilliantColors.inkPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(BrilliantColors.cardSurface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: 2)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// UIKit subclass used in PaywallViewControllerMatureNew.nib
// Port of BrilliantButtonUIKit (0x10051a150)
public final class BrilliantButtonUIKit: UIButton {
    public override init(frame: CGRect) {
        super.init(frame: frame)
        configureAppearance()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureAppearance()
    }

    private func configureAppearance() {
        layer.cornerRadius = 14
        layer.masksToBounds = true
        titleLabel?.font = BrilliantTypography.uiFont(.bold, size: 16)
    }

    public override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.12) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.98, y: 0.98) : .identity
            }
        }
    }
}

// MARK: - Shared Cards, Progress, Shimmer, Toast & Layout Helpers
// Port of CardWithShadowModifier, GaugeProgressStyle, AnimatedShineView, StatusToastModifier, WrappingHStack
public struct CardWithShadowModifier: ViewModifier {
    public var cornerRadius: CGFloat
    public var borderColor: Color
    public var shadowOffset: CGFloat

    public init(
        cornerRadius: CGFloat = 16,
        borderColor: Color = BrilliantColors.borderSubtle,
        shadowOffset: CGFloat = 3
    ) {
        self.cornerRadius = cornerRadius
        self.borderColor = borderColor
        self.shadowOffset = shadowOffset
    }

    public func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(borderColor)
                        .offset(y: shadowOffset)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(BrilliantColors.cardSurface)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(borderColor, lineWidth: 1.5)
                }
            )
            .padding(.bottom, shadowOffset)
    }
}

public extension View {
    func cardWithShadow(
        cornerRadius: CGFloat = 16,
        borderColor: Color = BrilliantColors.borderSubtle,
        shadowOffset: CGFloat = 3
    ) -> some View {
        modifier(CardWithShadowModifier(cornerRadius: cornerRadius, borderColor: borderColor, shadowOffset: shadowOffset))
    }
}

public struct CustomProgressView: View {
    public let progress: Double
    public var fillColor: Color = BrilliantColors.brandGreen
    public var trackColor: Color = BrilliantColors.elevatedSurface
    public var height: CGFloat = 10

    public init(
        progress: Double,
        fillColor: Color = BrilliantColors.brandGreen,
        trackColor: Color = BrilliantColors.elevatedSurface,
        height: CGFloat = 10
    ) {
        self.progress = min(max(progress, 0), 1)
        self.fillColor = fillColor
        self.trackColor = trackColor
        self.height = height
    }

    public var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(trackColor)
                Capsule()
                    .fill(fillColor)
                    .frame(width: max(progress > 0 ? height : 0, geo.size.width * progress))
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: progress)
            }
        }
        .frame(height: height)
    }
}

public struct GaugeProgressStyle: ProgressViewStyle {
    public var strokeColor: Color = BrilliantColors.brandGreen
    public var strokeWidth: CGFloat = 8

    public init(strokeColor: Color = BrilliantColors.brandGreen, strokeWidth: CGFloat = 8) {
        self.strokeColor = strokeColor
        self.strokeWidth = strokeWidth
    }

    public func makeBody(configuration: Configuration) -> some View {
        let fraction = configuration.fractionCompleted ?? 0
        ZStack {
            Circle()
                .stroke(BrilliantColors.elevatedSurface, lineWidth: strokeWidth)
            Circle()
                .trim(from: 0, to: CGFloat(fraction))
                .stroke(strokeColor, style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

public struct AnimatedShineView: View {
    @State private var animate = false

    public init() {}

    public var body: some View {
        LinearGradient(
            colors: [.clear, Color.white.opacity(0.45), .clear],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .offset(x: animate ? 260 : -260)
        .onAppear {
            withAnimation(.linear(duration: 2.2).repeatForever(autoreverses: false)) {
                animate = true
            }
        }
        .allowsHitTesting(false)
    }
}

public struct WrappingHStack: Layout {
    public var spacing: CGFloat

    public init(spacing: CGFloat = 8) {
        self.spacing = spacing
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? XSMaxMetrics.logicalPointSize.width
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth, height: y + rowHeight)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX && x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

public struct StatusToastBanner: View {
    public let message: String
    public var isError: Bool

    public init(message: String, isError: Bool = false) {
        self.message = message
        self.isError = isError
    }

    public var body: some View {
        HStack(spacing: 10) {
            Image(systemName: isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                .foregroundColor(isError ? BrilliantColors.brandRed : BrilliantColors.brandGreen)
            Text(message)
                .font(.brilliant(.medium, size: 14))
                .foregroundColor(BrilliantColors.inkPrimary)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(BrilliantColors.cardSurface)
                .shadow(color: Color.black.opacity(0.14), radius: 10, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(isError ? BrilliantColors.brandRed.opacity(0.4) : BrilliantColors.brandGreen.opacity(0.4), lineWidth: 1)
        )
    }
}
