//
//  MyView.swift
//  PlotPlayer
//
//  我的：参考微信读书，头像/用户名/专注段位、专注时长、大目标完成数与专注成就；排行榜显示正在开发中
//

import SwiftUI

struct MyView: View {
    @Environment(\.authManager) private var authManager
    @Environment(\.storyStore) private var store
    @Environment(\.userProfileStore) private var userProfileStore
    @State private var showSettings = false
    @State private var showEditProfile = false
    @State private var profileNickname = ""
    @State private var profileAvatar = ""

    private var nicknameKey: String {
        guard let uid = authManager.currentUserId else { return "plot_player_nickname" }
        return "plot_nickname_\(uid)"
    }

    private var avatarKey: String {
        guard let uid = authManager.currentUserId else { return "plot_player_avatar" }
        return "plot_avatar_\(uid)"
    }

    private var defaultNickname: String {
        authManager.currentEmail?.split(separator: "@").first.map(String.init) ?? "用户"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    profileHeader
                    statsRow
                    focusAchievementSection
                    leaderboardSection
                }
                .padding()
                .padding(.bottom, 32)
            }
            .background(AppTheme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 32) }
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 16) {
                        Button("编辑资料") {
                            showEditProfile = true
                        }
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.primaryText)
                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "gearshape")
                                .foregroundStyle(AppTheme.primaryText)
                        }
                    }
                }
            }
            .navigationDestination(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showEditProfile) {
                EditProfileView(nickname: $profileNickname, avatar: $profileAvatar)
            }
            .onAppear { loadProfileForCurrentUser() }
            .onChange(of: authManager.currentUserId) { _, _ in loadProfileForCurrentUser() }
            .onChange(of: profileNickname) { _, n in saveNickname(n) }
            .onChange(of: profileAvatar) { _, a in saveAvatar(a) }
        }
    }

    private func loadProfileForCurrentUser() {
        guard authManager.currentUserId != nil else {
            profileNickname = defaultNickname
            profileAvatar = ""
            return
        }
        profileNickname = UserDefaults.standard.string(forKey: nicknameKey) ?? defaultNickname
        profileAvatar = UserDefaults.standard.string(forKey: avatarKey) ?? ""
    }

    private func saveNickname(_ value: String) {
        guard authManager.currentUserId != nil else { return }
        UserDefaults.standard.set(value.isEmpty ? nil : value, forKey: nicknameKey)
    }

    private func saveAvatar(_ value: String) {
        guard authManager.currentUserId != nil else { return }
        UserDefaults.standard.set(value.isEmpty ? nil : value, forKey: avatarKey)
    }

    /// 用户信息：头像、用户名、专注段位等级等（参考微信读书）
    private var profileHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppTheme.secondaryBackground)
                    .frame(width: 72, height: 72)
                if !profileAvatar.isEmpty {
                    Text(profileAvatar)
                        .font(.title)
                } else {
                    Text(String(profileNickname.prefix(1)))
                        .font(.title.bold())
                        .foregroundStyle(AppTheme.primaryText)
                }
            }
            Text(profileNickname)
                .font(.title3.bold())
                .foregroundStyle(AppTheme.primaryText)
            HStack(spacing: 8) {
                Text(focusRankLabel)
                    .font(.caption)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(AppTheme.badgeMain)
                    .foregroundStyle(AppTheme.primaryText)
                    .clipShape(Capsule())
                if let title = userProfileStore.title {
                    Text(title)
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(AppTheme.badgeDaily)
                        .foregroundStyle(AppTheme.secondaryText)
                        .clipShape(Capsule())
                }
            }
            if !userMotto.isEmpty {
                Text(userMotto)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private var focusRankLabel: String {
        switch userProfileStore.level {
        case 1: return "初阶"
        case 2: return "进阶"
        case 3: return "王者段位"
        default: return "Lv.\(userProfileStore.level)"
        }
    }

    private var userMotto: String { "觉醒第 \(userProfileStore.streakDays) 天" }

    /// 三项数据：专注时长、大目标完成数量、关注我（保留结构可扩展）
    private var statsRow: some View {
        HStack(spacing: 0) {
            statCell(value: focusDurationText, label: "专注时长")
            Rectangle()
                .fill(AppTheme.border)
                .frame(width: 1, height: 36)
            statCell(value: "\(completedGoalsCount)个", label: "大目标完成")
            Rectangle()
                .fill(AppTheme.border)
                .frame(width: 1, height: 36)
            statCell(value: "\(studyBuddyCount)人", label: "学习搭子数量")
        }
        .padding(.vertical, 16)
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private var focusDurationText: String {
        let total = totalFocusMinutes
        let h = total / 60
        let m = total % 60
        return m > 0 ? "\(h)时\(m)分" : "\(h)时"
    }

    private var totalFocusMinutes: Int {
        userProfileStore.totalFocusMinutes
    }

    private var completedGoalsCount: Int {
        store.savedGoals.filter { g in
            g.state.tasks.allSatisfy { $0.status == .completed }
        }.count
    }

    private var studyBuddyCount: Int { 0 }

    private func statCell(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.primaryText)
            Text(label)
                .font(.caption2)
                .foregroundStyle(AppTheme.mutedText)
        }
        .frame(maxWidth: .infinity)
    }

    /// 专注成就（原获得勋章）
    private var focusAchievementSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("专注成就")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                Text("共\(achievementBadgeCount)枚徽章")
                    .font(.caption)
                    .foregroundStyle(AppTheme.mutedText)
                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.mutedText)
            }
            HStack(spacing: 12) {
                achievementBadge(emoji: "🔒", title: "初级黑客")
                achievementBadge(emoji: "🔥", title: "连续3天")
                achievementBadge(emoji: "⭐", title: "一周7天")
                achievementBadge(emoji: "🐦", title: "早起鸟")
            }
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private var achievementBadgeCount: Int { 13 }

    private func achievementBadge(emoji: String, title: String) -> some View {
        VStack(spacing: 6) {
            Text(emoji)
                .font(.title2)
            Text(title)
                .font(.caption2)
                .foregroundStyle(AppTheme.primaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(AppTheme.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    /// 排行榜：显示正在开发中
    private var leaderboardSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("排行榜")
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)
            Text("正在开发中")
                .font(.subheadline)
                .foregroundStyle(AppTheme.mutedText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }
}

struct MyView_Previews: PreviewProvider {
    static var previews: some View {
        MyView()
            .environment(\.storyStore, StoryStore(authManager: AuthManager()))
            .environment(\.authManager, AuthManager())
            .environment(\.userProfileStore, UserProfileStore(authManager: AuthManager()))
    }
}
