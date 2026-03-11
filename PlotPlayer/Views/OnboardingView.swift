//
//  OnboardingView.swift
//  PlotPlayer
//
//  专注羊 - 引导页（参考专注类 App 风格，小羊 IP）
//

import SwiftUI

private let onboardingCompletedKey = "onboarding_completed_v1"

/// 暖白背景，替代纯白
private let onboardingBackground = Color(red: 1.0, green: 1.0, blue: 1.0)

enum OnboardingStep: Int, CaseIterable {
    case welcome = 0      // Hi，我是你的专注羊
    case nickname         // 认识一下
    case pain             // 难以专注？
    case scenes           // 选择场景
    case ready            // 准备出发
}

struct OnboardingView: View {
    let onComplete: () -> Void
    @State private var currentStep: OnboardingStep = .welcome
    @State private var nickname: String = ""
    @State private var selectedScenes: Set<String> = []

    var body: some View {
        ZStack {
            onboardingBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 进度条
                progressBar
                    .padding(.top, 8)
                    .padding(.horizontal, 24)

                TabView(selection: $currentStep) {
                    welcomePage.tag(OnboardingStep.welcome)
                    nicknamePage.tag(OnboardingStep.nickname)
                    painPage.tag(OnboardingStep.pain)
                    scenesPage.tag(OnboardingStep.scenes)
                    readyPage.tag(OnboardingStep.ready)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: currentStep)
            }
        }
    }

    private var progressBar: some View {
        HStack(spacing: 6) {
            ForEach(0..<OnboardingStep.allCases.count, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2)
                    .fill(currentStep.rawValue >= i ? Color.black : Color.black.opacity(0.25))
                    .frame(height: 4)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    // MARK: - 第 1 页：欢迎
    private var welcomePage: some View {
        VStack {
            Spacer()
            Image("welcome") // 建议替换为「探头 Hi」插画
                .resizable()
                .scaledToFit()
                .frame(height: UIScreen.main.bounds.height * 0.35)
            VStack(spacing: 8) {
                Text("Hi，我是你的专注羊！")
                    .font(.title.bold())
                    .foregroundStyle(.black)
                Text("和我一起完成专注，解锁属于我们的奇妙故事吧~")
                    .font(.subheadline)
                    .foregroundStyle(.black.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            Spacer()
            PrimaryCTAButton(title: "开启旅程") {
                currentStep = .nickname
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }

    // MARK: - 第 2 页：昵称输入
    private var nicknamePage: some View {
        VStack(spacing: 0) {
            Spacer()
            Image("nickname") // 可更换为捧牌子/桌前学习小羊
                .resizable()
                .scaledToFit()
                .frame(height: UIScreen.main.bounds.height * 0.35)
            VStack(spacing: 16) {
                Text("很高兴认识你！我该怎么称呼你呢？")
                    .font(.title3.bold())
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                TextField("输入昵称（例如：阿纯）...", text: $nickname)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(Color.black.opacity(0.04))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 32)
                    .textInputAutocapitalization(.none)
            }
            Spacer()

            let trimmed = nickname.trimmingCharacters(in: .whitespaces)
            PrimaryCTAButton(
                title: trimmed.isEmpty ? "请输入昵称" : "你好，\(trimmed)！"
            ) {
                guard !trimmed.isEmpty else { return }
                UserDefaults.standard.set(trimmed, forKey: "onboarding_nickname")
                currentStep = .pain
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
            .opacity(trimmed.isEmpty ? 0.5 : 1.0)
            .disabled(trimmed.isEmpty)
        }
    }

    // MARK: - 第 3 页：痛点共鸣
    private var painPage: some View {
        let name = UserDefaults.standard.string(forKey: "onboarding_nickname")?.trimmingCharacters(in: .whitespaces).takeIf { !$0.isEmpty } ?? "你"

        return VStack {
            Spacer()
            Image("pain")
                .resizable()
                .scaledToFit()
                .frame(height: UIScreen.main.bounds.height * 0.35)
            VStack(spacing: 8) {
                Text("\(name)，你是否经常感到难以专注？")
                    .font(.title3.bold())
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                Text("总是被手机里的新鲜事吸走注意力...")
                    .font(.subheadline)
                    .foregroundStyle(.black.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            Spacer()
            PrimaryCTAButton(title: "是的，经常！") {
                currentStep = .scenes
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }

    // MARK: - 第 4 页：场景选择
    private var scenesPage: some View {
        let allScenes: [(String, String)] = [
            ("学习", "brain.head.profile"),
            ("写作", "pencil"),
            ("阅读", "book.fill"),
            ("科研", "target"),
            ("冥想", "leaf.fill"),
            ("锻炼", "figure.run"),
            ("设计", "ruler"),
            ("代码", "chevron.left.forwardslash.chevron.right")
        ]

        return VStack(alignment: .leading, spacing: 0) {
            Spacer().frame(height: 12)
            Image("scenes") // 建议替换为戴眼镜+小本本的小羊
                .resizable()
                .scaledToFit()
                .frame(height: UIScreen.main.bounds.height * 0.30)
                .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 8) {
                Text("你想在哪些场景下召唤我？")
                    .font(.title3.bold())
                    .foregroundStyle(.black)
                Text("选择专注场景，帮选择你的专注场景，不同的场景可能会掉落不一样的剧情碎片哦！")
                    .font(.subheadline)
                    .foregroundStyle(.black.opacity(0.75))
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 88), spacing: 16)], spacing: 16) {
                    ForEach(allScenes, id: \.0) { scene in
                        let title = scene.0
                        let icon = scene.1
                        let isSelected = selectedScenes.contains(title)
                        Button {
                            if isSelected {
                                selectedScenes.remove(title)
                            } else {
                                selectedScenes.insert(title)
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: icon)
                                Text(title)
                            }
                            .font(.subheadline)
                            .foregroundStyle(isSelected ? Color.white : Color.black.opacity(0.9))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 999)
                                    .fill(isSelected ? Color.black.opacity(0.9) : Color.black.opacity(0.06))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 999)
                                    .stroke(isSelected ? Color.black : Color.black.opacity(0.12), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 8)
            }

            Spacer()
            PrimaryCTAButton(title: "继续") {
                currentStep = .ready
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }

    // MARK: - 第 5 页：准备出发
    private var readyPage: some View {
        VStack {
            Spacer()
            Image("ready") // 可替换为「战斗/奋斗」姿态的小羊
                .resizable()
                .scaledToFit()
                .frame(height: UIScreen.main.bounds.height * 0.35)
            VStack(spacing: 8) {
                Text("准备好了吗？专注之旅即将开始！")
                    .font(.title3.bold())
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                Text("让我陪你一起，书写你的爽文人生。")
                    .font(.subheadline)
                    .foregroundStyle(.black.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            Spacer()
            PrimaryCTAButton(title: "开始专注") {
                completeOnboarding()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }

    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: onboardingCompletedKey)
        onComplete()
    }
}

/// 统一的主按钮样式：深灰 + 大圆角 + 轻微按压缩放
private struct PrimaryCTAButton: View {
    let title: String
    let action: () -> Void
    @State private var isPressed: Bool = false

    var body: some View {
        Button {
            action()
        } label: {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color(red: 0.12, green: 0.12, blue: 0.12))
                .clipShape(Capsule())
                .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                            isPressed = true
                        }
                    }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                        isPressed = false
                    }
                }
        )
    }
}

// 小工具：非空字符串判断
private extension String {
    func takeIf(_ predicate: (String) -> Bool) -> String? {
        predicate(self) ? self : nil
    }
}

/// 是否已完成引导（用于决定登录后是否展示引导页）
func hasCompletedOnboarding() -> Bool {
    UserDefaults.standard.bool(forKey: onboardingCompletedKey)
}

#Preview {
    OnboardingView(onComplete: {})
}
