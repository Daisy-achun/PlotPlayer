//
//  MyView.swift
//  PlotPlayer
//
//  我的：参考微信读书，头像/用户名/专注段位、专注时长、大目标完成数与专注成就；排行榜显示正在开发中
//

import SwiftUI
import UIKit
import PhotosUI

struct MyView: View {
    @Environment(\.authManager) private var authManager
    @Environment(\.storyStore) private var store
    @Environment(\.userProfileStore) private var userProfileStore
    @Environment(\.wishlistStore) private var wishlistStore
    @State private var showSettings = false
    @State private var showEditProfile = false
    @State private var profileNickname = ""
    @State private var profileAvatar = ""
    @State private var profileAvatarImageData: Data?
    @State private var avatarPickerItem: PhotosPickerItem?
    @State private var showAchievementPopup = false
    @State private var popupAchievement: Achievement?
    @State private var expandedAchievement: Achievement?
    @Namespace private var badgeNamespace

    private var nicknameKey: String {
        guard let uid = authManager.currentUserId else { return "plot_player_nickname" }
        return "plot_nickname_\(uid)"
    }

    private var avatarKey: String {
        guard let uid = authManager.currentUserId else { return "plot_player_avatar" }
        return "plot_avatar_\(uid)"
    }

    private var avatarImageKey: String {
        guard let uid = authManager.currentUserId else { return "plot_player_avatar_image" }
        return "plot_avatar_image_\(uid)"
    }

    private var defaultNickname: String {
        authManager.currentEmail?.split(separator: "@").first.map(String.init) ?? "用户"
    }

    var body: some View {
        NavigationStack {
            ZStack {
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
                if showEditProfile {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture { showEditProfile = false }
                    profileEditPopup
                        .padding(.horizontal, 32)
                }
                if showAchievementPopup, let a = popupAchievement {
                    Color.black.opacity(0.45)
                        .ignoresSafeArea()
                    VStack(spacing: 16) {
                        Text("获得新的专注成就")
                            .font(.headline)
                            .foregroundStyle(AppTheme.primaryText)
                        Text(a.emoji)
                            .font(.system(size: 48))
                        Text(a.title)
                            .font(.title3.bold())
                            .foregroundStyle(AppTheme.primaryText)
                        Text(a.conditionDescription)
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                            .multilineTextAlignment(.center)
                        Button("好的") {
                            withAnimation {
                                showAchievementPopup = false
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.primary)
                    }
                    .padding(24)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius * 1.5))
                    .shadow(radius: 20)
                    .padding(.horizontal, 40)
                    .transition(.scale.combined(with: .opacity))
                }
                if let expanded = expandedAchievement {
                    Color.black.opacity(0.55)
                        .ignoresSafeArea()
                        .transition(.opacity)
                    VStack(spacing: 20) {
                        // 顶部“挂件”效果
                        Rectangle()
                            .fill(Color.white.opacity(0.15))
                            .frame(width: 4, height: 40)
                            .cornerRadius(2)
                        VStack(spacing: 16) {
                            ZStack {
                                RoundedRectangle(cornerRadius: AppTheme.radius * 2)
                                    .fill(AppTheme.cardBackground)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: AppTheme.radius * 2)
                                            .stroke(AppTheme.border, lineWidth: 1)
                                    )
                                VStack(spacing: 16) {
                                    // 放大的勋章
                                    ZStack {
                                        Circle()
                                            .fill(AppTheme.secondaryBackground)
                                            .frame(width: 180, height: 180)
                                        if expanded.hasImageAsset, let name = expanded.imageName,
                                           let uiImage = UIImage(named: name)?.croppedToContent() {
                                            Image(uiImage: uiImage)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 172, height: 172)
                                                .clipShape(Circle())
                                                .matchedGeometryEffect(id: expanded.id, in: badgeNamespace)
                                        } else if let name = expanded.imageName {
                                            Image(name)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 172, height: 172)
                                                .clipShape(Circle())
                                                .matchedGeometryEffect(id: expanded.id, in: badgeNamespace)
                                        } else {
                                            Text(expanded.emoji)
                                                .font(.system(size: 80))
                                                .matchedGeometryEffect(id: expanded.id, in: badgeNamespace)
                                        }
                                    }
                                    Text(expanded.title)
                                        .font(.title3.bold())
                                        .foregroundStyle(AppTheme.primaryText)
                                    Text(expanded.conditionDescription)
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.secondaryText)
                                        .multilineTextAlignment(.center)
                                }
                                .padding(24)
                            }
                            .frame(maxWidth: .infinity)
                            Button {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                    expandedAchievement = nil
                                }
                            } label: {
                                Text("关闭")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(AppTheme.primary)
                        }
                        .padding(.horizontal, 32)
                    }
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .background(AppTheme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 32) }
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .foregroundStyle(AppTheme.primaryText)
                    }
                }
            }
            .navigationDestination(isPresented: $showSettings) {
                SettingsView()
            }
            .onAppear { loadProfileForCurrentUser() }
            .onChange(of: authManager.currentUserId) { _ in
                loadProfileForCurrentUser()
            }
            .onChange(of: profileNickname) { n in
                saveNickname(n)
            }
            .onChange(of: profileAvatar) { a in
                saveAvatar(a)
            }
            .onChange(of: profileAvatarImageData) { data in
                saveAvatarImage(data)
            }
            .onChange(of: avatarPickerItem) { item in
                guard let item else { return }
                _Concurrency.Task {
                    if let data = try? await item.loadTransferable(type: Data.self) {
                        await MainActor.run {
                            profileAvatarImageData = data
                        }
                    }
                }
            }
        }
    }

    private func loadProfileForCurrentUser() {
        guard let uid = authManager.currentUserId else {
            // 未登录时，优先展示引导页昵称，其次默认昵称
            let onboardingName = UserDefaults.standard.string(forKey: "onboarding_nickname")?
                .trimmingCharacters(in: .whitespaces)
            profileNickname = (onboardingName?.isEmpty == false) ? onboardingName! : defaultNickname
            profileAvatar = ""
            profileAvatarImageData = nil
            return
        }

        // 已登录：如账号昵称未设置，则尝试用引导页昵称填充
        let existingNickname = UserDefaults.standard.string(forKey: nicknameKey)
        if (existingNickname == nil || existingNickname?.trimmingCharacters(in: .whitespaces).isEmpty == true),
           let onboardingName = UserDefaults.standard.string(forKey: "onboarding_nickname")?
                .trimmingCharacters(in: .whitespaces),
           !onboardingName.isEmpty {
            UserDefaults.standard.set(onboardingName, forKey: nicknameKey)
            profileNickname = onboardingName
        } else {
            profileNickname = existingNickname ?? defaultNickname
        }
        profileAvatar = UserDefaults.standard.string(forKey: avatarKey) ?? ""
        profileAvatarImageData = UserDefaults.standard.data(forKey: avatarImageKey)
    }

    private func saveNickname(_ value: String) {
        guard authManager.currentUserId != nil else { return }
        UserDefaults.standard.set(value.isEmpty ? nil : value, forKey: nicknameKey)
    }

    private func saveAvatar(_ value: String) {
        guard authManager.currentUserId != nil else { return }
        UserDefaults.standard.set(value.isEmpty ? nil : value, forKey: avatarKey)
    }

    private func saveAvatarImage(_ data: Data?) {
        guard authManager.currentUserId != nil else { return }
        if let data {
            UserDefaults.standard.set(data, forKey: avatarImageKey)
        } else {
            UserDefaults.standard.removeObject(forKey: avatarImageKey)
        }
    }

    /// 用户信息：头像、用户名、专注段位等级等（改为横向紧凑布局，类似游戏玩家信息条）
    private var profileHeader: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(AppTheme.secondaryBackground)
                    .frame(width: 56, height: 56)
                if let data = profileAvatarImageData,
                   let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 56, height: 56)
                        .clipShape(Circle())
                } else if !profileAvatar.isEmpty {
                    Text(profileAvatar)
                        .font(.title2)
                } else {
                    Text(String(profileNickname.prefix(1)))
                        .font(.title2.bold())
                        .foregroundStyle(AppTheme.primaryText)
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(profileNickname)
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)
                    Text("Lv.\(userProfileStore.level)")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(AppTheme.badgeMain)
                        .foregroundStyle(AppTheme.primaryText)
                        .clipShape(Capsule())
                }
                HStack(spacing: 8) {
                    Text(focusRankLabel)
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(AppTheme.secondaryBackground)
                        .foregroundStyle(AppTheme.primaryText)
                        .clipShape(Capsule())
                    if let title = userProfileStore.title {
                        Text(title)
                            .font(.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(AppTheme.badgeDaily)
                            .foregroundStyle(AppTheme.secondaryText)
                            .clipShape(Capsule())
                    }
                }
                Text(userMotto)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Spacer()
        }
        .contentShape(Rectangle())
        .onTapGesture {
            showEditProfile = true
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    /// 资料编辑小弹窗（小羊IP + 输入框）
    private var profileEditPopup: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Image("SheepFocusing")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                VStack(alignment: .leading, spacing: 4) {
                    Text("编辑资料")
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)
                    Text("告诉小羊，你的名字和头像~")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                }
                Spacer()
            }
            VStack(alignment: .leading, spacing: 12) {
                Text("昵称")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                TextField("请输入昵称", text: $profileNickname)
                    .textFieldStyle(.roundedBorder)
                Text("头像图片（可选）")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                PhotosPicker(selection: $avatarPickerItem, matching: .images) {
                    HStack {
                        if let data = profileAvatarImageData,
                           let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 40, height: 40)
                                .clipShape(Circle())
                        } else {
                            Image(systemName: "person.crop.circle.badge.plus")
                                .font(.title2)
                                .foregroundStyle(AppTheme.primary)
                        }
                        Text("从相册选择头像")
                            .font(.caption)
                            .foregroundStyle(AppTheme.primaryText)
                        Spacer()
                    }
                    .padding(8)
                    .background(AppTheme.secondaryBackground)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
                }
            }
            HStack {
                Button("取消") {
                    showEditProfile = false
                }
                .frame(maxWidth: .infinity)
                .buttonStyle(.bordered)
                .tint(AppTheme.primary)
                Button("保存") {
                    showEditProfile = false
                }
                .frame(maxWidth: .infinity)
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
            }
        }
        .padding(16)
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
            statCell(value: "\(userProfileStore.focusCoins)", label: "专注币")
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

    /// 成长热力图：近 35 天每日专注（颜色深浅表示时长）
    private var growthHeatmapCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("专注热力图")
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)
            Text("近 5 周 · 颜色越深专注越多")
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
            HeatmapGridView(data: userProfileStore.dailyFocusMinutesOrdered)
                .frame(height: 80)
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    /// 专注成就（基于成就系统）
    private var focusAchievementSection: some View {
        let all = achievementsList
        let preview = Array(all.prefix(6))
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("专注成就")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                NavigationLink {
                    AchievementListView()
                } label: {
                    HStack(spacing: 4) {
                        Text("共获得 \(all.count) 枚")
                            .font(.caption)
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                    }
                    .foregroundStyle(AppTheme.mutedText)
                }
                .buttonStyle(.plain)
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 12) {
                ForEach(preview) { a in
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            expandedAchievement = a
                        }
                    } label: {
                        achievementBadge(achievement: a)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    private var achievementsList: [Achievement] {
        userProfileStore.unlockedAchievements
    }

    private func achievementBadge(achievement: Achievement) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(AppTheme.secondaryBackground)
                    .frame(width: 72, height: 72)
                if achievement.hasImageAsset, let name = achievement.imageName {
                    if let uiImage = BadgeImageCache.croppedBadge(named: name) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 68, height: 68)
                            .clipShape(Circle())
                            .matchedGeometryEffect(id: achievement.id, in: badgeNamespace)
                    } else {
                        Image(name)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 68, height: 68)
                            .clipShape(Circle())
                            .matchedGeometryEffect(id: achievement.id, in: badgeNamespace)
                    }
                } else {
                    Text(achievement.emoji)
                        .font(.system(size: 32))
                        .matchedGeometryEffect(id: achievement.id, in: badgeNamespace)
                }
            }
            Text(achievement.title)
                .font(.caption.bold())
                .foregroundStyle(AppTheme.primaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
    }

    /// 学习时间线入口
    private var learningTimelineEntry: some View {
        NavigationLink {
            LearningTimelineView()
        } label: {
            HStack {
                Text("学习时间线")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                Text("按日查看专注与任务")
                    .font(.caption)
                    .foregroundStyle(AppTheme.mutedText)
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(AppTheme.mutedText)
            }
            .padding()
            .background(AppTheme.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        }
        .buttonStyle(.plain)
    }

    /// 愿望清单商店入口
    private var leaderboardSection: some View {
        NavigationLink {
            WishlistStoreView(wishlistStore: wishlistStore)
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("愿望清单商店")
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                }
                if wishlistStore.items.isEmpty {
                    Text("还没有添加任何愿望奖励")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                } else {
                    HStack(spacing: 12) {
                        ForEach(wishlistStore.items.prefix(3)) { item in
                            VStack(spacing: 4) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(AppTheme.secondaryBackground)
                                        .frame(width: 60, height: 60)
                                    if let data = item.imageData,
                                       let uiImage = UIImage(data: data) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 60, height: 60)
                                            .clipShape(RoundedRectangle(cornerRadius: 10))
                                    } else {
                                        Image(systemName: "gift.fill")
                                            .font(.title3)
                                            .foregroundStyle(AppTheme.primary)
                                    }
                                }
                                Text(item.name)
                                    .font(.caption2)
                                    .foregroundStyle(AppTheme.primaryText)
                                    .lineLimit(1)
                            }
                        }
                        if wishlistStore.items.count > 3 {
                            Text("······")
                                .font(.caption)
                                .foregroundStyle(AppTheme.mutedText)
                        }
                    }
                }
            }
            .padding()
            .background(AppTheme.cardBackground)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        }
        .buttonStyle(.plain)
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
