//
//  PlotPlayerApp.swift
//  PlotPlayer
//
//  专注羊 - iOS 版（由 quest-life-schedule 迁移，上架 App Store）
//

import SwiftUI

@main
struct PlotPlayerApp: App {
    @State private var authManager = AuthManager()

    var body: some Scene {
        WindowGroup {
            if authManager.isLoggedIn {
                LoggedInRoot(authManager: authManager)
            } else {
                LoginView(authManager: authManager)
            }
        }
    }
}

/// 登录后的根视图，为当前用户创建独立的 StoryStore
private struct LoggedInRoot: View {
    let authManager: AuthManager
    @State private var storyStore: StoryStore
    @State private var showOnboarding: Bool

    init(authManager: AuthManager) {
        self.authManager = authManager
        _storyStore = State(initialValue: StoryStore(authManager: authManager))
        _showOnboarding = State(initialValue: !hasCompletedOnboarding())
    }

    var body: some View {
        Group {
            if showOnboarding {
                OnboardingView {
                    showOnboarding = false
                }
            } else {
                ContentView()
                    .environment(\.storyStore, storyStore)
                    .environment(\.authManager, authManager)
                    .environment(\.userProfileStore, UserProfileStore(authManager: authManager))
                    .environment(\.feedbackStore, FeedbackStore())
                    .environment(\.wishlistStore, WishlistStore(authManager: authManager))
            }
        }
    }
}
