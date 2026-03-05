//
//  EnvironmentKeys.swift
//  PlotPlayer
//
//  自定义 Environment Key，避免 @Environment(Type.self) 与 Decoder 的编译器歧义
//

import SwiftUI

private struct AuthManagerKey: EnvironmentKey {
    static let defaultValue: AuthManager = AuthManager()
}

private struct StoryStoreKey: EnvironmentKey {
    static let defaultValue: StoryStore = StoryStore(authManager: AuthManager())
}

private struct UserProfileStoreKey: EnvironmentKey {
    static let defaultValue: UserProfileStore = UserProfileStore(authManager: AuthManager())
}

private struct SwitchToStoryTabKey: EnvironmentKey {
    static let defaultValue: () -> Void = {}
}

extension EnvironmentValues {
    var authManager: AuthManager {
        get { self[AuthManagerKey.self] }
        set { self[AuthManagerKey.self] = newValue }
    }

    var storyStore: StoryStore {
        get { self[StoryStoreKey.self] }
        set { self[StoryStoreKey.self] = newValue }
    }

    var userProfileStore: UserProfileStore {
        get { self[UserProfileStoreKey.self] }
        set { self[UserProfileStoreKey.self] = newValue }
    }

    /// 切换到「故事」Tab（开始阅读时调用）
    var switchToStoryTab: () -> Void {
        get { self[SwitchToStoryTabKey.self] }
        set { self[SwitchToStoryTabKey.self] = newValue }
    }
}
