//
//  HeatmapGridView.swift
//  PlotPlayer
//
//  专注热力图：近 N 天每日方块，颜色深浅表示专注分钟数
//

import SwiftUI

struct HeatmapGridView: View {
    /// (dateString, focusMinutes)，从旧到新
    let data: [(String, Int)]

    private let columns = 7
    private let maxMinutesForColor: Int = 60

    var body: some View {
        let rows = (data.count + columns - 1) / columns
        VStack(spacing: 4) {
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(0..<columns, id: \.self) { col in
                        let idx = row * columns + col
                        if idx < data.count {
                            cell(minutes: data[idx].1)
                        } else {
                            Color.clear
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                }
            }
        }
    }

    private func cell(minutes: Int) -> some View {
        let intensity = min(1.0, Double(minutes) / Double(maxMinutesForColor))
        let color = minutes == 0
            ? AppTheme.secondaryBackground
            : AppTheme.primary.opacity(0.2 + 0.6 * intensity)
        return RoundedRectangle(cornerRadius: 3)
            .fill(color)
            .aspectRatio(1, contentMode: .fit)
    }
}

#Preview {
    HeatmapGridView(data: (0..<35).map { i in ("2025-01-\(01 + i)", i * 2) })
        .padding()
}
