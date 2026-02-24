//
//  Item.swift
//  PlotPlayer
//
//  Created by 阿纯 on 2026/2/24.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
