//
//  SupabaseService.swift
//  PlotPlayer
//
//  Supabase 客户端与数据库管理
//

import Foundation

#if canImport(Supabase)
import Supabase
#endif

/// Supabase 配置（从 Secrets.plist 或环境变量读取）
enum SupabaseConfig {
    static var url: URL? {
        if let s = SecretsLoader.string(forKey: "SUPABASE_URL"), let u = URL(string: s) {
            return u
        }
        return ProcessInfo.processInfo.environment["SUPABASE_URL"].flatMap { URL(string: $0) }
    }

    static var anonKey: String? {
        SecretsLoader.string(forKey: "SUPABASE_ANON_KEY")
            ?? ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"]
    }

    static var isConfigured: Bool {
        url != nil && (anonKey?.isEmpty == false)
    }
}

#if canImport(Supabase)
/// Supabase 单例客户端
enum SupabaseService {
    private static let _client: SupabaseClient? = {
        guard let url = SupabaseConfig.url, let key = SupabaseConfig.anonKey else { return nil }
        return SupabaseClient(supabaseURL: url, supabaseKey: key)
    }()

    static var client: SupabaseClient? { _client }

    /// 当前登录会话
    static var currentSession: Session? {
        get async {
            guard let c = client else { return nil }
            return (try? await c.auth.session) ?? nil
        }
    }

    /// 登录（邮箱+密码）
    static func signIn(email: String, password: String) async throws {
        guard let c = client else { throw AuthError.networkError }
        _ = try await c.auth.signIn(email: email, password: password)
    }

    /// 注册
    static func signUp(email: String, password: String, nickname: String?) async throws {
        guard let c = client else { throw AuthError.networkError }
        _ = try await c.auth.signUp(email: email, password: password)
    }

    /// 登出
    static func signOut() async throws {
        try await client?.auth.signOut()
    }

    /// 监听认证状态变化
    static func onAuthStateChange(_ handler: @escaping (AuthChangeEvent, Session?) -> Void) -> AuthStateChangeTask? {
        client?.auth.onAuthStateChange(handler)
    }
}

#else
/// 无 Supabase 依赖时的占位实现
enum SupabaseService {
    static var client: Any? { nil }

    static func signIn(email: String, password: String) async throws {
        throw AuthError.networkError
    }

    static func signUp(email: String, password: String, nickname: String?) async throws {
        throw AuthError.networkError
    }

    static func signOut() async throws {}
}
#endif
