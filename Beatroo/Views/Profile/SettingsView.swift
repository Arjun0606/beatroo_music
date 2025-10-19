//
//  SettingsView.swift
//  Beatroo
//
//  Settings and preferences
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SettingsViewModel()
    @State private var showDeleteConfirmation = false
    @State private var showExportSheet = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.black, Color(red: 0.1, green: 0.05, blue: 0.15)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Music Services
                        settingsSection(title: "Music Services", icon: "music.note") {
                            musicServicesSettings
                        }
                        
                        // Notifications
                        settingsSection(title: "Notifications", icon: "bell.fill") {
                            notificationSettings
                        }
                        
                        // Privacy
                        settingsSection(title: "Privacy", icon: "lock.fill") {
                            privacySettings
                        }
                        
                        // Account
                        settingsSection(title: "Account", icon: "person.fill") {
                            accountSettings
                        }
                        
                        // About
                        settingsSection(title: "About", icon: "info.circle") {
                            aboutSettings
                        }
                        
                        // Danger Zone
                        settingsSection(title: "Danger Zone", icon: "exclamationmark.triangle.fill") {
                            dangerZoneSettings
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.purple)
                }
            }
        }
        .alert("Delete Account", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                Task { await viewModel.deleteAccount() }
            }
        } message: {
            Text("Are you sure you want to delete your account? This action cannot be undone.")
        }
        .sheet(isPresented: $showExportSheet) {
            ExportDataView()
        }
    }
    
    // MARK: - Music Services
    private var musicServicesSettings: some View {
        VStack(spacing: 0) {
            settingRow(
                icon: "music.note.circle.fill",
                iconColor: .green,
                title: "Spotify",
                subtitle: viewModel.user?.hasSpotifyConnected == true ? "Connected" : "Not connected"
            ) {
                if viewModel.user?.hasSpotifyConnected == true {
                    Button("Disconnect") {
                        Task { await viewModel.disconnectSpotify() }
                    }
                    .foregroundColor(.red)
                } else {
                    Button("Connect") {
                        Task { await viewModel.connectSpotify() }
                    }
                    .foregroundColor(.green)
                }
            }
            
            Divider().background(Color.gray.opacity(0.3)).padding(.leading, 50)
            
            settingRow(
                icon: "music.note.circle.fill",
                iconColor: .pink,
                title: "Apple Music",
                subtitle: viewModel.user?.hasAppleMusicConnected == true ? "Connected" : "Not connected"
            ) {
                if viewModel.user?.hasAppleMusicConnected == true {
                    Button("Disconnect") {
                        Task { await viewModel.disconnectAppleMusic() }
                    }
                    .foregroundColor(.red)
                } else {
                    Button("Connect") {
                        Task { await viewModel.connectAppleMusic() }
                    }
                    .foregroundColor(.pink)
                }
            }
        }
    }
    
    // MARK: - Notifications
    private var notificationSettings: some View {
        VStack(spacing: 0) {
            settingToggle(
                icon: "bell.badge.fill",
                iconColor: .orange,
                title: "Push Notifications",
                subtitle: "Receive notifications about activity",
                isOn: $viewModel.notificationsEnabled
            )
            
            Divider().background(Color.gray.opacity(0.3)).padding(.leading, 50)
            
            settingToggle(
                icon: "clock.fill",
                iconColor: .blue,
                title: "Daily Reminders",
                subtitle: "Remind me to rate my music",
                isOn: $viewModel.dailyRemindersEnabled
            )
            
            Divider().background(Color.gray.opacity(0.3)).padding(.leading, 50)
            
            settingToggle(
                icon: "flame.fill",
                iconColor: .red,
                title: "Streak Reminders",
                subtitle: "Notify when streak is at risk",
                isOn: $viewModel.streakRemindersEnabled
            )
            
            Divider().background(Color.gray.opacity(0.3)).padding(.leading, 50)
            
            settingToggle(
                icon: "heart.fill",
                iconColor: .purple,
                title: "Social Notifications",
                subtitle: "New followers and reactions",
                isOn: $viewModel.socialNotificationsEnabled
            )
        }
    }
    
    // MARK: - Privacy
    private var privacySettings: some View {
        VStack(spacing: 0) {
            settingToggle(
                icon: "eye.slash.fill",
                iconColor: .purple,
                title: "Ghost Mode",
                subtitle: viewModel.user?.isPro == true ? "Hide listening activity" : "Pro feature",
                isOn: $viewModel.ghostModeEnabled
            )
            .disabled(viewModel.user?.isPro != true)
            
            Divider().background(Color.gray.opacity(0.3)).padding(.leading, 50)
            
            settingToggle(
                icon: "lock.circle.fill",
                iconColor: .indigo,
                title: "Private Profile",
                subtitle: "Only followers can see your activity",
                isOn: $viewModel.privateProfileEnabled
            )
        }
    }
    
    // MARK: - Account
    private var accountSettings: some View {
        VStack(spacing: 0) {
            settingButton(
                icon: "person.crop.circle",
                iconColor: .blue,
                title: "Edit Profile",
                subtitle: "Update your display name and bio"
            ) {
                // Navigate to edit profile
            }
            
            Divider().background(Color.gray.opacity(0.3)).padding(.leading, 50)
            
            settingButton(
                icon: "crown.fill",
                iconColor: .yellow,
                title: viewModel.user?.isPro == true ? "Manage Pro" : "Upgrade to Pro",
                subtitle: viewModel.user?.isPro == true ? "View subscription details" : "Unlock all features"
            ) {
                // Show subscription management
            }
            
            Divider().background(Color.gray.opacity(0.3)).padding(.leading, 50)
            
            settingButton(
                icon: "arrow.down.circle.fill",
                iconColor: .green,
                title: "Export Data",
                subtitle: "Download your listening history"
            ) {
                showExportSheet = true
            }
        }
    }
    
    // MARK: - About
    private var aboutSettings: some View {
        VStack(spacing: 0) {
            settingButton(
                icon: "doc.text.fill",
                iconColor: .blue,
                title: "Privacy Policy",
                subtitle: "How we handle your data"
            ) {
                // Open privacy policy
            }
            
            Divider().background(Color.gray.opacity(0.3)).padding(.leading, 50)
            
            settingButton(
                icon: "doc.plaintext.fill",
                iconColor: .blue,
                title: "Terms of Service",
                subtitle: "Our terms and conditions"
            ) {
                // Open terms of service
            }
            
            Divider().background(Color.gray.opacity(0.3)).padding(.leading, 50)
            
            settingRow(
                icon: "info.circle.fill",
                iconColor: .gray,
                title: "Version",
                subtitle: "1.0.0"
            ) {
                EmptyView()
            }
        }
    }
    
    // MARK: - Danger Zone
    private var dangerZoneSettings: some View {
        VStack(spacing: 0) {
            settingButton(
                icon: "trash.fill",
                iconColor: .red,
                title: "Delete Account",
                subtitle: "Permanently delete your account"
            ) {
                showDeleteConfirmation = true
            }
        }
    }
    
    // MARK: - Helper Views
    private func settingsSection<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(.purple)
                    .font(.caption)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            .padding(.horizontal)
            
            VStack(spacing: 0) {
                content()
            }
            .background(Color.white.opacity(0.05))
            .cornerRadius(16)
        }
    }
    
    private func settingRow<Content: View>(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String,
        @ViewBuilder trailing: () -> Content
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(iconColor)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            trailing()
        }
        .padding()
    }
    
    private func settingButton(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            settingRow(icon: icon, iconColor: iconColor, title: title, subtitle: subtitle) {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }
    
    private func settingToggle(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String,
        isOn: Binding<Bool>
    ) -> some View {
        settingRow(icon: icon, iconColor: iconColor, title: title, subtitle: subtitle) {
            Toggle("", isOn: isOn)
                .labelsHidden()
        }
    }
}

// MARK: - Settings ViewModel
@MainActor
class SettingsViewModel: ObservableObject {
    @Published var user: User?
    @Published var notificationsEnabled = true
    @Published var dailyRemindersEnabled = true
    @Published var streakRemindersEnabled = true
    @Published var socialNotificationsEnabled = true
    @Published var ghostModeEnabled = false
    @Published var privateProfileEnabled = false
    
    init() {
        self.user = UserManager.shared.currentUser
        loadSettings()
    }
    
    private func loadSettings() {
        guard let user = user else { return }
        notificationsEnabled = user.allowPushNotifications
        privateProfileEnabled = user.isPrivate
        ghostModeEnabled = user.isPrivate && user.isPro
    }
    
    func connectSpotify() async {
        // This would trigger Spotify OAuth flow
        // For now, just a placeholder
        print("Connect Spotify")
    }
    
    func disconnectSpotify() async {
        do {
            try await UserManager.shared.disconnectSpotify()
            user = UserManager.shared.currentUser
        } catch {
            print("Error disconnecting Spotify: \(error)")
        }
    }
    
    func connectAppleMusic() async {
        // This would trigger Apple Music authorization
        print("Connect Apple Music")
    }
    
    func disconnectAppleMusic() async {
        do {
            try await UserManager.shared.disconnectAppleMusic()
            user = UserManager.shared.currentUser
        } catch {
            print("Error disconnecting Apple Music: \(error)")
        }
    }
    
    func deleteAccount() async {
        // This would delete the user's account
        // Implementation would involve:
        // 1. Delete all user data from Firestore
        // 2. Delete Firebase Auth account
        // 3. Sign out
        print("Delete account")
    }
}

// MARK: - Export Data View
struct ExportDataView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isExporting = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 24) {
                    Image(systemName: "arrow.down.doc.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.green)
                    
                    Text("Export Your Data")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Download your complete listening history, ratings, and stats")
                        .font(.body)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    VStack(spacing: 12) {
                        exportButton(title: "Export as CSV", format: "CSV", icon: "doc.text") {
                            exportData(format: .csv)
                        }
                        
                        exportButton(title: "Export as JSON", format: "JSON", icon: "curlybraces") {
                            exportData(format: .json)
                        }
                    }
                    .padding(.top)
                    
                    if isExporting {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(1.2)
                            .padding(.top)
                    }
                }
                .padding()
            }
            .navigationTitle("Export Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func exportButton(title: String, format: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                Text(title)
                    .fontWeight(.semibold)
                Spacer()
                Text(format)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .foregroundColor(.white)
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    private func exportData(format: ExportFormat) {
        isExporting = true
        
        Task {
            // Fetch all user data
            // Convert to specified format
            // Save to file and share
            
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            
            await MainActor.run {
                isExporting = false
                // Show share sheet
            }
        }
    }
    
    enum ExportFormat {
        case csv
        case json
    }
}

#Preview {
    SettingsView()
        .preferredColorScheme(.dark)
}

