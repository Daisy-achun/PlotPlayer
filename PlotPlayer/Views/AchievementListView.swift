//
//  AchievementListView.swift
//  PlotPlayer
//
//  全部专注成就列表
//

import SwiftUI
import UIKit

struct AchievementListView: View {
    @Environment(\.userProfileStore) private var userProfileStore
    @State private var expandedAchievement: Achievement?
    @Namespace private var badgeNamespace

    private var achievements: [Achievement] {
        userProfileStore.unlockedAchievements
    }

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("已获得的专注成就")
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)
                    Text("共获得 \(achievements.count) 枚徽章")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 24)], spacing: 24) {
                        ForEach(achievements) { a in
                            Button {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                    expandedAchievement = a
                                }
                            } label: {
                                badgeCell(achievement: a)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            .background(AppTheme.background)

            if let expanded = expandedAchievement {
                Color.black.opacity(0.55)
                    .ignoresSafeArea()
                    .transition(.opacity)
                VStack(spacing: 20) {
                    Rectangle()
                        .fill(Color.white.opacity(0.18))
                        .frame(width: 4, height: 40)
                        .cornerRadius(2)
                    VStack(spacing: 16) {
                        ZStack {
                            RoundedRectangle(cornerRadius: AppTheme.radius * 2)
                                .fill(AppTheme.cardBackground)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppTheme.radius * 2)
                                        .stroke(AppTheme.border, lineWidth: 1)
                                )
                            VStack(spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(AppTheme.secondaryBackground)
                                        .frame(width: 180, height: 180)
                                    if expanded.hasImageAsset, let name = expanded.imageName,
                                       let uiImage = BadgeImageCache.croppedBadge(named: name) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 172, height: 172)
                                            .clipShape(Circle())
                                            .matchedGeometryEffect(id: expanded.id, in: badgeNamespace)
                                    } else if let name = expanded.imageName {
                                        Image(name)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 172, height: 172)
                                            .clipShape(Circle())
                                            .matchedGeometryEffect(id: expanded.id, in: badgeNamespace)
                                    } else {
                                        Text(expanded.emoji)
                                            .font(.system(size: 80))
                                            .matchedGeometryEffect(id: expanded.id, in: badgeNamespace)
                                    }
                                }
                                Text(expanded.title)
                                    .font(.title3.bold())
                                    .foregroundStyle(AppTheme.primaryText)
                                Text(expanded.conditionDescription)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(24)
                        }
                        .frame(maxWidth: .infinity)

                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                expandedAchievement = nil
                            }
                        } label: {
                            Text("关闭")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.primary)
                    }
                    .padding(.horizontal, 32)
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .navigationTitle("专注成就")
        .navigationBarTitleDisplayMode(.inline)
    }

    // 单个勋章格子（供列表和放大动画复用）
    private func badgeCell(achievement: Achievement) -> some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(AppTheme.secondaryBackground)
                    .frame(width: 120, height: 120)
                if achievement.hasImageAsset, let name = achievement.imageName {
                    if let uiImage = BadgeImageCache.croppedBadge(named: name) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 116, height: 116)
                            .clipShape(Circle())
                            .matchedGeometryEffect(id: achievement.id, in: badgeNamespace)
                    } else {
                        Image(name)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 116, height: 116)
                            .clipShape(Circle())
                            .matchedGeometryEffect(id: achievement.id, in: badgeNamespace)
                    }
                } else {
                    Text(achievement.emoji)
                        .font(.system(size: 52))
                        .matchedGeometryEffect(id: achievement.id, in: badgeNamespace)
                }
            }
            Text(achievement.title)
                .font(.headline.bold())
                .multilineTextAlignment(.center)
                .foregroundStyle(AppTheme.primaryText)
            Text(achievement.conditionDescription)
                .font(.caption2)
                .multilineTextAlignment(.center)
                .foregroundStyle(AppTheme.mutedText)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
        .background(AppTheme.cardBackground)
    }
}

