//
//  ImageGeneratorService.swift
//  PlotPlayer
//
//  文生图 - 支持智谱 GLM（glm-image）或火山方舟 Ark（Seedream）
//

import Foundation

enum ImageGeneratorService {

    /// 优先使用智谱（zhipu）或火山方舟（ark）
    private static var imageProvider: String {
        SecretsLoader.string(forKey: "ImageProvider")
            ?? (SecretsLoader.string(forKey: "GLM5APIKey") != nil ? "zhipu" : "ark")
    }

    private static var zhipuApiKey: String? { SecretsLoader.string(forKey: "GLM5APIKey") }
    private static var arkApiKey: String? { SecretsLoader.string(forKey: "ArkImageAPIKey") }

    /// 是否已配置任意图片生成 API
    static var isConfigured: Bool {
        if imageProvider == "zhipu" { return zhipuApiKey != nil }
        return arkApiKey != nil
    }

    static func buildImagePrompt(location: String, genre: StoryGenre) -> String {
        let base = "\(location)。"
        switch genre {
        case .magicAcademy:
            return "\(base)银月学院，魔法学院风格，哥特式古堡、高耸尖塔、月光洒落、魔法光芒、古老魔法阵、悬浮书本与水晶球，奇幻插画风格，氛围神秘优雅，无人物特写。"
        case .wuxia:
            return "\(base)武侠江湖场景，山水竹林、古代楼阁、剑器悬壁、江湖气息，中国水墨画与工笔结合风格，云雾缭绕、意境悠远，无人物特写。"
        case .historical:
            return "\(base)古代宫廷或历史场景，红墙金瓦、雕梁画栋、古典建筑、历史氛围，中国古典画风格，庄重典雅，无人物特写。"
        case .urbanRomance:
            if location.contains("温馨") || location.contains("小城") || location.contains("咖啡") || location.contains("书店") {
                return "\(base)温馨小城街景，阳光洒落、咖啡馆、书店、公园绿植，暖色调，治愈系插画风格，氛围温馨舒适，无人物特写。"
            }
            if location.contains("校园") || location.contains("大学") {
                return "\(base)校园场景，教学楼、图书馆、梧桐树，青春校园风格，阳光明媚，无人物特写。"
            }
            return "\(base)中国都市商业场景，高楼大厦、玻璃幕墙、雨夜灯光、写字楼或集团内部，电影感构图，氛围感强，无人物特写，写实摄影风格。"
        }
    }

    /// 展示框比例：宽约 390pt，高 140pt，约 2.8:1；生成 16:9 横图以减少裁剪
    static let displayAspectRatio: (width: Int, height: Int) = (1728, 960)  // 16:9 横图

    /// 生成地点配图，返回 Base64；按展示框比例生成 16:9 横图，避免裁剪丢失
    /// 智谱失败时自动尝试火山方舟
    static func generateLocationImage(location: String, genre: StoryGenre = .urbanRomance) async -> String? {
        let prompt = buildImagePrompt(location: location, genre: genre)
        if imageProvider == "zhipu", let key = zhipuApiKey, !key.isEmpty {
            if let result = await generateWithZhipu(prompt: prompt, apiKey: key) { return result }
            if let arkKey = arkApiKey, !arkKey.isEmpty {
                return await generateWithArk(prompt: prompt, apiKey: arkKey)
            }
        }
        if let key = arkApiKey, !key.isEmpty {
            return await generateWithArk(prompt: prompt, apiKey: key)
        }
        return nil
    }

    // MARK: - 智谱 glm-image

    private static func generateWithZhipu(prompt: String, apiKey: String) async -> String? {
        let url = URL(string: "https://open.bigmodel.cn/api/paas/v4/images/generations")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        let sizeStr = "\(displayAspectRatio.width)x\(displayAspectRatio.height)"
        // glm-image 仅支持 quality: "hd"，传 standard 可能导致请求失败
        let body: [String: Any] = [
            "model": "glm-image",
            "prompt": prompt,
            "size": sizeStr,
            "quality": "hd"
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            #if DEBUG
            if statusCode != 200 {
                print("[ImageGenerator] 智谱 HTTP \(statusCode): \(String(data: data, encoding: .utf8)?.prefix(400) ?? "")")
            }
            #endif
            guard statusCode == 200 else {
                if let err = (try? JSONSerialization.jsonObject(with: data) as? [String: Any])?["error"] as? [String: Any],
                   let msg = err["message"] as? String {
                    #if DEBUG
                    print("[ImageGenerator] 智谱错误: \(msg)")
                    #endif
                }
                return nil
            }
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            let dataArray = json?["data"] as? [[String: Any]]
            let first = dataArray?.first
            let urlStr = (first?["file_url"] as? String).flatMap { $0.isEmpty ? nil : $0 }
                ?? (first?["url"] as? String).flatMap { $0.isEmpty ? nil : $0 }
            if let urlStr = urlStr {
                return await fetchImageAsBase64(url: urlStr)
            }
            #if DEBUG
            print("[ImageGenerator] 智谱返回无 url，原始: \(String(data: data, encoding: .utf8)?.prefix(300) ?? "")")
            #endif
            return nil
        } catch {
            #if DEBUG
            print("[ImageGenerator] 智谱请求失败: \(error.localizedDescription)")
            #endif
            return nil
        }
    }

    // MARK: - 火山方舟 Ark

    private static var arkModelName: String {
        SecretsLoader.string(forKey: "ArkImageModel")
            ?? "doubao-seedream-3-0-t2i-250415"
    }

    private static func generateWithArk(prompt: String, apiKey: String) async -> String? {
        let url = URL(string: "https://ark.cn-beijing.volces.com/api/v3/images/generations")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        let sizeStr = "\(displayAspectRatio.width)x\(displayAspectRatio.height)"
        let body: [String: Any] = [
            "model": arkModelName,
            "prompt": prompt,
            "n": 1,
            "size": sizeStr,
            "response_format": "b64_json"
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            #if DEBUG
            if statusCode != 200 {
                print("[ImageGenerator] Ark HTTP \(statusCode): \(String(data: data, encoding: .utf8)?.prefix(500) ?? "")")
            }
            #endif
            guard statusCode == 200 else { return nil }
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            let dataArray = json?["data"] as? [[String: Any]]
            let first = dataArray?.first
            if let base64 = first?["b64_json"] as? String { return base64 }
            if let urlStr = first?["url"] as? String, !urlStr.isEmpty {
                return await fetchImageAsBase64(url: urlStr)
            }
            return nil
        } catch {
            #if DEBUG
            print("[ImageGenerator] Ark 请求失败: \(error.localizedDescription)")
            #endif
            return nil
        }
    }

    private static func fetchImageAsBase64(url: String) async -> String? {
        guard let url = URL(string: url) else { return nil }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return data.base64EncodedString()
        } catch {
            #if DEBUG
            print("[ImageGenerator] 下载图片失败: \(error.localizedDescription)")
            #endif
            return nil
        }
    }
}
