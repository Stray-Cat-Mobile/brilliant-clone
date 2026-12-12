import SwiftUI

// MARK: - Warm 1-Screen Cat & Sakura Welcome View
// Port of LoggedOut.swift (0x10040aeec) & NuxScreenFeature.swift (0x100425aac)
public struct LoggedOutView: View {
    @EnvironmentObject private var session: SessionStore
    @State private var nickname: String = ""

    public init() {}

    public var body: some View {
        ZStack {
            SakuraTheme.creamBackground.ignoresSafeArea()
            SakuraPetalsBackgroundView(petalCount: 14, opacity: 0.45)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer(minLength: 24)

                AnimatedCatMascotView(mood: .happy, size: 120, showSakuraFlower: true)

                VStack(spacing: 8) {
                    Text("Sakura Neko Brain")
                        .font(.brilliant(.bold, size: 30))
                        .foregroundColor(SakuraTheme.sakuraDeep)

                    Text("Luyện trí não vui vẻ mỗi ngày cùng\nToán · Vật lý · Hoá học · Sinh học")
                        .font(.brilliant(.medium, size: 16))
                        .foregroundColor(SakuraTheme.catCocoa.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Tên gọi thân mật của bạn")
                        .font(.brilliant(.bold, size: 14))
                        .foregroundColor(SakuraTheme.catCocoa)

                    TextField("Mèo Con", text: $nickname)
                        .font(.brilliant(.medium, size: 16))
                        .foregroundColor(SakuraTheme.catCocoa)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.white.opacity(0.95))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
                        )
                }
                .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
                .padding(.top, 8)

                Spacer()

                Button {
                    SoundEngine.shared.play(.streakCelebration)
                    HapticClient.shared.play(.lessonSuccess)
                    let trimmed = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
                    let finalName = trimmed.isEmpty ? "Mèo Con" : trimmed
                    session.completeOnboarding(
                        with: NuxUserChoices(),
                        firstName: finalName,
                        email: "",
                        isProvisional: false
                    )
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "pawprint.fill")
                        Text("Bắt đầu luyện trí não")
                    }
                    .font(.brilliant(.bold, size: 17))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [SakuraTheme.sakuraDeep, SakuraTheme.sakuraPink],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                    .shadow(color: SakuraTheme.sakuraDeep.opacity(0.28), radius: 8, y: 4)
                }
                .buttonStyle(WarmBouncyButtonStyle())
                .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
                .padding(.bottom, 28)
            }
        }
    }
}
