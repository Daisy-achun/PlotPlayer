//
//  AchievementDetailView.swift
//  PlotPlayer
//
//  点击勋章后的放大展示页
//

import SwiftUI
import UIKit

struct AchievementDetailView: View {
    let achievement: Achievement
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(AppTheme.cardBackground)
                            .frame(width: 180, height: 180)
                        badgeImage
                            .frame(width: 170, height: 170)
                    }
                    Text(achievement.title)
                        .font(.title3.bold())
                        .foregroundStyle(AppTheme.primaryText)
                    Text(achievement.conditionDescription)
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 24)

                Button {
                    dismiss()
                } label: {
                    Text("知道了")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
            }
            .padding(24)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius * 2))
            .shadow(radius: 30)
            .padding(.horizontal, 32)
        }
    }

    @ViewBuilder
    private var badgeImage: some View {
        if achievement.hasImageAsset, let name = achievement.imageName {
            if let uiImage = UIImage(named: name)?.croppedToContent() {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .clipShape(Circle())
            } else {
                Image(name)
                    .resizable()
                    .scaledToFit()
                    .clipShape(Circle())
            }
        } else {
            Text(achievement.emoji)
                .font(.system(size: 80))
        }
    }
}

