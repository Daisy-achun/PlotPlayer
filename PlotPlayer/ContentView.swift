//
//  ContentView.swift
//  PlotPlayer
//
//  专注羊 - 主界面（Tab 导航）
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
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
    }
}

#Preview {
    ContentView()
        .environment(\.storyStore, StoryStore(authManager: AuthManager()))
}
