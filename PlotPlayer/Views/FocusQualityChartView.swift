//
//  FocusQualityChartView.swift
//  PlotPlayer
//
//  专注质量趋势曲线图（近 7 天）
//

import SwiftUI

struct FocusQualityPoint: Identifiable {
    let id = UUID()
    let date: String  // "M/d"
    let quality: Double
}

/// 近 7 天专注质量数据（可与本地专注记录对接，此处先使用模拟）
func mockFocusQualityData() -> [FocusQualityPoint] {
    let calendar = Calendar.current
    let quality: [Double] = [72, 78, 75, 85, 82, 88, 92]
    return (0..<7).map { i in
        let d = calendar.date(byAdding: .day, value: -6 + i, to: Date()) ?? Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return FocusQualityPoint(date: formatter.string(from: d), quality: quality[i])
    }
}

struct FocusQualityChartView: View {
    var data: [FocusQualityPoint] = mockFocusQualityData()
    var height: CGFloat = 120

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let maxQ = (data.map(\.quality).max() ?? 100) + 5
            let minQ = (data.map(\.quality).min() ?? 0) - 5
            let range = maxQ - minQ
            let stepX = data.count > 1 ? w / CGFloat(data.count - 1) : w
            let points: [(CGPoint, FocusQualityPoint)] = data.enumerated().map { i, p in
                let x = CGFloat(i) * stepX
                let y = h - CGFloat((p.quality - minQ) / range) * h
                return (CGPoint(x: x, y: y), p)
            }
            ZStack(alignment: .topLeading) {
                // 填充区域
                if !points.isEmpty {
                    Path { path in
                        path.move(to: CGPoint(x: points[0].0.x, y: h))
                        path.addLine(to: points[0].0)
                        for i in 1..<points.count {
                            path.addLine(to: points[i].0)
                        }
                        path.addLine(to: CGPoint(x: points.last!.0.x, y: h))
                        path.closeSubpath()
                    }
                    .fill(AppTheme.primary.opacity(0.12))
                    // 折线
                    Path { path in
                        path.move(to: points[0].0)
                        for i in 1..<points.count {
                            path.addLine(to: points[i].0)
                        }
                    }
                    .stroke(AppTheme.primary, lineWidth: 2)
                }
            }
        }
        .frame(height: height)
    }
}

/// 周专注时长柱状图（data: 日期标签, 分钟数），点击柱状显示具体分钟数
struct WeeklyFocusBarChartView: View {
    var data: [(String, Int)] = []
    var barColor = AppTheme.primary
    var maxBarHeight: CGFloat = 80
    @State private var tappedMessage: String?

    var body: some View {
        let maxMins = max(data.map(\.1).max() ?? 1, 1)
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(Array(data.enumerated()), id: \.offset) { _, item in
                Button {
                    tappedMessage = "\(item.0)：\(item.1) 分钟"
                } label: {
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(barColor)
                            .frame(height: max(4, CGFloat(item.1) / CGFloat(maxMins) * maxBarHeight))
                        Text(item.0)
                            .font(.system(size: 10))
                            .foregroundStyle(AppTheme.mutedText)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .alert("专注时长", isPresented: Binding(
            get: { tappedMessage != nil },
            set: { if !$0 { tappedMessage = nil } }
        )) {
            Button("确定", role: .cancel) { tappedMessage = nil }
        } message: {
            Text(tappedMessage ?? "")
        }
    }
}

#Preview {
    VStack(alignment: .leading) {
        Text("专注质量趋势")
            .font(.caption)
            .foregroundStyle(AppTheme.mutedText)
        FocusQualityChartView()
            .padding(.horizontal)
    }
    .padding()
}
