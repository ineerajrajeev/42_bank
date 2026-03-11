//
//  ModelClient.swift
//  42 Bank
//

import Foundation

@Observable
class ModelClient {
    // You can point this to your local Foundry or an OpenAI proxy wrapper
    // We default to localhost:11434/v1 for standard local inferencing (e.g. Ollama with standard API)
    // Adjust port mapping as necessary
    var endpointURL = "http://localhost:8000/v1/chat/completions"
    var modelName = "qwen2.5-14b-instruct-generic-gpu:4"
    var apiKey: String? = nil
    
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    
    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 60 // LLMs can take time
        session = URLSession(configuration: config)
        decoder = JSONDecoder()
        encoder = JSONEncoder()
    }
    
    func generateCompletion(messages: [ChatMessage], tools: [Tool]? = nil) async throws -> ChatCompletionResponse {
        guard let url = URL(string: endpointURL) else {
            throw ModelError.invalidConfig
        }
        
        // Exclude system message from tool payload if model is strict, but usually it's fine
        let requestPayload = ChatCompletionRequest(
            model: modelName,
            messages: messages,
            tools: tools,
            temperature: 0.2 // Low temperature for deterministic tool calling
        )
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let key = apiKey, !key.isEmpty {
            request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        }
        
        request.httpBody = try encoder.encode(requestPayload)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw ModelError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            let errorString = String(data: data, encoding: .utf8) ?? "Unknown server error"
            print("API Error: \(errorString)")
            throw ModelError.httpError(httpResponse.statusCode)
        }
        
        do {
            return try decoder.decode(ChatCompletionResponse.self, from: data)
        } catch {
            print("Decoding Error: \(error)")
            throw ModelError.decodingError
        }
    }
}

enum ModelError: LocalizedError {
    case invalidConfig
    case invalidResponse
    case httpError(Int)
    case decodingError
    
    var errorDescription: String? {
        switch self {
        case .invalidConfig: return "Invalid LLM Endpoint URL."
        case .invalidResponse: return "Invalid response from LLM server."
        case .httpError(let code): return "LLM Server returned error HTTP \(code)."
        case .decodingError: return "Failed to decode LLM response."
        }
    }
}
