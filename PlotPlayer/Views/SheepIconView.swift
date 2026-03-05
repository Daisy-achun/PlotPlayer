//
//  SheepIconView.swift
//  PlotPlayer
//
//  专注羊 - 线条风格小羊 IP（与 App 图标一致，不同动作与表情）
//

import SwiftUI

/// 小羊姿态：欢迎、思考、专注、成功、失败
enum SheepPose {
    case welcome   // 挥手欢迎，开心
    case thinking  // 思考状，好奇
    case focusing  // 专注阅读
    case success   // 庆祝，跳跃
    case failed    // 沮丧，低头
}

struct SheepIconView: View {
    var pose: SheepPose = .welcome
    var size: CGFloat = 80
    var color: Color = .primary

    var body: some View {
        Canvas { context, canvasSize in
            var ctx = context
            let s = min(canvasSize.width, canvasSize.height) / size
            if s != 1 {
                ctx.scaleBy(x: s, y: s)
            }
            drawSheep(context: &ctx, size: size, color: color)
        }
        .frame(width: size, height: size)
    }

    private func drawSheep(context: inout GraphicsContext, size: CGFloat, color: Color) {
        let w = size
        let h = size
        let lw = max(1.5, size / 40)

        var bodyOffsetY: CGFloat = 0
        var headTilt: CGFloat = 0
        switch pose {
        case .welcome: break
        case .thinking: bodyOffsetY = 2; headTilt = -5
        case .focusing: break
        case .success: bodyOffsetY = -8
        case .failed: bodyOffsetY = 4; headTilt = 8
        }

        // 身体
        var bodyPath = Path()
        let bodyRect = CGRect(x: w * 0.15, y: h * 0.35 + bodyOffsetY * 0.5, width: w * 0.7, height: h * 0.45)
        bodyPath.addEllipse(in: bodyRect)
        context.stroke(bodyPath, with: .color(color), lineWidth: lw)

        // 羊毛弧线
        for i in 0..<3 {
            let y = bodyRect.midY + CGFloat(i - 1) * bodyRect.height * 0.25
            var arcPath = Path()
            arcPath.addArc(center: CGPoint(x: bodyRect.midX, y: y), radius: bodyRect.width * 0.35,
                          startAngle: .degrees(54), endAngle: .degrees(126), clockwise: false)
            context.stroke(arcPath, with: .color(color), lineWidth: lw * 0.8)
        }

        // 头部（带倾斜，用 context 副本以隔离变换）
        var headCtx = context
        headCtx.translateBy(x: w/2, y: h * 0.28)
        headCtx.rotate(by: .degrees(headTilt))
        headCtx.translateBy(x: -w/2, y: -h * 0.28)

        let headRect = CGRect(x: w * 0.28, y: h * 0.08, width: w * 0.44, height: h * 0.38)
        var headPath = Path()
        headPath.addEllipse(in: headRect)
        headCtx.stroke(headPath, with: .color(color), lineWidth: lw)

        // 耳朵
        var earPath = Path()
        earPath.addArc(center: CGPoint(x: headRect.minX + w*0.08, y: headRect.minY + h*0.08),
                      radius: w * 0.06, startAngle: .degrees(90), endAngle: .degrees(216), clockwise: false)
        headCtx.stroke(earPath, with: .color(color), lineWidth: lw)
        earPath = Path()
        earPath.addArc(center: CGPoint(x: headRect.maxX - w*0.08, y: headRect.minY + h*0.08),
                      radius: w * 0.06, startAngle: .degrees(144), endAngle: .degrees(270), clockwise: false)
        headCtx.stroke(earPath, with: .color(color), lineWidth: lw)

        // 面部
        drawFace(context: &headCtx, headRect: headRect, pose: pose, size: size, color: color, lw: lw)

        // 姿态附加
        drawPoseExtras(context: &context, pose: pose, size: size, color: color, lw: lw)
    }

    private func drawFace(context: inout GraphicsContext, headRect: CGRect, pose: SheepPose, size: CGFloat, color: Color, lw: CGFloat) {
        let w = size
        let h = size
        let eyeY = headRect.midY - h * 0.02
        let eyeSpacing = w * 0.12
        let eyeR = w * 0.03

        switch pose {
        case .welcome:
            var p = Path()
            p.addEllipse(in: CGRect(x: headRect.midX - eyeSpacing - eyeR, y: eyeY - eyeR, width: eyeR*2, height: eyeR*2))
            p.addEllipse(in: CGRect(x: headRect.midX + eyeSpacing - eyeR, y: eyeY - eyeR, width: eyeR*2, height: eyeR*2))
            context.fill(p, with: .color(color))
            p = Path()
            p.addArc(center: CGPoint(x: headRect.midX, y: eyeY + h*0.08), radius: w*0.08,
                    startAngle: .degrees(36), endAngle: .degrees(144), clockwise: false)
            context.stroke(p, with: .color(color), lineWidth: lw)
        case .thinking:
            var p = Path()
            p.addEllipse(in: CGRect(x: headRect.midX - eyeSpacing - eyeR, y: eyeY - eyeR, width: eyeR*2, height: eyeR*2))
            p.addEllipse(in: CGRect(x: headRect.midX + eyeSpacing - eyeR, y: eyeY - eyeR, width: eyeR*2, height: eyeR*2))
            context.fill(p, with: .color(color))
            p = Path()
            p.addEllipse(in: CGRect(x: headRect.midX - w*0.04, y: eyeY + h*0.06, width: w*0.08, height: h*0.06))
            context.stroke(p, with: .color(color), lineWidth: lw)
        case .focusing:
            var p = Path()
            p.addRect(CGRect(x: headRect.midX - eyeSpacing - w*0.03, y: eyeY - 1, width: w*0.06, height: 2))
            p.addRect(CGRect(x: headRect.midX + eyeSpacing - w*0.03, y: eyeY - 1, width: w*0.06, height: 2))
            context.stroke(p, with: .color(color), lineWidth: lw)
            p = Path()
            p.move(to: CGPoint(x: headRect.midX - w*0.06, y: eyeY + h*0.1))
            p.addLine(to: CGPoint(x: headRect.midX + w*0.06, y: eyeY + h*0.1))
            context.stroke(p, with: .color(color), lineWidth: lw)
        case .success:
            var p = Path()
            p.addArc(center: CGPoint(x: headRect.midX - eyeSpacing, y: eyeY), radius: eyeR, startAngle: .degrees(54), endAngle: .degrees(126), clockwise: false)
            context.stroke(p, with: .color(color), lineWidth: lw)
            p = Path()
            p.addArc(center: CGPoint(x: headRect.midX + eyeSpacing, y: eyeY), radius: eyeR, startAngle: .degrees(54), endAngle: .degrees(126), clockwise: false)
            context.stroke(p, with: .color(color), lineWidth: lw)
            p = Path()
            p.addArc(center: CGPoint(x: headRect.midX, y: eyeY + h*0.1), radius: w*0.1, startAngle: .degrees(18), endAngle: .degrees(162), clockwise: false)
            context.stroke(p, with: .color(color), lineWidth: lw)
        case .failed:
            var p = Path()
            p.addEllipse(in: CGRect(x: headRect.midX - eyeSpacing - eyeR, y: eyeY - eyeR, width: eyeR*2, height: eyeR*2))
            p.addEllipse(in: CGRect(x: headRect.midX + eyeSpacing - eyeR, y: eyeY - eyeR, width: eyeR*2, height: eyeR*2))
            context.fill(p, with: .color(color))
            p = Path()
            p.addArc(center: CGPoint(x: headRect.midX, y: eyeY + h*0.14), radius: w*0.08,
                    startAngle: .degrees(144), endAngle: .degrees(216), clockwise: false)
            context.stroke(p, with: .color(color), lineWidth: lw)
        }
    }

    private func drawPoseExtras(context: inout GraphicsContext, pose: SheepPose, size: CGFloat, color: Color, lw: CGFloat) {
        let w = size
        let h = size

        switch pose {
        case .welcome:
            var p = Path()
            p.move(to: CGPoint(x: w * 0.78, y: h * 0.18))
            p.addQuadCurve(to: CGPoint(x: w * 0.92, y: h * 0.08), control: CGPoint(x: w * 0.88, y: h * 0.22))
            context.stroke(p, with: .color(color), lineWidth: lw)
        case .thinking:
            var p = Path()
            p.addArc(center: CGPoint(x: w * 0.82, y: h * 0.02), radius: w * 0.06, startAngle: .degrees(54), endAngle: .degrees(270), clockwise: false)
            p.move(to: CGPoint(x: w * 0.82, y: h * 0.12))
            p.addLine(to: CGPoint(x: w * 0.82, y: h * 0.18))
            context.stroke(p, with: .color(color), lineWidth: lw)
        case .focusing:
            let bookRect = CGRect(x: w * 0.2, y: h * 0.5, width: w * 0.6, height: h * 0.25)
            var p = Path()
            p.addRect(bookRect)
            p.move(to: CGPoint(x: bookRect.midX, y: bookRect.minY))
            p.addLine(to: CGPoint(x: bookRect.midX, y: bookRect.maxY))
            context.stroke(p, with: .color(color), lineWidth: lw)
        case .success:
            for i in 0..<4 {
                let a = CGFloat(i) * 90 + 45
                let r: CGFloat = 12
                var p = Path()
                p.move(to: CGPoint(x: w/2, y: h * 0.05))
                p.addLine(to: CGPoint(x: w/2 + cos(a * .pi / 180) * r, y: h * 0.05 + sin(a * .pi / 180) * r))
                context.stroke(p, with: .color(color), lineWidth: lw)
            }
        case .failed:
            break
        }
    }
}

#Preview("Sheep Poses") {
    VStack(spacing: 24) {
        HStack(spacing: 16) {
            SheepIconView(pose: .welcome, size: 60)
            SheepIconView(pose: .thinking, size: 60)
        }
        HStack(spacing: 16) {
            SheepIconView(pose: .focusing, size: 60)
            SheepIconView(pose: .success, size: 60)
            SheepIconView(pose: .failed, size: 60)
        }
    }
    .padding()
}
