import SwiftUI

// MARK: - Cat Profile & Cozy Settings ("Hồ sơ mèo")
// Port of MoreTabView.swift (0x100398058 "Settings") & AccountSettingsScreen.swift
public struct MoreTabView: View {
    @EnvironmentObject private var session: SessionStore
    @State private var isEditingName: Bool = false
    @State private var draftName: String = ""
    @State private var showResetConfirm: Bool = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ZStack {
                SakuraTheme.creamBackground.ignoresSafeArea()
                SakuraPetalsBackgroundView(petalCount: 8, opacity: 0.25)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        catProfileCard
                        subjectPerformanceCard
                        cozySettingsCard
                        resetProgressCard
                        footerNote
                    }
                    .padding(.horizontal, XSMaxMetrics.compactHorizontalPadding)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Hồ sơ mèo")
            .alert("Đặt lại dữ liệu luyện tập?", isPresented: $showResetConfirm) {
                Button("Đặt lại", role: .destructive) {
                    SoundEngine.shared.play(.missedScore)
                    HapticClient.shared.play(.lessonError)
                    session.resetAllProgress()
                }
                Button("Huỷ", role: .cancel) {}
            } message: {
                Text("Điểm XP, chuỗi ngày, combo cao nhất và thống kê 4 môn Toán, Lý, Hoá, Sinh sẽ trở về ban đầu.")
            }
        }
    }

    private var catProfileCard: some View {
        VStack(spacing: 16) {
            HStack(spacing: 14) {
                AnimatedCatMascotView(mood: .happy, size: 84, showSakuraFlower: true)

                VStack(alignment: .leading, spacing: 6) {
                    if isEditingName {
                        VStack(alignment: .leading, spacing: 8) {
                            TextField("Tên của bạn", text: $draftName)
                                .font(.brilliant(.bold, size: 17))
                                .foregroundColor(SakuraTheme.catCocoa)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(SakuraTheme.creamBackground)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(SakuraTheme.sakuraPink, lineWidth: 1.5)
                                )

                            HStack(spacing: 8) {
                                Button("Lưu") {
                                    saveLearnerName()
                                }
                                .font(.brilliant(.bold, size: 13))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(SakuraTheme.sakuraDeep))
                                .buttonStyle(WarmBouncyButtonStyle())

                                Button("Huỷ") {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        isEditingName = false
                                    }
                                }
                                .font(.brilliant(.medium, size: 13))
                                .foregroundColor(BrilliantColors.inkSecondary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                            }
                        }
                    } else {
                        HStack(spacing: 8) {
                            Text(session.user.displayName)
                                .font(.brilliant(.bold, size: 21))
                                .foregroundColor(SakuraTheme.catCocoa)
                                .lineLimit(1)

                            Button {
                                SoundEngine.shared.play(.lightweightChoice)
                                HapticClient.shared.play(.systemImpactLight)
                                draftName = session.user.displayName
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    isEditingName = true
                                }
                            } label: {
                                Image(systemName: "pencil.circle.fill")
                                    .font(.system(size: 19))
                                    .foregroundColor(SakuraTheme.sakuraDeep)
                            }
                            .buttonStyle(WarmBouncyButtonStyle())
                        }

                        Text("Bạn đồng hành cùng Mèo Sakura")
                            .font(.brilliant(.regular, size: 13))
                            .foregroundColor(BrilliantColors.inkSecondary)
                    }
                }

                Spacer(minLength: 0)
            }

            HStack(spacing: 10) {
                profileStatPill(
                    title: "Tổng XP",
                    value: "\(session.user.totalXP)",
                    icon: "sparkles",
                    color: SakuraTheme.sakuraDeep
                )
                profileStatPill(
                    title: "Chuỗi ngày",
                    value: "\(session.streakStats.currentStreakLength) ngày",
                    icon: "flame.fill",
                    color: SakuraTheme.amberChemistry
                )
                profileStatPill(
                    title: "Combo đỉnh",
                    value: "x\(session.bestCombo)",
                    icon: "bolt.fill",
                    color: SakuraTheme.catCaramel
                )
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white.opacity(0.96))
                .shadow(color: SakuraTheme.catCocoa.opacity(0.06), radius: 10, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
        )
    }

    private func profileStatPill(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(color)
                Text(value)
                    .font(.brilliant(.bold, size: 16))
                    .foregroundColor(SakuraTheme.catCocoa)
            }
            Text(title)
                .font(.brilliant(.medium, size: 11))
                .foregroundColor(BrilliantColors.inkSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(SakuraTheme.sakuraBlush.opacity(0.55))
        )
    }

    private var subjectPerformanceCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Thành tích 4 môn tự nhiên")
                    .font(.brilliant(.bold, size: 17))
                    .foregroundColor(SakuraTheme.catCocoa)
                Spacer()
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 14))
                    .foregroundColor(SakuraTheme.sakuraPink)
            }

            VStack(spacing: 12) {
                ForEach(NaturalScienceSubject.allCases) { subject in
                    subjectStatRow(for: subject)
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white.opacity(0.96))
                .shadow(color: SakuraTheme.catCocoa.opacity(0.06), radius: 10, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
        )
    }

    private func subjectStatRow(for subject: NaturalScienceSubject) -> some View {
        let stats = statsForSubject(subject)
        let color = accentColor(for: subject)
        let accuracyRatio = stats.totalAnswered > 0 ? Double(stats.accuracyPercent) / 100.0 : 0.0

        return VStack(spacing: 7) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(color.opacity(0.14))
                        .frame(width: 34, height: 34)
                    Image(systemName: subject.systemIcon)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(subject.title)
                        .font(.brilliant(.bold, size: 15))
                        .foregroundColor(SakuraTheme.catCocoa)
                    Text(stats.totalAnswered > 0
                         ? "Đúng \(stats.correctCount)/\(stats.totalAnswered) câu"
                         : "Chưa có câu luyện nào")
                        .font(.brilliant(.regular, size: 12))
                        .foregroundColor(BrilliantColors.inkSecondary)
                }

                Spacer()

                Text(stats.totalAnswered > 0 ? "\(stats.accuracyPercent)%" : "--")
                    .font(.brilliant(.bold, size: 15))
                    .foregroundColor(stats.totalAnswered > 0 ? color : BrilliantColors.inkSecondary)
            }

            CatPawProgressBar(progress: accuracyRatio, accentColor: color)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(SakuraTheme.creamBackground.opacity(0.85))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(SakuraTheme.warmBorder.opacity(0.7), lineWidth: 1)
        )
    }

    private var cozySettingsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Cài đặt nhẹ nhàng")
                .font(.brilliant(.bold, size: 17))
                .foregroundColor(SakuraTheme.catCocoa)

            Toggle(isOn: Binding(
                get: { session.user.enableSoundEffects },
                set: { session.toggleSoundEffects($0) }
            )) {
                HStack(spacing: 12) {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.system(size: 16))
                        .foregroundColor(SakuraTheme.sakuraDeep)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(SakuraTheme.sakuraBlush))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Âm thanh")
                            .font(.brilliant(.bold, size: 15))
                            .foregroundColor(SakuraTheme.catCocoa)
                        Text("Hiệu ứng âm thanh vui tai khi trả lời")
                            .font(.brilliant(.regular, size: 12))
                            .foregroundColor(BrilliantColors.inkSecondary)
                    }
                }
            }
            .tint(SakuraTheme.sakuraDeep)

            Divider()
                .overlay(SakuraTheme.warmBorder)

            Toggle(isOn: Binding(
                get: { session.user.enableHaptics },
                set: { session.toggleHaptics($0) }
            )) {
                HStack(spacing: 12) {
                    Image(systemName: "iphone.radiowaves.left.and.right")
                        .font(.system(size: 16))
                        .foregroundColor(SakuraTheme.catCaramel)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(SakuraTheme.catCaramel.opacity(0.15)))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Rung phản hồi")
                            .font(.brilliant(.bold, size: 15))
                            .foregroundColor(SakuraTheme.catCocoa)
                        Text("Cảm giác chạm nhẹ khi chọn đáp án")
                            .font(.brilliant(.regular, size: 12))
                            .foregroundColor(BrilliantColors.inkSecondary)
                    }
                }
            }
            .tint(SakuraTheme.sakuraDeep)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white.opacity(0.96))
                .shadow(color: SakuraTheme.catCocoa.opacity(0.06), radius: 10, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(SakuraTheme.warmBorder, lineWidth: 1.5)
        )
    }

    private var resetProgressCard: some View {
        Button {
            SoundEngine.shared.play(.lightweightChoice)
            HapticClient.shared.play(.systemImpactLight)
            showResetConfirm = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "arrow.counterclockwise.circle.fill")
                    .font(.system(size: 19))
                Text("Đặt lại dữ liệu luyện tập")
                    .font(.brilliant(.bold, size: 15))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .opacity(0.6)
            }
            .foregroundColor(BrilliantColors.brandRed)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.96))
                    .shadow(color: SakuraTheme.catCocoa.opacity(0.04), radius: 6, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(BrilliantColors.brandRed.opacity(0.28), lineWidth: 1.5)
            )
        }
        .buttonStyle(WarmBouncyButtonStyle())
    }

    private var footerNote: some View {
        Text("Sakura Neko Brain · Luyện Toán, Lý, Hoá, Sinh nhẹ nhàng mỗi ngày")
            .font(.brilliant(.regular, size: 12))
            .foregroundColor(BrilliantColors.inkSecondary)
            .multilineTextAlignment(.center)
            .padding(.top, 4)
    }

    private func statsForSubject(_ subject: NaturalScienceSubject) -> SubjectPracticeStats {
        if let stats = session.subjectStats[subject.rawValue] {
            return stats
        }
        if let stats = session.subjectStats[subject.id] {
            return stats
        }
        return SubjectPracticeStats(correctCount: 0, totalAnswered: 0)
    }

    private func accentColor(for subject: NaturalScienceSubject) -> Color {
        switch subject {
        case .math: return SakuraTheme.roseMath
        case .physics: return SakuraTheme.skyPhysics
        case .chemistry: return SakuraTheme.amberChemistry
        case .biology: return SakuraTheme.matchaSage
        }
    }

    private func saveLearnerName() {
        let trimmed = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        SoundEngine.shared.play(.gainScoreSmall)
        HapticClient.shared.play(.genericButtonTapped)
        session.updateLearnerName(trimmed)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            isEditingName = false
        }
    }
}
