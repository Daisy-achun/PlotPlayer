//
//  AuthManager.swift
//  PlotPlayer
//
//  认证状态管理：符合 App Store 要求的本地登录
//  - 邮箱/密码格式校验
//  - 账号删除功能（Guideline 5.1.1）
//  - 数据仅存本地，Supabase 仅用于可选云同步
//

import Foundation
import SwiftUI

@Observable
final class AuthManager {
    private static let registeredKey = "auth_email_to_userid"
    private static let recentAccountsKey = "auth_recent_account_emails"
    private static let anonymousUidKey = "auth_anonymous_uid"

    var isLoggedIn: Bool = false
    var currentUserId: String?
    var currentEmail: String?

    /// 是否为匿名用户（首版不发登录/注册时使用）
    var isAnonymous: Bool {
        currentEmail == nil && (currentUserId?.isEmpty == false)
    }

    /// 近期登录过的账号邮箱（最多 5 个，用于切换账号时快速填充）
    var recentAccountEmails: [String] {
        get {
            (UserDefaults.standard.array(forKey: Self.recentAccountsKey) as? [String]) ?? []
        }
        set {
            let trimmed = Array(newValue.prefix(5))
            UserDefaults.standard.set(trimmed, forKey: Self.recentAccountsKey)
        }
    }

    init() {
        let savedLoggedIn = UserDefaults.standard.bool(forKey: "auth_local_logged_in")
        if savedLoggedIn {
            isLoggedIn = true
            currentUserId = UserDefaults.standard.string(forKey: "auth_local_user_id")
            currentEmail = UserDefaults.standard.string(forKey: "auth_local_email")
            migrateLegacyRegisteredUser()
        } else {
            // 首版：无登录/注册，直接以匿名身份进入主应用，数据仅存本地
            let uid: String
            if let existing = UserDefaults.standard.string(forKey: Self.anonymousUidKey), !existing.isEmpty {
                uid = existing
            } else {
                uid = UUID().uuidString
                UserDefaults.standard.set(uid, forKey: Self.anonymousUidKey)
            }
            isLoggedIn = true
            currentUserId = uid
            currentEmail = nil
            UserDefaults.standard.set(true, forKey: "auth_local_logged_in")
            UserDefaults.standard.set(uid, forKey: "auth_local_user_id")
            UserDefaults.standard.removeObject(forKey: "auth_local_email")
        }
    }

    /// 兼容旧版本：若曾登录过但未在注册表中，将其视为已注册
    private func migrateLegacyRegisteredUser() {
        guard let email = currentEmail, let uid = currentUserId,
              !email.isEmpty, registeredEmailToUserId[email] == nil else { return }
        var dict = registeredEmailToUserId
        dict[email] = uid
        registeredEmailToUserId = dict
    }

    /// 已注册邮箱 -> userId 映射（用于登录校验与稳定 userId）
    private var registeredEmailToUserId: [String: String] {
        get {
            (UserDefaults.standard.dictionary(forKey: Self.registeredKey) as? [String: String]) ?? [:]
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Self.registeredKey)
        }
    }

    /// 邮箱格式校验（符合常见邮箱结构）
    static func isValidEmail(_ email: String) -> Bool {
        let trimmed = email.trimmingCharacters(in: .whitespaces)
        guard trimmed.count >= 5 else { return false }
        let parts = trimmed.split(separator: "@", maxSplits: 1, omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty, parts[1].contains(".") else { return false }
        return true
    }

    /// 密码格式校验（至少 6 位，符合 App Store 安全建议）
    static func isValidPassword(_ password: String) -> Bool {
        password.count >= 6
    }

    func signIn(email: String, password: String) async throws {
        let emailTrimmed = email.trimmingCharacters(in: .whitespaces)
        if emailTrimmed.isEmpty || password.isEmpty {
            throw AuthError.invalidCredentials
        }
        if !Self.isValidEmail(emailTrimmed) {
            throw AuthError.invalidEmailFormat
        }
        if !Self.isValidPassword(password) {
            throw AuthError.passwordTooShort
        }
        guard let existingUserId = registeredEmailToUserId[emailTrimmed] else {
            throw AuthError.notRegistered
        }
        isLoggedIn = true
        currentUserId = existingUserId
        currentEmail = emailTrimmed
        UserDefaults.standard.set(true, forKey: "auth_local_logged_in")
        UserDefaults.standard.set(currentUserId, forKey: "auth_local_user_id")
        UserDefaults.standard.set(emailTrimmed, forKey: "auth_local_email")
        addToRecentAccounts(emailTrimmed)
    }

    func signUp(email: String, password: String, nickname: String?) async throws {
        let emailTrimmed = email.trimmingCharacters(in: .whitespaces)
        if emailTrimmed.isEmpty || password.isEmpty {
            throw AuthError.invalidCredentials
        }
        if !Self.isValidEmail(emailTrimmed) {
            throw AuthError.invalidEmailFormat
        }
        if !Self.isValidPassword(password) {
            throw AuthError.passwordTooShort
        }
        var dict = registeredEmailToUserId
        let uid: String
        let isNewUser: Bool
        if let existing = dict[emailTrimmed] {
            uid = existing
            isNewUser = false
        } else {
            uid = UUID().uuidString
            dict[emailTrimmed] = uid
            registeredEmailToUserId = dict
            isNewUser = true
        }
        if isNewUser, let nick = nickname?.trimmingCharacters(in: .whitespaces), !nick.isEmpty {
            UserDefaults.standard.set(nick, forKey: "plot_nickname_\(uid)")
        }
        isLoggedIn = true
        currentUserId = uid
        currentEmail = emailTrimmed
        UserDefaults.standard.set(true, forKey: "auth_local_logged_in")
        UserDefaults.standard.set(currentUserId, forKey: "auth_local_user_id")
        UserDefaults.standard.set(emailTrimmed, forKey: "auth_local_email")
        addToRecentAccounts(emailTrimmed)
    }

    func signOut() async throws {
        isLoggedIn = false
        currentUserId = nil
        currentEmail = nil
        UserDefaults.standard.removeObject(forKey: "auth_local_logged_in")
        UserDefaults.standard.removeObject(forKey: "auth_local_user_id")
        UserDefaults.standard.removeObject(forKey: "auth_local_email")
    }

    /// 将邮箱加入近期登录列表
    private func addToRecentAccounts(_ email: String) {
        var list = recentAccountEmails.filter { $0 != email }
        list.insert(email, at: 0)
        recentAccountEmails = list
    }

    /// 删除账号并清除全部用户数据（App Store Guideline 5.1.1 要求）
    func deleteAccount(clearAppData: () -> Void) async throws {
        let emailToRemove = currentEmail
        clearAppData()
        if let email = emailToRemove {
            var dict = registeredEmailToUserId
            dict.removeValue(forKey: email)
            registeredEmailToUserId = dict
        }
        try await signOut()
    }
}
