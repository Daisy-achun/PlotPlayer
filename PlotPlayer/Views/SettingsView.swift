//
//  SettingsView.swift
//  PlotPlayer
//
//  设置页：从「我的」右上角设置图标进入
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.authManager) private var authManager
    @Environment(\.storyStore) private var store
    @State private var showDeleteAccountAlert = false

    var body: some View {
        List {
            apiStatusSection
            Section {
                NavigationLink(destination: Text("通知设置")) {
                    Label("通知设置", systemImage: "bell")
                        .foregroundStyle(AppTheme.primaryText)
                }
                NavigationLink(destination: Text("关于")) {
                    Label("关于", systemImage: "info.circle")
                        .foregroundStyle(AppTheme.primaryText)
                }
            }
            Section(
                content: {
                    Button(action: performSwitchAccount) {
                        Label("切换账号", systemImage: "person.2")
                            .foregroundStyle(AppTheme.primaryText)
                    }
                    Button(role: .destructive, action: performSignOut) {
                        Label("退出登录", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                    Button(role: .destructive) {
                        showDeleteAccountAlert = true
                    } label: {
                        Label("删除账号", systemImage: "trash")
                    }
                },
                footer: {
                    Text("删除账号将清除本机全部数据（故事、专注记录等），且无法恢复。符合 App Store 账号管理要求。")
                }
            )
        }
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
        .alert("删除账号", isPresented: $showDeleteAccountAlert) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive, action: performDeleteAccount)
        } message: {
            Text("将清除本机全部数据（故事、冒险进度、专注记录等），且无法恢复。确认删除？")
        }
    }

    private var apiStatusSection: some View {
        Section(
            content: {
            HStack {
                Image(systemName: LLMService.isConfigured ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .foregroundStyle(LLMService.isConfigured ? .green : .orange)
                VStack(alignment: .leading, spacing: 2) {
                    Text("智谱 GLM（故事/剧情）")
                        .font(.subheadline.bold())
                    Text(LLMService.isConfigured ? "已配置，可调用大模型" : "未配置，使用模板")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            HStack {
                Image(systemName: ImageGeneratorService.isConfigured ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .foregroundStyle(ImageGeneratorService.isConfigured ? .green : .orange)
                VStack(alignment: .leading, spacing: 2) {
                    Text("配图（智谱 glm-image / 火山 Ark）")
                        .font(.subheadline.bold())
                    Text(ImageGeneratorService.isConfigured ? "已配置" : "未配置 GLM5APIKey 或 ArkImageAPIKey")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            HStack {
                Image(systemName: SupabaseConfig.isConfigured ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .foregroundStyle(SupabaseConfig.isConfigured ? .green : .orange)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Supabase（数据云同步）")
                        .font(.subheadline.bold())
                    Text(SupabaseConfig.isConfigured ? "已配置，可同步故事与专注记录" : "未配置，数据仅存本地")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            if !SecretsLoader.isPlistLoaded {
                Text("Secrets.plist 未加载，请在 Xcode 中确认已加入 Target")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
            },
            header: { Text("API 状态") },
            footer: {
                Text("在 Secrets.plist 中配置 API Key。Supabase 用于可选的数据云同步，不影响登录，详见 docs/SUPABASE_SETUP.md")
            }
        )
    }

    private func performSwitchAccount() {
        _Concurrency.Task {
            try? await authManager.signOut()
        }
    }

    private func performSignOut() {
        _Concurrency.Task {
            try? await authManager.signOut()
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
