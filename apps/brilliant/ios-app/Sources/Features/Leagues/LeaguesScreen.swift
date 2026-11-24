import SwiftUI

// MARK: - Leagues / Leaderboard Tab
// Port of LeaderboardTabView.swift (0x1002d407c), LeaderboardIntroView.swift, LeaderboardLockedView
public struct LeaderboardTabView: View {
    @EnvironmentObject private var session: SessionStore

    public init() {}

    public var body: some View {
        NavigationStack {
            Group {
                if !session.user.hasUnlockedLeagues {
                    lockedView
                } else if !session.user.welcomeToLeaguesDismissed {
                    introView
                } else {
                    mainLeaderboardView
                }
            }
            .background(BrilliantColors.backgroundSecondary.ignoresSafeArea())
            .navigationTitle("Leagues")
        }
    }

    private var lockedView: some View {
        VStack(spacing: 22) {
            Spacer()
            BrilliantAssetImage("leagues_locked", fallbackSystemName: "shield.lefthalf.filled")
                .frame(maxWidth: 300, maxHeight: 190)

            Text("Unlock Weekly Leagues")
                .font(.brilliant(.bold, size: 26))
                .foregroundColor(BrilliantColors.inkPrimary)

            Text("Complete your next interactive lesson to join \(session.leagueSummary.tier.rawValue) League and compete alongside learners at your pace.")
                .font(.brilliant(.regular, size: 15))
                .foregroundColor(BrilliantColors.inkSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            Button("Start a lesson to unlock") {
                SoundEngine.shared.play(.leaguesUnlockedPartOne)
                session.selectedTabIndex = 0
            }
            .buttonStyle(OffsetButtonStyle())
            .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)

            Spacer()
        }
    }

    private var introView: some View {
        VStack(spacing: 22) {
            Spacer()
            BrilliantAssetImage("leagues_welcome", fallbackSystemName: "trophy.fill")
                .frame(maxWidth: 300, maxHeight: 190)

            Text("Welcome to Leagues!")
                .font(.brilliant(.bold, size: 26))
                .foregroundColor(BrilliantColors.inkPrimary)

            VStack(alignment: .leading, spacing: 10) {
                Label("Earn XP from lessons and practice every week.", systemImage: "bolt.fill")
                Label("Top 5 learners promote to the next league tier.", systemImage: "arrow.up.circle.fill")
                Label("Stay active to hold your spot until Sunday night.", systemImage: "flame.fill")
            }
            .font(.brilliant(.medium, size: 14))
            .foregroundColor(BrilliantColors.inkPrimary)
            .padding(16)
            .cardWithShadow(cornerRadius: 16, shadowOffset: 2)
            .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)

            Button("Enter \(session.leagueSummary.tier.rawValue) League") {
                SoundEngine.shared.play(.leaguesUnlockedComplete)
                HapticClient.shared.play(.lessonSuccess)
                session.user.welcomeToLeaguesDismissed = true
                session.persist()
            }
            .buttonStyle(OffsetButtonStyle())
            .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)

            Spacer()
        }
        .onAppear {
            SoundEngine.shared.play(.welcomeToLeagues)
        }
    }

    private var mainLeaderboardView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // Header card
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(session.leagueSummary.tier.accentColor.color.opacity(0.16))
                            .frame(width: 56, height: 56)
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 26))
                            .foregroundColor(session.leagueSummary.tier.accentColor.color)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(session.leagueSummary.cohortName)
                            .font(.brilliant(.bold, size: 18))
                            .foregroundColor(BrilliantColors.inkPrimary)
                        Text("\(session.leagueSummary.daysRemaining)d \(session.leagueSummary.hoursRemaining)h left · Top \(session.leagueSummary.promotionCutoffRank) advance")
                            .font(.brilliant(.medium, size: 13))
                            .foregroundColor(BrilliantColors.inkSecondary)
                    }
                    Spacer()
                }
                .padding(16)
                .cardWithShadow(cornerRadius: 18, shadowOffset: 3)

                // Standings rows
                VStack(spacing: 8) {
                    ForEach(session.leagueSummary.competitors) { competitor in
                        HStack(spacing: 12) {
                            rankView(rank: competitor.rank)
                                .frame(width: 28)

                            Circle()
                                .fill(competitor.avatarColorScheme.color)
                                .frame(width: 38, height: 38)
                                .overlay(
                                    Text(String(competitor.displayName.prefix(1)).uppercased())
                                        .font(.brilliant(.bold, size: 16))
                                        .foregroundColor(.white)
                                )

                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(competitor.displayName)
                                        .font(.brilliant(.bold, size: 15))
                                        .foregroundColor(BrilliantColors.inkPrimary)
                                    if competitor.isCurrentUser {
                                        Text("YOU")
                                            .font(.brilliant(.bold, size: 10))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Capsule().fill(BrilliantColors.brandBlue))
                                    }
                                }
                                Text("\(competitor.streakDays)d streak")
                                    .font(.brilliant(.regular, size: 12))
                                    .foregroundColor(BrilliantColors.inkSecondary)
                            }

                            Spacer()

                            Text("\(competitor.weeklyXP) XP")
                                .font(.brilliant(.bold, size: 15))
                                .foregroundColor(competitor.isCurrentUser ? BrilliantColors.brandBlue : BrilliantColors.inkPrimary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .cardWithShadow(
                            cornerRadius: 14,
                            borderColor: competitor.isCurrentUser ? BrilliantColors.brandBlue : BrilliantColors.borderSubtle,
                            shadowOffset: 2
                        )
                    }
                }
            }
            .padding(.horizontal, XSMaxMetrics.compactHorizontalPadding)
            .padding(.vertical, 12)
        }
    }

    @ViewBuilder
    private func rankView(rank: Int) -> some View {
        switch rank {
        case 1:
            BrilliantAssetImage("medal_1", fallbackSystemName: "1.circle.fill")
                .frame(width: 24, height: 24)
        case 2:
            BrilliantAssetImage("medal_2", fallbackSystemName: "2.circle.fill")
                .frame(width: 24, height: 24)
        case 3:
            BrilliantAssetImage("medal_3", fallbackSystemName: "3.circle.fill")
                .frame(width: 24, height: 24)
        default:
            Text("\(rank)")
                .font(.brilliant(.bold, size: 14))
                .foregroundColor(BrilliantColors.inkSecondary)
        }
    }
}
