//
//  SecretsLoader.swift
//  PlotPlayer
//
//  从 Secrets.plist 读取 API Key
//

import Foundation

enum SecretsLoader {
    private static var plist: [String: Any]? = {
        guard let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist") else {
            #if DEBUG
            print("[SecretsLoader] Secrets.plist 未找到，请确认已加入 Target Copy Bundle Resources")
            #endif
            return nil
        }
        guard let data = try? Data(contentsOf: url) else { return nil }
        guard let dict = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any] else {
            return nil
        }
        return dict
    }()

    static func string(forKey key: String) -> String? {
        let val = plist?[key] as? String
        let trimmed = val?.trimmingCharacters(in: .whitespacesAndNewlines)
        return (trimmed?.isEmpty == false) ? trimmed : nil
    }

    static var isPlistLoaded: Bool { plist != nil }
}
