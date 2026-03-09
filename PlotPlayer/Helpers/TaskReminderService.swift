//
//  TaskReminderService.swift
//  PlotPlayer
//
//  任务提醒：请求权限并调度本地通知
//

import Foundation
import UserNotifications

enum TaskReminderService {
    /// 请求通知权限
    static func requestAuthorization(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async { completion(granted) }
        }
    }

    /// 调度单次提醒：date 为建议日期，time 为 "HH:mm" 或 nil（默认 09:00）
    static func scheduleReminder(taskId: String, title: String, date: Date, time: String?) {
        let content = UNMutableNotificationContent()
        content.title = "专注羊"
        content.body = "该做任务了：\(title)"
        content.sound = .default

        var comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        if let t = time?.split(separator: ":"), t.count >= 2, let h = Int(t[0]), let m = Int(t[1]) {
            comps.hour = h
            comps.minute = m
        } else {
            comps.hour = 9
            comps.minute = 0
        }
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(identifier: "task_\(taskId)", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    /// 取消该任务的提醒
    static func cancelReminder(taskId: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["task_\(taskId)"])
    }
}
