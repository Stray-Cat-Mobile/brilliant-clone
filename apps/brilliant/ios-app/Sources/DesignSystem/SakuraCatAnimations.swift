import Combine
import SwiftUI

// MARK: - Cat Mood State
// Evidence: Custom Cat & Sakura animation primitives for iOS 16.0+ SwiftUI (SWIFT_VERSION 5.0)
public enum CatMood: Equatable, Sendable {
    case happy
    case cheering
    case thinking
    case oops
    case sleepy
}

// MARK: - Animated Cat Mascot View
// Evidence: Pure SwiftUI vector shapes + iOS 16 TimelineView & spring animations (no iOS 17+ APIs)
public struct AnimatedCatMascotView: View {
    public let mood: CatMood
    public let size: CGFloat
    public let showSakuraFlower: Bool

    @State private var isBreathing = false
    @State private var earWiggle = false
    @State private var isBlinking = false
    @State private var moodBounce = false

    private let blinkTimer = Timer.publish(every: 3.4, on: .main, in: .common).autoconnect()

    public init(
        mood: CatMood = .happy,
        size: CGFloat = 92,
        showSakuraFlower: Bool = true
    ) {
        self.mood = mood
        self.size = size
        self.showSakuraFlower = showSakuraFlower
    }

    public var body: some View {
        let headWidth = size * 0.76
        let headHeight = size * 0.64
        let furCream = Color(hex: "#FFF5EA")
        let furShade = Color(hex: "#F6DFC9")
        let cocoa = SakuraTheme.catCocoa
        let caramel = SakuraTheme.catCaramel

        ZStack {
            // Swaying tail behind the cat bust
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let speed = mood == .cheering ? 4.4 : (mood == .sleepy ? 1.4 : 2.6)
                let swayAngle = sin(t * speed) * (mood == .cheering ? 18 : 11)
                CatTailShape()
                    .stroke(
                        caramel,
                        style: StrokeStyle(lineWidth: max(4, size * 0.095), lineCap: .round, lineJoin: .round)
                    )
                    .overlay(
                        CatTailShape()
                            .stroke(
                                cocoa.opacity(0.25),
                                style: StrokeStyle(lineWidth: max(1, size * 0.02), lineCap: .round)
                            )
                    )
                    .frame(width: size * 0.34, height: size * 0.34)
                    .offset(x: size * 0.33, y: size * 0.16)
                    .rotationEffect(.degrees(swayAngle), anchor: .bottomLeading)
            }

            // Main breathing & mood-bouncing cat body
            ZStack {
                // Soft warm glow behind cheering cat
                if mood == .cheering {
                    Circle()
                        .fill(SakuraTheme.sakuraBlush.opacity(0.65))
                        .frame(width: size * 0.94, height: size * 0.94)
                        .scaleEffect(isBreathing ? 1.05 : 0.96)
                }

                // Ears (left and right)
                HStack(spacing: headWidth * 0.30) {
                    CatEarView(
                        width: headWidth * 0.34,
                        height: headHeight * 0.42,
                        furColor: furCream,
                        earTipColor: caramel,
                        cocoaColor: cocoa,
                        innerColor: SakuraTheme.sakuraPink.opacity(0.75)
                    )
                    .rotationEffect(
                        .degrees(earLeftAngle),
                        anchor: .bottom
                    )

                    CatEarView(
                        width: headWidth * 0.34,
                        height: headHeight * 0.42,
                        furColor: furCream,
                        earTipColor: caramel,
                        cocoaColor: cocoa,
                        innerColor: SakuraTheme.sakuraPink.opacity(0.75)
                    )
                    .scaleEffect(x: -1, y: 1)
                    .rotationEffect(
                        .degrees(earRightAngle),
                        anchor: .bottom
                    )
                }
                .offset(y: -headHeight * 0.38)

                // Rounded Cat Bust / Shoulders
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [furCream, furShade],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: headWidth * 0.72, height: headHeight * 0.46)
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(cocoa, lineWidth: max(1.5, size * 0.026))
                    )
                    .offset(y: headHeight * 0.36)

                // Little Caramel Collar with Sakura Charm
                Capsule(style: .continuous)
                    .fill(SakuraTheme.sakuraDeep)
                    .frame(width: headWidth * 0.42, height: size * 0.065)
                    .offset(y: headHeight * 0.25)

                Circle()
                    .fill(SakuraTheme.catCaramel)
                    .frame(width: size * 0.09, height: size * 0.09)
                    .overlay(Circle().stroke(cocoa, lineWidth: max(1, size * 0.016)))
                    .offset(y: headHeight * 0.29)

                // Rounded Cat Head
                Ellipse()
                    .fill(
                        LinearGradient(
                            colors: [furCream, Color(hex: "#FBEBDD")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: headWidth, height: headHeight)
                    .overlay(
                        Ellipse()
                            .stroke(cocoa, lineWidth: max(1.6, size * 0.028))
                    )

                // Forehead tabby stripes (gentle caramel accents)
                VStack(spacing: size * 0.02) {
                    Capsule().fill(caramel.opacity(0.75)).frame(width: size * 0.10, height: size * 0.024)
                    HStack(spacing: size * 0.04) {
                        Capsule().fill(caramel.opacity(0.6)).frame(width: size * 0.06, height: size * 0.02)
                        Capsule().fill(caramel.opacity(0.6)).frame(width: size * 0.06, height: size * 0.02)
                    }
                }
                .offset(y: -headHeight * 0.31)

                // Rosy Sakura Cheeks
                HStack(spacing: headWidth * 0.44) {
                    Ellipse()
                        .fill(SakuraTheme.sakuraPink.opacity(mood == .cheering ? 0.72 : 0.48))
                        .frame(width: size * 0.13, height: size * 0.075)
                    Ellipse()
                        .fill(SakuraTheme.sakuraPink.opacity(mood == .cheering ? 0.72 : 0.48))
                        .frame(width: size * 0.13, height: size * 0.075)
                }
                .offset(y: headHeight * 0.11)

                // Eyes (mood-driven)
                catEyesView(headWidth: headWidth, headHeight: headHeight, cocoa: cocoa)
                    .offset(y: -headHeight * 0.03)

                // Nose & Mouth
                VStack(spacing: size * 0.012) {
                    CatNoseShape()
                        .fill(SakuraTheme.sakuraDeep)
                        .frame(width: size * 0.085, height: size * 0.06)

                    catMouthView(cocoa: cocoa)
                }
                .offset(y: headHeight * 0.13)

                // Whiskers
                CatWhiskersView(size: size, cocoa: cocoa)
                    .offset(y: headHeight * 0.09)

                // Paws reacting to mood
                catPawsView(furCream: furCream, cocoa: cocoa, headWidth: headWidth, headHeight: headHeight)

                // Tiny Sakura Blossom pinned near the right ear
                if showSakuraFlower {
                    SakuraBlossomPinView(diameter: size * 0.25)
                        .rotationEffect(.degrees(earWiggle ? 8 : -5))
                        .offset(x: headWidth * 0.34, y: -headHeight * 0.41)
                }

                // Mood Accent Badges (sparkles / Zzz / ?)
                moodBadgeOverlay(headWidth: headWidth, headHeight: headHeight)
            }
            .rotationEffect(.degrees(headTiltAngle))
            .scaleEffect(moodBounce ? 1.07 : (isBreathing ? 1.02 : 0.99))
            .offset(y: isBreathing ? -size * 0.024 : size * 0.018)
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.1).repeatForever(autoreverses: true)) {
                isBreathing = true
            }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                earWiggle = true
            }
        }
        .onReceive(blinkTimer) { _ in
            guard mood == .happy || mood == .thinking else { return }
            withAnimation(.easeInOut(duration: 0.08)) {
                isBlinking = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                withAnimation(.easeInOut(duration: 0.1)) {
                    isBlinking = false
                }
            }
        }
        .onChange(of: mood) { newMood in
            if newMood == .cheering || newMood == .oops {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.5)) {
                    moodBounce = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.26) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.68)) {
                        moodBounce = false
                    }
                }
            }
        }
    }

    private var earLeftAngle: Double {
        switch mood {
        case .oops: return -24
        case .sleepy: return -18
        case .cheering: return earWiggle ? -18 : -6
        default: return earWiggle ? -14 : -9
        }
    }

    private var earRightAngle: Double {
        switch mood {
        case .oops: return 24
        case .sleepy: return 18
        case .cheering: return earWiggle ? 18 : 6
        default: return earWiggle ? 14 : 9
        }
    }

    private var headTiltAngle: Double {
        switch mood {
        case .thinking: return -5.5
        case .oops: return earWiggle ? 3.5 : -3.5
        case .cheering: return earWiggle ? 2.5 : -2.5
        case .sleepy: return 3.0
        case .happy: return 0
        }
    }

    @ViewBuilder
    private func catEyesView(headWidth: CGFloat, headHeight: CGFloat, cocoa: Color) -> some View {
        let eyeSpacing = headWidth * 0.28
        let eyeSize = size * 0.105

        switch mood {
        case .cheering:
            HStack(spacing: eyeSpacing) {
                HappyEyeArc()
                    .stroke(cocoa, style: StrokeStyle(lineWidth: max(2, size * 0.032), lineCap: .round))
                    .frame(width: eyeSize * 1.25, height: eyeSize * 0.72)
                HappyEyeArc()
                    .stroke(cocoa, style: StrokeStyle(lineWidth: max(2, size * 0.032), lineCap: .round))
                    .frame(width: eyeSize * 1.25, height: eyeSize * 0.72)
            }
        case .oops:
            HStack(spacing: eyeSpacing) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: eyeSize * 1.25, height: eyeSize * 1.25)
                    Circle()
                        .stroke(cocoa, lineWidth: max(1.8, size * 0.028))
                        .frame(width: eyeSize * 1.25, height: eyeSize * 1.25)
                    Circle()
                        .fill(cocoa)
                        .frame(width: eyeSize * 0.45, height: eyeSize * 0.45)
                }
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: eyeSize * 1.25, height: eyeSize * 1.25)
                    Circle()
                        .stroke(cocoa, lineWidth: max(1.8, size * 0.028))
                        .frame(width: eyeSize * 1.25, height: eyeSize * 1.25)
                    Circle()
                        .fill(cocoa)
                        .frame(width: eyeSize * 0.45, height: eyeSize * 0.45)
                }
            }
        case .sleepy:
            HStack(spacing: eyeSpacing) {
                SleepyEyeArc()
                    .stroke(cocoa, style: StrokeStyle(lineWidth: max(1.8, size * 0.028), lineCap: .round))
                    .frame(width: eyeSize * 1.2, height: eyeSize * 0.55)
                SleepyEyeArc()
                    .stroke(cocoa, style: StrokeStyle(lineWidth: max(1.8, size * 0.028), lineCap: .round))
                    .frame(width: eyeSize * 1.2, height: eyeSize * 0.55)
            }
        case .happy, .thinking:
            HStack(spacing: eyeSpacing) {
                if isBlinking {
                    Capsule()
                        .fill(cocoa)
                        .frame(width: eyeSize * 1.15, height: max(2, size * 0.028))
                    Capsule()
                        .fill(cocoa)
                        .frame(width: eyeSize * 1.15, height: max(2, size * 0.028))
                } else {
                    let pupilShiftX: CGFloat = mood == .thinking ? size * 0.018 : 0
                    let pupilShiftY: CGFloat = mood == .thinking ? -size * 0.015 : 0
                    ForEach(0..<2, id: \.self) { _ in
                        ZStack {
                            Circle()
                                .fill(cocoa)
                                .frame(width: eyeSize, height: eyeSize * 1.08)
                            Circle()
                                .fill(Color.white)
                                .frame(width: eyeSize * 0.34, height: eyeSize * 0.34)
                                .offset(x: -eyeSize * 0.16 + pupilShiftX, y: -eyeSize * 0.2 + pupilShiftY)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func catMouthView(cocoa: Color) -> some View {
        switch mood {
        case .cheering:
            ZStack(alignment: .top) {
                CatCheerMouthShape()
                    .fill(SakuraTheme.sakuraDeep)
                    .frame(width: size * 0.15, height: size * 0.09)
                CatCheerMouthShape()
                    .stroke(cocoa, style: StrokeStyle(lineWidth: max(1.5, size * 0.022), lineCap: .round, lineJoin: .round))
                    .frame(width: size * 0.15, height: size * 0.09)
            }
        case .oops:
            Circle()
                .stroke(cocoa, lineWidth: max(1.5, size * 0.024))
                .background(Circle().fill(SakuraTheme.sakuraPink.opacity(0.6)))
                .frame(width: size * 0.08, height: size * 0.08)
        case .sleepy:
            Capsule()
                .fill(cocoa)
                .frame(width: size * 0.06, height: max(1.5, size * 0.02))
        case .happy, .thinking:
            CatSmileShape()
                .stroke(cocoa, style: StrokeStyle(lineWidth: max(1.6, size * 0.024), lineCap: .round, lineJoin: .round))
                .frame(width: size * 0.17, height: size * 0.065)
        }
    }

    @ViewBuilder
    private func catPawsView(furCream: Color, cocoa: Color, headWidth: CGFloat, headHeight: CGFloat) -> some View {
        let pawW = size * 0.16
        let pawH = size * 0.13
        switch mood {
        case .cheering:
            HStack(spacing: headWidth * 0.52) {
                CatPawView(width: pawW, height: pawH, furColor: furCream, cocoaColor: cocoa)
                    .rotationEffect(.degrees(-26))
                    .offset(y: earWiggle ? -size * 0.03 : 0)
                CatPawView(width: pawW, height: pawH, furColor: furCream, cocoaColor: cocoa)
                    .rotationEffect(.degrees(26))
                    .offset(y: earWiggle ? -size * 0.03 : 0)
            }
            .offset(y: headHeight * 0.25)
        case .thinking:
            HStack(spacing: headWidth * 0.34) {
                CatPawView(width: pawW, height: pawH, furColor: furCream, cocoaColor: cocoa)
                    .offset(y: headHeight * 0.42)
                CatPawView(width: pawW, height: pawH, furColor: furCream, cocoaColor: cocoa)
                    .rotationEffect(.degrees(-22))
                    .offset(x: -size * 0.04, y: headHeight * 0.25)
            }
        default:
            HStack(spacing: headWidth * 0.28) {
                CatPawView(width: pawW, height: pawH, furColor: furCream, cocoaColor: cocoa)
                CatPawView(width: pawW, height: pawH, furColor: furCream, cocoaColor: cocoa)
            }
            .offset(y: headHeight * 0.44)
        }
    }

    @ViewBuilder
    private func moodBadgeOverlay(headWidth: CGFloat, headHeight: CGFloat) -> some View {
        switch mood {
        case .cheering:
            Image(systemName: "sparkles")
                .font(.system(size: size * 0.16, weight: .bold))
                .foregroundColor(SakuraTheme.amberChemistry)
                .offset(x: -headWidth * 0.56, y: -headHeight * 0.46)
                .scaleEffect(earWiggle ? 1.12 : 0.9)
        case .thinking:
            Text("?")
                .font(.system(size: size * 0.17, weight: .heavy, design: .rounded))
                .foregroundColor(SakuraTheme.skyPhysics)
                .offset(x: -headWidth * 0.55, y: -headHeight * 0.44)
                .offset(y: isBreathing ? -2 : 2)
        case .sleepy:
            Text("z")
                .font(.system(size: size * 0.15, weight: .bold, design: .rounded))
                .foregroundColor(SakuraTheme.sakuraDeep.opacity(0.8))
                .offset(x: -headWidth * 0.52, y: -headHeight * 0.42)
                .offset(y: isBreathing ? -3 : 2)
        case .oops:
            Text("!")
                .font(.system(size: size * 0.16, weight: .heavy, design: .rounded))
                .foregroundColor(SakuraTheme.roseMath)
                .offset(x: -headWidth * 0.55, y: -headHeight * 0.44)
        case .happy:
            EmptyView()
        }
    }
}

private struct CatEarView: View {
    let width: CGFloat
    let height: CGFloat
    let furColor: Color
    let earTipColor: Color
    let cocoaColor: Color
    let innerColor: Color

    var body: some View {
        ZStack {
            CatEarTriangle()
                .fill(furColor)
            CatEarTriangle()
                .fill(earTipColor.opacity(0.32))
                .mask(
                    VStack {
                        Rectangle().frame(height: height * 0.45)
                        Spacer(minLength: 0)
                    }
                )
            CatEarTriangle()
                .stroke(cocoaColor, style: StrokeStyle(lineWidth: max(1.4, width * 0.09), lineCap: .round, lineJoin: .round))
            CatEarTriangle()
                .fill(innerColor)
                .scaleEffect(0.56)
                .offset(y: height * 0.11)
        }
        .frame(width: width, height: height)
    }
}

private struct CatEarTriangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.midX - rect.width * 0.08, y: rect.minY + rect.height * 0.12),
            control: CGPoint(x: rect.minX + rect.width * 0.05, y: rect.midY * 0.65)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.midX + rect.width * 0.09, y: rect.minY + rect.height * 0.12),
            control: CGPoint(x: rect.midX, y: rect.minY)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.06, y: rect.maxY),
            control: CGPoint(x: rect.maxX - rect.width * 0.04, y: rect.midY * 0.72)
        )
        path.closeSubpath()
        return path
    }
}

private struct CatTailShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY * 0.85))
        path.addCurve(
            to: CGPoint(x: rect.maxX * 0.86, y: rect.minY + rect.height * 0.18),
            control1: CGPoint(x: rect.maxX * 0.65, y: rect.maxY * 0.95),
            control2: CGPoint(x: rect.maxX * 0.98, y: rect.midY * 0.95)
        )
        return path
    }
}

private struct CatNoseShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.minY + rect.height * 0.2))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.minY + rect.height * 0.2),
            control: CGPoint(x: rect.midX, y: rect.minY)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control: CGPoint(x: rect.maxX, y: rect.midY * 1.1)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.minY + rect.height * 0.2),
            control: CGPoint(x: rect.minX, y: rect.midY * 1.1)
        )
        return path
    }
}

private struct CatSmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.2))
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.25),
            control: CGPoint(x: rect.width * 0.25, y: rect.maxY * 1.15)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.2),
            control: CGPoint(x: rect.width * 0.75, y: rect.maxY * 1.15)
        )
        return path
    }
}

private struct CatCheerMouthShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.18))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.18),
            control: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.42)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.18),
            control: CGPoint(x: rect.midX, y: rect.maxY * 1.25)
        )
        return path
    }
}

private struct HappyEyeArc: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.minY - rect.height * 0.35)
        )
        return path
    }
}

private struct SleepyEyeArc: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY * 1.25)
        )
        return path
    }
}

private struct CatWhiskersView: View {
    let size: CGFloat
    let cocoa: Color

    var body: some View {
        HStack(spacing: size * 0.36) {
            VStack(spacing: size * 0.032) {
                Capsule().fill(cocoa.opacity(0.65)).frame(width: size * 0.14, height: max(1, size * 0.016))
                    .rotationEffect(.degrees(8))
                Capsule().fill(cocoa.opacity(0.65)).frame(width: size * 0.15, height: max(1, size * 0.016))
                Capsule().fill(cocoa.opacity(0.65)).frame(width: size * 0.13, height: max(1, size * 0.016))
                    .rotationEffect(.degrees(-8))
            }
            VStack(spacing: size * 0.032) {
                Capsule().fill(cocoa.opacity(0.65)).frame(width: size * 0.14, height: max(1, size * 0.016))
                    .rotationEffect(.degrees(-8))
                Capsule().fill(cocoa.opacity(0.65)).frame(width: size * 0.15, height: max(1, size * 0.016))
                Capsule().fill(cocoa.opacity(0.65)).frame(width: size * 0.13, height: max(1, size * 0.016))
                    .rotationEffect(.degrees(8))
            }
        }
    }
}

private struct CatPawView: View {
    let width: CGFloat
    let height: CGFloat
    let furColor: Color
    let cocoaColor: Color

    var body: some View {
        ZStack {
            Capsule(style: .continuous)
                .fill(furColor)
            Capsule(style: .continuous)
                .stroke(cocoaColor, lineWidth: max(1.3, width * 0.10))
            Circle()
                .fill(SakuraTheme.sakuraPink.opacity(0.7))
                .frame(width: width * 0.36, height: width * 0.36)
                .offset(y: height * 0.1)
        }
        .frame(width: width, height: height)
    }
}

private struct SakuraBlossomPinView: View {
    let diameter: CGFloat

    var body: some View {
        ZStack {
            ForEach(0..<5, id: \.self) { idx in
                SakuraPetalShape()
                    .fill(
                        LinearGradient(
                            colors: [SakuraTheme.sakuraBlush, SakuraTheme.sakuraPink],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: diameter * 0.44, height: diameter * 0.52)
                    .offset(y: -diameter * 0.26)
                    .rotationEffect(.degrees(Double(idx) * 72))
            }
            Circle()
                .fill(SakuraTheme.amberChemistry)
                .frame(width: diameter * 0.24, height: diameter * 0.24)
            Circle()
                .fill(SakuraTheme.sakuraDeep)
                .frame(width: diameter * 0.11, height: diameter * 0.11)
        }
        .frame(width: diameter, height: diameter)
    }
}

private struct SakuraPetalShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let bottom = CGPoint(x: rect.midX, y: rect.maxY)
        let leftNotch = CGPoint(x: rect.midX - rect.width * 0.14, y: rect.minY + rect.height * 0.08)
        let centerNotch = CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.22)
        let rightNotch = CGPoint(x: rect.midX + rect.width * 0.14, y: rect.minY + rect.height * 0.08)

        path.move(to: bottom)
        path.addCurve(
            to: leftNotch,
            control1: CGPoint(x: rect.minX - rect.width * 0.06, y: rect.maxY * 0.65),
            control2: CGPoint(x: rect.minX + rect.width * 0.05, y: rect.minY)
        )
        path.addLine(to: centerNotch)
        path.addLine(to: rightNotch)
        path.addCurve(
            to: bottom,
            control1: CGPoint(x: rect.maxX - rect.width * 0.05, y: rect.minY),
            control2: CGPoint(x: rect.maxX + rect.width * 0.06, y: rect.maxY * 0.65)
        )
        path.closeSubpath()
        return path
    }
}

// MARK: - Falling Sakura Petals Background
// Evidence: iOS 16.0+ TimelineView(.animation) + Canvas particle rendering
public struct SakuraPetalsBackgroundView: View {
    public let petalCount: Int
    public let opacity: Double

    private let specs: [PetalSpec]

    public init(petalCount: Int = 14, opacity: Double = 0.55) {
        self.petalCount = max(0, petalCount)
        self.opacity = opacity
        self.specs = (0..<max(0, petalCount)).map { index in
            PetalSpec(index: index)
        }
    }

    public var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                guard size.width > 0, size.height > 0 else { return }
                let time = timeline.date.timeIntervalSinceReferenceDate

                for spec in specs {
                    let verticalSpan = Double(size.height) + 60.0
                    let rawY = time * spec.fallSpeed + spec.initialOffsetY * verticalSpan
                    let y = CGFloat(rawY.truncatingRemainder(dividingBy: verticalSpan) - 30.0)
                    let swayX = CGFloat(sin(time * spec.swayFrequency + spec.phase)) * spec.swayAmplitude
                    let x = spec.baseXFraction * size.width + swayX
                    let angle = Angle.radians(time * spec.rotationSpeed + spec.phase)

                    let petalSize = CGSize(width: spec.size, height: spec.size * 1.25)
                    let petalRect = CGRect(
                        x: -petalSize.width / 2,
                        y: -petalSize.height / 2,
                        width: petalSize.width,
                        height: petalSize.height
                    )

                    context.drawLayer { layer in
                        layer.opacity = opacity * spec.alphaScale
                        layer.translateBy(x: x, y: y)
                        layer.rotate(by: angle)
                        let petalPath = SakuraPetalShape().path(in: petalRect)
                        layer.fill(petalPath, with: .color(spec.color))
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }

    private struct PetalSpec {
        let baseXFraction: CGFloat
        let initialOffsetY: Double
        let fallSpeed: Double
        let swayAmplitude: CGFloat
        let swayFrequency: Double
        let rotationSpeed: Double
        let phase: Double
        let size: CGFloat
        let alphaScale: Double
        let color: Color

        init(index: Int) {
            let f = Double(index)
            let hash1 = abs(sin(f * 12.9898 + 1.23))
            let hash2 = abs(sin(f * 78.233 + 4.56))
            let hash3 = abs(sin(f * 45.164 + 7.89))

            self.baseXFraction = CGFloat(0.05 + 0.90 * hash1)
            self.initialOffsetY = hash2
            self.fallSpeed = 16.0 + 18.0 * hash3
            self.swayAmplitude = CGFloat(14.0 + 16.0 * hash2)
            self.swayFrequency = 0.8 + 0.9 * hash1
            self.rotationSpeed = (index % 2 == 0 ? 1.0 : -1.0) * (0.6 + 1.0 * hash3)
            self.phase = f * 1.37
            self.size = CGFloat(9.0 + 7.0 * hash1)
            self.alphaScale = 0.65 + 0.35 * hash2

            let palette: [Color] = [
                SakuraTheme.sakuraPink,
                SakuraTheme.sakuraBlush,
                Color(hex: "#F8BBD0"),
                Color(hex: "#FFD6E6")
            ]
            self.color = palette[index % palette.count]
        }
    }
}

// MARK: - Celebratory Sakura & Sparkle Burst Overlay
// Evidence: iOS 16.0+ Animatable Canvas burst driven by single-parameter onChange
public struct SakuraBurstOverlay: View {
    public let isActive: Bool

    @State private var burstProgress: Double = 0
    @State private var burstCount: Int = 0

    public init(isActive: Bool) {
        self.isActive = isActive
    }

    public var body: some View {
        SakuraBurstField(progress: burstProgress, seed: burstCount)
            .allowsHitTesting(false)
            .onAppear {
                if isActive {
                    triggerBurst()
                }
            }
            .onChange(of: isActive) { active in
                if active {
                    triggerBurst()
                } else {
                    burstProgress = 0
                }
            }
    }

    private func triggerBurst() {
        burstCount += 1
        burstProgress = 0
        withAnimation(.easeOut(duration: 1.25)) {
            burstProgress = 1.0
        }
    }
}

private struct SakuraBurstField: View, Animatable {
    var progress: Double
    let seed: Int

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        Canvas { context, size in
            guard progress > 0.001, progress < 0.999, size.width > 0, size.height > 0 else { return }

            let origin = CGPoint(x: size.width * 0.5, y: size.height * 0.56)
            let fade = progress < 0.72 ? 1.0 : max(0.0, 1.0 - (progress - 0.72) / 0.28)
            let palette: [Color] = [
                SakuraTheme.sakuraPink,
                SakuraTheme.sakuraDeep,
                SakuraTheme.sakuraBlush,
                SakuraTheme.catCaramel,
                SakuraTheme.matchaSage,
                Color(hex: "#F7C325")
            ]

            for i in 0..<26 {
                let fi = Double(i) + Double(seed % 5) * 0.37
                let spreadAngle = -Double.pi * 0.88 + (Double.pi * 0.76) * (Double(i) / 25.0)
                let jitter = sin(fi * 9.3) * 0.14
                let angle = spreadAngle + jitter
                let maxDistance = Double(min(size.width, size.height)) * (0.34 + 0.36 * abs(sin(fi * 3.7)))
                let traveled = maxDistance * progress
                let gravity = 70.0 * progress * progress

                let x = origin.x + CGFloat(cos(angle) * traveled)
                let y = origin.y + CGFloat(sin(angle) * traveled + gravity)
                let particleScale = CGFloat(0.65 + 0.55 * abs(cos(fi * 2.1))) * CGFloat(1.0 - progress * 0.25)
                let rotation = Angle.radians(progress * 4.5 * (i % 2 == 0 ? 1 : -1) + fi)
                let color = palette[i % palette.count]

                context.drawLayer { layer in
                    layer.opacity = fade * 0.92
                    layer.translateBy(x: x, y: y)
                    layer.rotate(by: rotation)

                    if i % 3 == 0 {
                        // 4-point sparkle
                        let s = CGFloat(11.0) * particleScale
                        let rect = CGRect(x: -s / 2, y: -s / 2, width: s, height: s)
                        layer.fill(SparkleStarShape().path(in: rect), with: .color(color))
                    } else {
                        // Sakura petal
                        let w = CGFloat(11.0) * particleScale
                        let h = CGFloat(14.0) * particleScale
                        let rect = CGRect(x: -w / 2, y: -h / 2, width: w, height: h)
                        layer.fill(SakuraPetalShape().path(in: rect), with: .color(color))
                    }
                }
            }
        }
    }
}

private struct SparkleStarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        path.move(to: CGPoint(x: c.x, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: c.y), control: c)
        path.addQuadCurve(to: CGPoint(x: c.x, y: rect.maxY), control: c)
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: c.y), control: c)
        path.addQuadCurve(to: CGPoint(x: c.x, y: rect.minY), control: c)
        path.closeSubpath()
        return path
    }
}

// MARK: - Cat Paw Progress Bar
// Evidence: iOS 16.0+ GeometryReader progress bar with pawprint.fill rider
public struct CatPawProgressBar: View {
    public let progress: Double
    public let accentColor: Color

    public init(progress: Double, accentColor: Color = SakuraTheme.sakuraDeep) {
        self.progress = min(max(progress, 0), 1)
        self.accentColor = accentColor
    }

    public var body: some View {
        GeometryReader { geo in
            let barHeight: CGFloat = 12
            let pawBadgeSize: CGFloat = 24
            let usableWidth = max(0, geo.size.width - pawBadgeSize)
            let headOffset = usableWidth * CGFloat(progress)
            let fillWidth = max(barHeight, headOffset + pawBadgeSize * 0.5)

            ZStack(alignment: .leading) {
                Capsule(style: .continuous)
                    .fill(SakuraTheme.sakuraBlush.opacity(0.7))
                    .frame(height: barHeight)
                    .overlay(
                        Capsule(style: .continuous)
                            .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1)
                    )

                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [accentColor.opacity(0.82), accentColor],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: min(geo.size.width, fillWidth), height: barHeight)

                ZStack {
                    Circle()
                        .fill(Color(hex: "#FFFDFB"))
                        .shadow(color: accentColor.opacity(0.28), radius: 3, y: 1)
                    Circle()
                        .strokeBorder(accentColor, lineWidth: 2)
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(accentColor)
                }
                .frame(width: pawBadgeSize, height: pawBadgeSize)
                .offset(x: headOffset)
            }
            .frame(height: pawBadgeSize)
            .animation(.spring(response: 0.45, dampingFraction: 0.78), value: progress)
        }
        .frame(height: 24)
    }
}

// MARK: - Wrong Answer Shake Effect
// Evidence: Standard SwiftUI GeometryEffect horizontal shake
public struct ShakeEffect: GeometryEffect {
    public var amount: CGFloat = 9
    public var shakesPerUnit: CGFloat = 3
    public var animatableData: CGFloat

    public init(shakes: CGFloat) {
        self.animatableData = shakes
    }

    public func effectValue(size: CGSize) -> ProjectionTransform {
        let translation = amount * sin(animatableData * .pi * 2 * shakesPerUnit)
        return ProjectionTransform(CGAffineTransform(translationX: translation, y: 0))
    }
}

// MARK: - Warm Bouncy Button Style
// Evidence: iOS 16.0+ tactile spring ButtonStyle
public struct WarmBouncyButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.65), value: configuration.isPressed)
    }
}
