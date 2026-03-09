//
//  WishlistStore.swift
//  PlotPlayer
//
//  愿望清单商店：按用户存储，支持添加/删除/列表
//

import Foundation
import SwiftUI

@Observable
final class WishlistStore {
    private let authManager: AuthManager
    private let baseKey = "wishlist_v1"
    private(set) var items: [WishlistItem] = []

    init(authManager: AuthManager) {
        self.authManager = authManager
        reload()
    }

    private func storageKey() -> String? {
        guard let uid = authManager.currentUserId else { return nil }
        return "\(baseKey)_\(uid)"
    }

    func reload() {
        guard let key = storageKey(),
              let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([WishlistItem].self, from: data) else {
            items = []
            return
        }
        items = decoded
    }

    private func save() {
        guard let key = storageKey(), let data = try? JSONEncoder().encode(items) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    func addItem(name: String, price: Int, imageData: Data? = nil) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, price > 0 else { return }
        items.append(WishlistItem(name: trimmed, price: price, imageData: imageData))
        save()
    }

    func removeItem(id: String) {
        items.removeAll { $0.id == id }
        save()
    }
}
