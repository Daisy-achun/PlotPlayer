//
//  Theme.swift
//  PlotPlayer
//
//  主题系统 · 自适应 Light/Dark · 品牌色 Indigo

import SwiftUI

enum AppTheme {
    // MARK: - Backgrounds (adaptive light/dark)
    static let background = Color(.systemBackground)
    static let cardBackground = Color(.systemBackground)
    static let secondaryBackground = Color(.secondarySystemGroupedBackground)

    // MARK: - Text (adaptive)
    static let primaryText = Color(.label)
    static let secondaryText = Color(.secondaryLabel)
    static let mutedText = Color(.tertiaryLabel)

    // MARK: - Brand / Interactive
    static let accent = Color(hex: "6366F1")
    static let accentLight = Color(hex: "A5B4FC")
    static let primary = Color(.label)
    static let accentInverse = Color.white

    // MARK: - Borders
    static let border = Color(.separator)
    static let borderStrong = Color(.opaqueSeparator)

    // MARK: - Badges
    static let badgeMain = Color(hex: "6366F1").opacity(0.1)
    static let badgeDaily = Color(hex: "6366F1").opacity(0.06)
    static let badgeRevenge = Color(hex: "EF4444").opacity(0.1)

    // MARK: - Status
    static let success = Color(hex: "22C55E")
    static let danger = Color(hex: "EF4444")
    static let warning = Color(hex: "F59E0B")

    // MARK: - Layout
    static let radius: CGFloat = 14
    static let radiusLg: CGFloat = 20

    // MARK: - Shadow
    static let cardShadow = Color.black.opacity(0.06)
}

// MARK: - Card Style Modifier

struct CardModifier: ViewModifier {
    var hasShadow: Bool = true
    func body(content: Content) -> some View {
        content
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
            .shadow(color: hasShadow ? AppTheme.cardShadow : .clear, radius: 8, x: 0, y: 2)
    }
}

extension View {
    func cardStyle(shadow: Bool = true) -> some View {
        modifier(CardModifier(hasShadow: shadow))
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
