//
//  Theme.swift
//  PlotPlayer
//
//  黑白简约风 · 对标原项目 quest-life-schedule（Apple 官网风格）
//

import SwiftUI

enum AppTheme {
    // 背景（与原项目 index.css 一致）
    static let background = Color(hex: "ffffff")           // --bg-primary
    static let cardBackground = Color(hex: "ffffff")       // --bg-card
    static let secondaryBackground = Color(hex: "f5f5f7")  // --bg-secondary

    // 文字
    static let primaryText = Color(hex: "1d1d1f")          // --text-primary
    static let secondaryText = Color(hex: "6e6e73")        // --text-secondary
    static let mutedText = Color(hex: "86868b")            // --text-muted

    // 强调色 / 按钮（黑白：主色=黑，反色=白）
    static let primary = Color(hex: "1d1d1f")             // --accent / 按钮背景
    static let accentInverse = Color(hex: "ffffff")        // --accent-inverse / 按钮文字

    // 边框
    static let border = Color.black.opacity(0.06)         // --border-color
    static let borderStrong = Color.black.opacity(0.12)   // --border-strong

    // 徽章（原项目 badge-main / badge-daily / badge-revenge）
    static let badgeMain = Color.black.opacity(0.08)
    static let badgeDaily = Color.black.opacity(0.06)
    static let badgeRevenge = Color.black.opacity(0.1)

    // 成功/失败仅用灰度区分（原项目无彩色）
    static let success = Color(hex: "1d1d1f")
    static let danger = Color(hex: "6e6e73")

    static let radius: CGFloat = 12   // --radius-md
    static let radiusLg: CGFloat = 16 // --radius-lg
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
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
