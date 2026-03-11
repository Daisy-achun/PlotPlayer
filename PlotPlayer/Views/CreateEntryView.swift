//
//  CreateEntryView.swift
//  PlotPlayer
//
//  新建冒险入口：目标拆解 / 体验人生
//

import SwiftUI

struct CreateEntryView: View {
    @Binding var path: NavigationPath
    @Environment(\.dismiss) private var dismiss

    @State private var tappedOption: String?

    var body: some View {
        VStack(spacing: 16) {
            // 冒险家小羊视频：放在选择文案上方
            LoopingVideoView(name: "sheep_adventurer", shouldLoop: false)
                .frame(height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .padding(.horizontal)

            Text("选择你的冒险方式")
                .font(.title2.bold())
                .foregroundStyle(AppTheme.primaryText)
            Text("目标拆解将使命化为剧情，体验人生则根据标签生成专属剧本")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            VStack(spacing: 16) {
                Button {
                    tappedOption = "goal"
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        tappedOption = "goal"
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                        path.append(CreateNavStep.goalDecompose)
                    }
                } label: {
                    entryOptionCard(
                        title: "目标拆解",
                        desc: "填写你的使命，AI 将其拆解为剧情里程碑",
                        icon: "target",
                        isHighlighted: tappedOption == "goal"
                    )
                }
                .buttonStyle(.plain)

                Button {
                    tappedOption = "life"
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        tappedOption = "life"
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                        path.append(CreateNavStep.experienceLife)
                    }
                } label: {
                    entryOptionCard(
                        title: "体验人生",
                        desc: "选择小说标签，成为故事主角",
                        icon: "sparkles",
                        isHighlighted: tappedOption == "life"
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal)
        }
        .padding(.top, -8)
        .padding(.bottom, 32)
        .frame(maxWidth: .infinity)
        .background(AppTheme.background)
        .navigationTitle("新建冒险")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func entryOptionCard(title: String, desc: String, icon: String, isHighlighted: Bool) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(
                    LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primary.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Text(desc)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: AppTheme.radius)
                .fill(AppTheme.cardBackground)
                .shadow(color: .black.opacity(isHighlighted ? 0.18 : 0.08), radius: isHighlighted ? 14 : 8, x: 0, y: isHighlighted ? 8 : 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.radius)
                .stroke(isHighlighted ? AppTheme.primary : AppTheme.border, lineWidth: isHighlighted ? 1.5 : 1)
        )
        .scaleEffect(isHighlighted ? 0.97 : 1.0)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: isHighlighted)
    }
}

#Preview {
    NavigationStack {
        CreateEntryView(path: .constant(NavigationPath()))
            .environment(\.storyStore, StoryStore(authManager: AuthManager()))
    }
}
