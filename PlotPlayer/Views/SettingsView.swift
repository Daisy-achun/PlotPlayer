//
//  SettingsView.swift
//  PlotPlayer
//
//  专注羊 - 设置页：账号与通知
//

import SwiftUI
import UserNotifications

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.authManager) private var authManager
    @Environment(\.storyStore) private var store

    @State private var showDeleteAccountAlert = false

    // 通知相关偏好
    @AppStorage("pp_notifications_enabled") private var notificationsEnabled: Bool = true
    @AppStorage("pp_daily_summary_enabled") private var dailySummaryEnabled: Bool = false

    @State private var notificationAuthStatus: UNAuthorizationStatus = .notDetermined

    var body: some View {
        List {
            accountSection
            notificationSection
            deleteAccountSection
            aboutSection
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.background)
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadNotificationStatus()
        }
        .alert("删除账号", isPresented: $showDeleteAccountAlert) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive, action: performDeleteAccount)
        } message: {
            Text("将清除本机全部数据（故事、冒险进度、专注记录等），且无法恢复。确认删除？")
        }
    }

    // MARK: - 账号与隐私
    private var accountSection: some View {
        Section(header: Text("账号与隐私")) {
            NavigationLink {
                Text("隐私政策将在这里展示。")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
            } label: {
                HStack {
                    Text("隐私政策")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                }
            }
        }
    }

    // MARK: - 通知设置
    private var notificationSection: some View {
        Section(header: Text("通知")) {
            Toggle(isOn: Binding(get: {
                notificationsEnabled && notificationAuthStatus == .authorized
            }, set: { newValue in
                if newValue {
                    requestNotificationPermissionIfNeeded()
                } else {
                    notificationsEnabled = false
                }
            })) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("任务提醒")
                    Text("为专注任务发送到点提醒。")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                }
            }

            Toggle(isOn: $dailySummaryEnabled) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("每日专注总结")
                    Text("每天晚上收到一条今日专注情况总结。")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                }
            }
            .disabled(!notificationsEnabled || notificationAuthStatus != .authorized)
            .opacity(!notificationsEnabled || notificationAuthStatus != .authorized ? 0.5 : 1.0)

            if notificationAuthStatus == .denied {
                Text("通知权限已关闭，请在系统「设置 > 通知 > 专注羊」中开启。")
                    .font(.caption2)
                    .foregroundStyle(.red)
                    .padding(.top, 4)
            }
        }
    }

    // MARK: - 删除账号
    private var deleteAccountSection: some View {
        Section(
            content: {
                Button(role: .destructive) {
                    showDeleteAccountAlert = true
                } label: {
                    Text("删除账号")
                }
            },
            footer: {
                Text("删除账号将清除本机全部数据（故事、专注记录等），且无法恢复。符合 App Store 账号管理要求。")
            }
        )
    }

    // MARK: - 关于
    private var aboutSection: some View {
        Section(header: Text("关于")) {
            HStack {
                Text("版本")
                Spacer()
                Text("1.0")
                    .foregroundStyle(AppTheme.mutedText)
            }
        }
    }

    // MARK: - Helpers
    private func requestNotificationPermissionIfNeeded() {
        TaskReminderService.requestAuthorization { granted in
            notificationsEnabled = granted
            _Concurrency.Task { await loadNotificationStatus() }
        }
    }

    private func loadNotificationStatus() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        await MainActor.run {
            notificationAuthStatus = settings.authorizationStatus
        }
    }

    private func performDeleteAccount() {
        _Concurrency.Task {
            try? await authManager.deleteAccount {
                store.clearAllUserData(userId: authManager.currentUserId)
            }
        }
    }
}

