//
//  FeedbackStore.swift
//  PlotPlayer
//
//  Phase 2：专注/任务/阶段完成时的即时反馈（Toast 用）
//

import Foundation
import SwiftUI

/// 单次完成反馈内容（用于 Toast）
struct CompletionFeedback: Equatable {
    var xp: Int
    var stageRewardDescription: String?
    var stepsToFinalReward: Int?
}

@Observable
final class FeedbackStore {
    var currentToast: CompletionFeedback?
    private var dismissTask: _Concurrency.Task<Void, Never>?

    /// 显示完成反馈 Toast，约 2.5 秒后自动消失
    func showCompletionFeedback(xp: Int, stageReward: String?, stepsToFinalReward: Int?) {
        dismissTask?.cancel()
        currentToast = CompletionFeedback(
            xp: xp,
            stageRewardDescription: stageReward?.isEmpty == true ? nil : stageReward,
            stepsToFinalReward: stepsToFinalReward
        )
        dismissTask = _Concurrency.Task { @MainActor in
            try? await _Concurrency.Task.sleep(nanoseconds: 2_500_000_000)
            if !_Concurrency.Task.isCancelled {
                currentToast = nil
            }
        }
    }

    func dismissToast() {
        dismissTask?.cancel()
        currentToast = nil
    }
}
