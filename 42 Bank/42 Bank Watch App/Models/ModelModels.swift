//
//  ModelModels.swift
//  42 Bank
//

import Foundation

// MARK: - Chat Message

struct ChatMessage: Codable, Identifiable {
    var id: String = UUID().uuidString
    var role: Role
    var content: String?
    var name: String?
    var toolCalls: [ToolCall]?
    var toolCallId: String?
    
    enum Role: String, Codable {
        case system
        case user
        case assistant
        case tool
    }
    
    enum CodingKeys: String, CodingKey {
        case role, content, name
        case toolCalls = "tool_calls"
        case toolCallId = "tool_call_id"
    }
    
    // Initializer to exclude ID from JSON payload but satisfy Identifiable
    init(role: Role, content: String? = nil, name: String? = nil, toolCalls: [ToolCall]? = nil, toolCallId: String? = nil) {
        self.role = role
        self.content = content
        self.name = name
        self.toolCalls = toolCalls
        self.toolCallId = toolCallId
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(role, forKey: .role)
        try container.encodeIfPresent(content, forKey: .content)
        try container.encodeIfPresent(name, forKey: .name)
        try container.encodeIfPresent(toolCalls, forKey: .toolCalls)
        try container.encodeIfPresent(toolCallId, forKey: .toolCallId)
    }
}

// MARK: - API Request / Response

struct ChatCompletionRequest: Codable {
    let model: String
    let messages: [ChatMessage]
    let tools: [Tool]?
    let temperature: Double?
}

struct ChatCompletionResponse: Codable {
    let id: String
    let object: String
    let created: Int
    let model: String
    let choices: [Choice]
    
    struct Choice: Codable {
        let index: Int
        let message: ChatMessage
        let finishReason: String?
        
        enum CodingKeys: String, CodingKey {
            case index, message
            case finishReason = "finish_reason"
        }
    }
}

// MARK: - Tool Definitions

struct Tool: Codable {
    let type: String
    let function: FunctionDef
    
    init(function: FunctionDef) {
        self.type = "function"
        self.function = function
    }
}

struct FunctionDef: Codable {
    let name: String
    let description: String
    let parameters: JSONSchema
}

struct JSONSchema: Codable {
    let type: String
    let properties: [String: JSONSchemaProperty]
    let required: [String]?
}

struct JSONSchemaProperty: Codable {
    let type: String
    let description: String?
    let items: JSONSchemaItems? // Array generic type
}

struct JSONSchemaItems: Codable {
    let type: String
}

// MARK: - Tool Calls (From Assistant)

struct ToolCall: Codable, Identifiable {
    let id: String
    let type: String
    let function: FunctionCall
}

struct FunctionCall: Codable {
    let name: String
    let arguments: String // JSON string of arguments
}
