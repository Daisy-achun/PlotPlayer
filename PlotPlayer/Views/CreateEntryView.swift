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

    var body: some View {
        VStack(spacing: 24) {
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
                    DispatchQueue.main.async {
                        path.append(CreateNavStep.goalDecompose)
                    }
                } label: {
                    entryOptionCard(
                        title: "目标拆解",
                        desc: "填写你的使命，AI 将其拆解为剧情里程碑",
                        icon: "target"
                    )
                }
                .buttonStyle(.plain)

                Button {
                    DispatchQueue.main.async {
                        path.append(CreateNavStep.experienceLife)
                    }
                } label: {
                    entryOptionCard(
                        title: "体验人生",
                        desc: "选择小说标签，成为故事主角",
                        icon: "sparkles"
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity)
        .background(AppTheme.background)
        .navigationTitle("新建冒险")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func entryOptionCard(title: String, desc: String, icon: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title)
                .foregroundStyle(AppTheme.primary)
                .frame(width: 48, height: 48)
                .background(AppTheme.primary.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Text(desc)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
        }
        .padding()
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }
}

#Preview {
    NavigationStack {
        CreateEntryView(path: .constant(NavigationPath()))
            .environment(\.storyStore, StoryStore(authManager: AuthManager()))
    }
}
