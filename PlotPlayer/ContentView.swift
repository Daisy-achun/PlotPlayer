//
//  ContentView.swift
//  PlotPlayer
//
//  专注羊 - 主界面（Tab 导航）
//

import SwiftUI

struct ContentView: View {
    @Environment(\.feedbackStore) private var feedbackStore
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .top) {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("首页", systemImage: "house.fill")
                }
                .tag(0)
            StoryReadingView()
                .tabItem {
                    Label("故事", systemImage: "book.fill")
                }
                .tag(1)
            TasksView()
                .tabItem {
                    Label("任务", systemImage: "list.bullet")
                }
                .tag(2)
            MyView()
                .tabItem {
                    Label("我的", systemImage: "person.fill")
                }
                .tag(3)
        }
        .tint(AppTheme.primary)
        .environment(\.switchToStoryTab, { selectedTab = 1 })

            if let toast = feedbackStore.currentToast {
                completionToastView(toast)
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(100)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: feedbackStore.currentToast != nil)
    }

    private func completionToastView(_ t: CompletionFeedback) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "star.fill")
                    .foregroundStyle(AppTheme.primary)
                Text("+\(t.xp) EXP")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.primaryText)
            }
            if let stage = t.stageRewardDescription {
                Text("阶段奖励：\(stage)")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(2)
            }
            if let steps = t.stepsToFinalReward, steps > 0 {
                Text("距终极奖励还差 \(steps) 步")
                    .font(.caption)
                    .foregroundStyle(AppTheme.mutedText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        .onTapGesture { feedbackStore.dismissToast() }
    }
}

#Preview {
    ContentView()
        .environment(\.storyStore, StoryStore(authManager: AuthManager()))
}
