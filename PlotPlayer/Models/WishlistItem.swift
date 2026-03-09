//
//  WishlistItem.swift
//  PlotPlayer
//
//  愿望清单商店：用户录入想买的东西/想做的娱乐，用专注币兑换
//

import Foundation

struct WishlistItem: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var price: Int // 专注币
    /// 奖励图片（用户从相册选择后持久化），为 nil 时使用占位插画
    var imageData: Data?

    init(id: String = UUID().uuidString, name: String, price: Int, imageData: Data? = nil) {
        self.id = id
        self.name = name
        self.price = price
        self.imageData = imageData
    }
}
