import SwiftUI
import UIKit

// MARK: - Settings ("More") Tab & Sub-Screens
// Port of MoreTabView.swift (0x100398058 "Settings"), AccountSettingsScreen.swift, NotificationsScreen.swift, PremiumAccountScreen.swift, LegalScreen.swift
public struct MoreTabView: View {
    @EnvironmentObject private var session: SessionStore
    @State private var webDestination: WebSheetDestination?
    @State private var showServerPicker = false

    public init() {}

    public var body: some View {
        NavigationStack {
            List {
                // Profile Section
                Section {
                    HStack(spacing: 14) {
                        Circle()
                            .fill(session.user.avatarColorScheme.color)
                            .frame(width: 52, height: 52)
                            .overlay(
                                Text(session.user.initials)
                                    .font(.brilliant(.bold, size: 20))
                                    .foregroundColor(.white)
                            )

                        VStack(alignment: .leading, spacing: 3) {
                            Text(session.user.displayName)
                                .font(.brilliant(.bold, size: 18))
                                .foregroundColor(BrilliantColors.inkPrimary)
                            Text(session.user.email)
                                .font(.brilliant(.regular, size: 13))
                                .foregroundColor(BrilliantColors.inkSecondary)
                            Text("\(session.user.totalXP) Total XP · \(session.streakStats.currentStreakLength)d Streak")
                                .font(.brilliant(.medium, size: 12))
                                .foregroundColor(BrilliantColors.brandGreen)
                        }
                    }
                    .padding(.vertical, 6)
                }

                // Subscription Section
                Section("Subscription") {
                    NavigationLink {
                        PremiumAccountScreen()
                    } label: {
                        HStack(spacing: 12) {
                            BrilliantAssetImage("settings_premium", fallbackSystemName: "crown.fill")
                                .frame(width: 24, height: 24)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Brilliant Premium")
                                    .font(.brilliant(.bold, size: 15))
                                Text(session.user.isPremium ? "Active Membership" : "Free Plan · Upgrade anytime")
                                    .font(.brilliant(.regular, size: 12))
                                    .foregroundColor(BrilliantColors.inkSecondary)
                            }
                        }
                    }
                }

                // Account & Preferences
                Section("Account & Audio") {
                    NavigationLink {
                        AccountSettingsScreen()
                    } label: {
                        Label {
                            Text("Account settings")
                        } icon: {
                            BrilliantAssetImage("settings_person", fallbackSystemName: "person.circle")
                                .frame(width: 22, height: 22)
                        }
                    }

                    NavigationLink {
                        NotificationsScreen()
                    } label: {
                        Label {
                            Text("Notifications")
                        } icon: {
                            BrilliantAssetImage("settings_bell", fallbackSystemName: "bell")
                                .frame(width: 22, height: 22)
                        }
                    }

                    Toggle(isOn: Binding(
                        get: { session.user.enableSoundEffects },
                        set: { session.toggleSoundEffects($0) }
                    )) {
                        Label {
                            Text("Sound effects")
                        } icon: {
                            BrilliantAssetImage("settings_speaker", fallbackSystemName: "speaker.wave.2")
                                .frame(width: 22, height: 22)
                        }
                    }

                    Toggle(isOn: Binding(
                        get: { session.user.enableHaptics },
                        set: { session.toggleHaptics($0) }
                    )) {
                        Label {
                            Text("Haptic feedback")
                        } icon: {
                            BrilliantAssetImage("settings_haptics", fallbackSystemName: "iphone.radiowaves.left.and.right")
                                .frame(width: 22, height: 22)
                        }
                    }
                }

                // Support & Legal
                Section("Support & Legal") {
                    Button {
                        if let url = URL(string: "https://help.brilliant.org") {
                            webDestination = WebSheetDestination(url: url, title: "Brilliant Help")
                        }
                    } label: {
                        Label {
                            Text("Help & FAQ")
                                .foregroundColor(BrilliantColors.inkPrimary)
                        } icon: {
                            BrilliantAssetImage("settings_life", fallbackSystemName: "lifepreserver")
                                .frame(width: 22, height: 22)
                        }
                    }

                    NavigationLink {
                        LegalScreen()
                    } label: {
                        Label {
                            Text("Legal")
                        } icon: {
                            BrilliantAssetImage("settings_flag", fallbackSystemName: "doc.text")
                                .frame(width: 22, height: 22)
                        }
                    }

                    Button {
                        showServerPicker = true
                    } label: {
                        Label {
                            Text("Server Environment")
                                .foregroundColor(BrilliantColors.inkPrimary)
                        } icon: {
                            BrilliantAssetImage("settings_hammer", fallbackSystemName: "hammer")
                                .frame(width: 22, height: 22)
                        }
                    }
                }

                // Sign Out
                Section {
                    Button(role: .destructive) {
                        session.logOut()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Log out")
                                .font(.brilliant(.bold, size: 16))
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(item: $webDestination) { dest in
                WebViewSheet(destination: dest)
            }
            .sheet(isPresented: $showServerPicker) {
                ServerPickerView()
            }
        }
    }
}

public struct PremiumAccountScreen: View {
    @EnvironmentObject private var session: SessionStore

    public var body: some View {
        VStack(spacing: 20) {
            Spacer()
            BrilliantAssetImage("Paywall202412_Key", fallbackSystemName: "crown.fill")
                .frame(height: 140)
            Text(session.user.isPremium ? "Brilliant Premium Active" : "Free Learner Plan")
                .font(.brilliant(.bold, size: 24))
            Text(session.user.isPremium
                 ? "You have unlimited access to all courses and offline packs."
                 : "Upgrade to unlock every interactive course, practice drill, and offline download.")
            .font(.brilliant(.regular, size: 15))
            .foregroundColor(BrilliantColors.inkSecondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 28)

            if !session.user.isPremium {
                Button("View Premium Plans") {
                    session.shouldPresentPaywallSheet = true
                }
                .buttonStyle(OffsetButtonStyle())
                .padding(.horizontal, XSMaxMetrics.standardHorizontalPadding)
            }
            Spacer()
        }
        .navigationTitle("Subscription")
        .navigationBarTitleDisplayMode(.inline)
    }
}

public struct AccountSettingsScreen: View {
    @EnvironmentObject private var session: SessionStore
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var showExportAlert = false
    @State private var showDeactivateConfirm = false

    public var body: some View {
        Form {
            Section("Name") {
                TextField("First name", text: $firstName)
                TextField("Last name", text: $lastName)
                Button("Save Name") {
                    session.user.firstName = firstName
                    session.user.lastName = lastName
                    session.persist()
                    session.showToast("Updated profile name")
                }
            }

            Section("Email") {
                HStack {
                    Text("Primary Email")
                    Spacer()
                    Text(session.user.email)
                        .foregroundColor(BrilliantColors.inkSecondary)
                }
            }

            Section("Account Data") {
                Button("Export my learning data") {
                    showExportAlert = true
                }
                Button("Deactivate account", role: .destructive) {
                    showDeactivateConfirm = true
                }
            }
        }
        .navigationTitle("Account Settings")
        .onAppear {
            firstName = session.user.firstName
            lastName = session.user.lastName
        }
        .alert("Export Requested", isPresented: $showExportAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("When connected to your Brilliant account, an archive link will be sent to \(session.user.email).")
        }
        .alert("Deactivate account?", isPresented: $showDeactivateConfirm) {
            Button("Log out instead", role: .destructive) { session.logOut() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Permanent account deletion is confirmed on brilliant.org/account/settings/deactivate.")
        }
    }
}

public struct NotificationsScreen: View {
    @EnvironmentObject private var session: SessionStore

    public var body: some View {
        Form {
            Section("Streaks") {
                Toggle("Daily streak reminders", isOn: $session.notificationPreferences.streakReminderEnabled)
                Toggle("Streak alerts (warnings before expiration)", isOn: $session.notificationPreferences.streakAlertEnabled)
            }
            Section("Leagues") {
                Toggle("League updates", isOn: $session.notificationPreferences.leaguesUpdatesEnabled)
                Toggle("League alerts (closing / demotion risk)", isOn: $session.notificationPreferences.leaguesAlertsEnabled)
            }
            Section("Courses & Digest") {
                Toggle("Weekly learning updates", isOn: $session.notificationPreferences.weeklyUpdatesEnabled)
            }
        }
        .navigationTitle("Notifications")
        .onChange(of: session.notificationPreferences) { _ in
            session.persist()
        }
    }
}

public struct LegalScreen: View {
    @State private var webDestination: WebSheetDestination?

    public var body: some View {
        List {
            Button("Terms of Use") {
                if let url = URL(string: "https://brilliant.org/terms-of-use/") {
                    webDestination = WebSheetDestination(url: url, title: "Terms of Use")
                }
            }
            Button("Privacy Policy") {
                if let url = URL(string: "https://brilliant.org/privacy_policy/") {
                    webDestination = WebSheetDestination(url: url, title: "Privacy Policy")
                }
            }
            Section("App Version") {
                let shortVer = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "8.32.2"
                let buildVer = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "3753"
                Text("Brilliant \(shortVer) (Build \(buildVer)) · iOS 16.1.1 Rebuild")
                    .font(.brilliant(.regular, size: 13))
                    .foregroundColor(BrilliantColors.inkSecondary)
            }
        }
        .navigationTitle("Legal")
        .sheet(item: $webDestination) { dest in
            WebViewSheet(destination: dest)
        }
    }
}

public struct ForceUpgradeView: View {
    public var body: some View {
        VStack(spacing: 20) {
            BrilliantAssetImage("ForceUpgradeViewImage", fallbackSystemName: "arrow.down.app.fill")
                .frame(height: 170)
            Text(NSLocalizedString("alertUpdateAppTitle", comment: "Time to Update"))
                .font(.brilliant(.bold, size: 24))
            Text(NSLocalizedString("alertUpdateAppMsg", comment: "Too old"))
                .font(.brilliant(.regular, size: 15))
                .foregroundColor(BrilliantColors.inkSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
        }
    }
}

public struct MaintenanceView: View {
    public var body: some View {
        VStack(spacing: 20) {
            BrilliantAssetImage("MaintenanceImage", fallbackSystemName: "wrench.and.screwdriver.fill")
                .frame(height: 180)
            Text("We’ll be right back")
                .font(.brilliant(.bold, size: 24))
            Text("Brilliant is undergoing brief maintenance. Try again in a few moments.")
                .font(.brilliant(.regular, size: 15))
                .foregroundColor(BrilliantColors.inkSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
        }
    }
}
