//
//  OnboardingView.swift
//  PlotPlayer
//
//  专注羊 - 引导页（参考专注类 App 风格，小羊 IP）
//

import SwiftUI

private let onboardingCompletedKey = "onboarding_completed_v1"

enum OnboardingStep: Int, CaseIterable {
    case welcome = 0
    case question
    case scenario
    case ready
}

struct OnboardingView: View {
    let onComplete: () -> Void
    @State private var currentStep: OnboardingStep = .welcome

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 进度条
                progressBar
                    .padding(.top, 8)
                    .padding(.horizontal, 24)

                TabView(selection: $currentStep) {
                    welcomePage.tag(OnboardingStep.welcome)
                    questionPage.tag(OnboardingStep.question)
                    scenarioPage.tag(OnboardingStep.scenario)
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
                let step = OnboardingStep(rawValue: i)!
                RoundedRectangle(cornerRadius: 2)
                    .fill(currentStep.rawValue >= i ? Color.black : Color.black.opacity(0.25))
                    .frame(height: 4)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    // MARK: - 第 1 页：欢迎
    private var welcomePage: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 16) {
                Image("SheepWelcome")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 88, height: 88)
                    .grayscale(1)
                    .contrast(1.8)
                Text("欢迎加入专注羊")
                    .font(.title.bold())
                    .foregroundStyle(.black)
                Text("完成专注任务")
                    .font(.title2)
                    .foregroundStyle(.black.opacity(0.9))
                Text("解锁更多故事剧情")
                    .font(.title2)
                    .foregroundStyle(.black.opacity(0.9))
            }
            Spacer()
            ctaButton("开始") {
                currentStep = .question
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }

    // MARK: - 第 2 页：问题
    private var questionPage: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 16) {
                Image("SheepThinking")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 72)
                    .grayscale(1)
                    .contrast(1.8)
                VStack(spacing: 12) {
                    Text("你是否经常感到")
                        .font(.title2)
                        .foregroundStyle(.black)
                    Text("难以专注？")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(.black)
                }
            }
            .padding(.horizontal, 32)
            Spacer()
            ctaButton("是的，经常！") {
                currentStep = .scenario
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }

    // MARK: - 第 3 页：选择专注场景
    private var scenarioPage: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("选择专注场景")
                        .font(.title2.bold())
                        .foregroundStyle(.black)
                    Image("SheepFocusing")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                        .grayscale(1)
                        .contrast(1.8)
                }
                Text("选择专注场景将有助于跟踪数据，专注完成即可解锁故事剧情")
                    .font(.subheadline)
                    .foregroundStyle(.black.opacity(0.7))
            }
            .padding(.horizontal, 24)
            .padding(.top, 32)
            .padding(.bottom, 24)

            ScrollView {
                FlowLayout(spacing: 12) {
                    scenarioPill("学习", icon: "brain.head.profile")
                    scenarioPill("写作", icon: "pencil")
                    scenarioPill("阅读", icon: "book.fill")
                    scenarioPill("专注", icon: "target")
                    scenarioPill("冥想", icon: "leaf.fill")
                    scenarioPill("锻炼", icon: "figure.run")
                    scenarioPill("设计", icon: "ruler")
                    scenarioPill("写代码", icon: "chevron.left.forwardslash.chevron.right")
                }
                .padding(.horizontal, 24)
            }

            ctaButton("继续") {
                currentStep = .ready
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 48)
        }
    }

    private func scenarioPill(_ title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.subheadline)
            Text(title)
                .font(.subheadline)
        }
        .foregroundStyle(.black.opacity(0.9))
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.black.opacity(0.08))
        .clipShape(Capsule())
    }

    // MARK: - 第 4 页：准备就绪
    private var readyPage: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 24) {
                Image("SheepFocusing")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 88, height: 88)
                    .grayscale(1)
                    .contrast(1.8)
                Text("专注羊陪你")
                    .font(.title.bold())
                    .foregroundStyle(.black)
                Text("完成专注任务")
                    .font(.body)
                    .foregroundStyle(.black.opacity(0.85))
                Text("解锁更多故事剧情")
                    .font(.subheadline)
                    .foregroundStyle(.black.opacity(0.7))
            }
            .padding(.horizontal, 32)
            Spacer()
            ctaButton("开始专注之旅") {
                completeOnboarding()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }

    private func ctaButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
        }
        .background(Color.black)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: onboardingCompletedKey)
        onComplete()
    }
}

/// 是否已完成引导（用于决定登录后是否展示引导页）
func hasCompletedOnboarding() -> Bool {
    UserDefaults.standard.bool(forKey: onboardingCompletedKey)
}

#Preview {
    OnboardingView(onComplete: {})
}
