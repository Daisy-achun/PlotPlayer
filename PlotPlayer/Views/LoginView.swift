//
//  LoginView.swift
//  PlotPlayer
//
//  专注羊 - 登录页
//

import SwiftUI

struct LoginView: View {
    var authManager: AuthManager
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showSignUp = false

    var body: some View {
        ZStack {
            AppTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 32) {
                    Spacer()
                        .frame(height: 60)

                    logoSection
                    titleSection
                    if !authManager.recentAccountEmails.isEmpty {
                        recentAccountsSection
                    }
                    formSection
                    if let msg = errorMessage {
                        Text(msg)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                    }
                    actionButtons
                    Spacer()
                }
                .padding(.horizontal, 28)
            }
            .scrollDismissesKeyboard(.interactively)

            if isLoading {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                ProgressView()
                    .scaleEffect(1.2)
                    .tint(.white)
            }
        }
        .sheet(isPresented: $showSignUp) {
            SignUpView(authManager: authManager) {
                showSignUp = false
            }
        }
    }

    private var logoSection: some View {
        ZStack {
            Circle()
                .fill(AppTheme.primary.opacity(0.08))
                .frame(width: 96, height: 96)
            Image("AppLogo")
                .resizable()
                .scaledToFill()
                .frame(width: 96, height: 96)
                .clipShape(Circle())
        }
    }

    private var titleSection: some View {
        VStack(spacing: 8) {
            Text("专注羊")
                .font(.title.bold())
                .foregroundStyle(AppTheme.primaryText)
            Text("完成专注任务，解锁更多故事剧情")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
        }
    }

    private var recentAccountsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("近期登录")
                .font(.subheadline.bold())
                .foregroundStyle(AppTheme.secondaryText)
            FlowLayout(spacing: 8) {
                ForEach(authManager.recentAccountEmails, id: \.self) { em in
                    Button {
                        email = em
                    } label: {
                        Text(em)
                            .font(.caption)
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(AppTheme.secondaryBackground)
                            .foregroundStyle(AppTheme.primaryText)
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var formSection: some View {
        VStack(spacing: 16) {
            TextField("邮箱", text: $email)
                .textContentType(.emailAddress)
                .autocapitalization(.none)
                .keyboardType(.emailAddress)
                .padding()
                .background(AppTheme.secondaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))

            SecureField("密码", text: $password)
                .textContentType(.password)
                .padding()
                .background(AppTheme.secondaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        }
    }

    private var canSignIn: Bool {
        AuthManager.isValidEmail(email.trimmingCharacters(in: .whitespaces))
            && AuthManager.isValidPassword(password)
            && !isLoading
    }

    private var actionButtons: some View {
        VStack(spacing: 16) {
            Button {
                signIn()
            } label: {
                Text("登 录")
                    .font(.headline)
                    .foregroundStyle(AppTheme.accentInverse)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .background(AppTheme.primary)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
            .opacity(canSignIn ? 1 : 0.5)
            .animation(.easeInOut(duration: 0.2), value: canSignIn)
            .disabled(!canSignIn)

            Button {
                showSignUp = true
            } label: {
                Text("还没有账号？立即注册")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.primary)
            }
        }
    }

    private func signIn() {
        errorMessage = nil
        isLoading = true
        _Concurrency.Task {
            do {
                try await authManager.signIn(email: email, password: password)
            } catch {
                await MainActor.run {
                    errorMessage = (error as? AuthError)?.localizedDescription ?? "登录失败，请重试"
                    isLoading = false
                }
            }
        }
    }
}

struct SignUpView: View {
    var authManager: AuthManager
    var onDismiss: () -> Void
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var nickname = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section(
                    content: {
                        TextField("昵称", text: $nickname)
                        TextField("邮箱", text: $email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                        SecureField("密码（至少 6 位）", text: $password)
                            .textContentType(.newPassword)
                        SecureField("确认密码", text: $confirmPassword)
                            .textContentType(.newPassword)
                    },
                    footer: {
                        Text("密码需至少 6 位，符合 App 安全规范")
                    }
                )
                if let msg = errorMessage {
                    Section {
                        Text(msg)
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("注册")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                        onDismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("注册") {
                        signUp()
                    }
                    .disabled(!canSignUp || isLoading)
                }
            }
            .overlay {
                if isLoading {
                    ProgressView()
                }
            }
        }
    }

    private var canSignUp: Bool {
        let e = email.trimmingCharacters(in: .whitespaces)
        return !nickname.trimmingCharacters(in: .whitespaces).isEmpty
            && AuthManager.isValidEmail(e)
            && AuthManager.isValidPassword(password)
            && password == confirmPassword
    }

    private func signUp() {
        errorMessage = nil
        isLoading = true
        _Concurrency.Task {
            do {
                try await authManager.signUp(email: email, password: password, nickname: nickname.isEmpty ? nil : nickname)
                await MainActor.run {
                    dismiss()
                    onDismiss()
                }
            } catch {
                await MainActor.run {
                    errorMessage = (error as? AuthError)?.localizedDescription ?? "注册失败，请重试"
                }
            }
            await MainActor.run { isLoading = false }
        }
    }
}

enum AuthError: LocalizedError {
    case invalidCredentials
    case invalidEmailFormat
    case passwordTooShort
    case notRegistered
    case networkError
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "请输入邮箱和密码"
        case .invalidEmailFormat: return "请输入有效的邮箱地址"
        case .passwordTooShort: return "密码至少需要 6 位"
        case .notRegistered: return "该邮箱尚未注册，请先注册"
        case .networkError: return "网络异常，请检查连接"
        case .unknown(let msg): return msg
        }
    }
}

#Preview {
    LoginView(authManager: AuthManager())
}
