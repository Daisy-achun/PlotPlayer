//
//  LLMService.swift
//  PlotPlayer
//
//  通用 LLM 调用 - 智谱 GLM API（OpenAI 兼容）
//

import Foundation

enum LLMService {
    private static let baseURL = "https://open.bigmodel.cn/api/paas/v4/chat/completions"

    /// API Key：从 Secrets.plist 的 GLM5APIKey 读取（智谱开放平台 open.bigmodel.cn）
    private static var apiKey: String? {
        SecretsLoader.string(forKey: "GLM5APIKey")
    }

    /// 是否已配置 API Key
    static var isConfigured: Bool {
        guard let key = apiKey else { return false }
        return !key.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// 带超时的 URLSession 配置（60秒超时）
    private static var urlSession: URLSession {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 60  // 请求超时60秒
        config.timeoutIntervalForResource = 120  // 资源超时120秒
        return URLSession(configuration: config)
    }

    /// 智谱 API 使用 OpenAI 兼容的 response 格式
    struct ChatResponse: Decodable {
        let choices: [Choice]?
        let error: ErrorDetail?

        struct Choice: Decodable {
            let message: Message?

            struct Message: Decodable {
                let content: String?
            }
        }

        struct ErrorDetail: Decodable {
            let code: String?
            let message: String?
        }
    }

    /// 调用智谱 GLM 对话接口，返回助手回复文本
    /// 默认使用 glm-4-flash（快速），可改为 glm-4、glm-5 等
    static func chat(systemPrompt: String, userPrompt: String, model: String = "glm-4-flash", maxTokens: Int = 1500) async throws -> String {
        guard let key = apiKey, !key.isEmpty else {
            throw LLMError.apiKeyNotConfigured
        }

        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": userPrompt]
            ],
            "max_tokens": maxTokens,
            "temperature": 0.8
        ] as [String: Any]

        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        request.timeoutInterval = 60  // 单个请求60秒超时

        let (data, response) = try await urlSession.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw LLMError.httpError(statusCode: -1)
        }
        #if DEBUG
        if http.statusCode != 200 {
            let bodyStr = String(data: data, encoding: .utf8) ?? ""
            print("[LLMService] HTTP \(http.statusCode): \(bodyStr.prefix(400))")
        }
        #endif
        guard http.statusCode == 200 else {
            throw LLMError.httpError(statusCode: http.statusCode)
        }

        let decoded = try JSONDecoder().decode(ChatResponse.self, from: data)
        if let err = decoded.error {
            throw LLMError.apiError(code: err.code ?? "unknown", message: err.message ?? "未知错误")
        }
        guard let content = decoded.choices?.first?.message?.content, !content.isEmpty else {
            throw LLMError.emptyResponse
        }
        return content
    }
}

enum LLMError: Error, LocalizedError {
    case apiKeyNotConfigured
    case httpError(statusCode: Int)
    case apiError(code: String, message: String)
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .apiKeyNotConfigured: return "LLM API Key 未配置"
        case .httpError(let code): return "HTTP 错误: \(code)"
        case .apiError(let code, let msg): return "API 错误 (\(code)): \(msg)"
        case .emptyResponse: return "API 返回空内容"
        }
    }
}
