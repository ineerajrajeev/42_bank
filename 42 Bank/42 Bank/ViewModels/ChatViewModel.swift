//
//  ChatViewModel.swift
//  42 Bank
//

import Foundation
import SwiftUI
#if canImport(FoundationModels)
import FoundationModels
#endif

@Observable
class ChatViewModel {
    
    var messages: [ChatMessage] = []
    var isTyping = false
    var statusText: String? = nil
    
    private let modelClient = ModelClient()
    private let bankAPI: BankAPIService
    private let authManager: BiometricAuthManager
    
    init(bankAPI: BankAPIService, authManager: BiometricAuthManager) {
        self.bankAPI = bankAPI
        self.authManager = authManager
        
        // Start conversation with system prompt
        messages.append(ChatMessage(role: .system, content: ChatTools.systemPrompt))
        
        // Initial greeting
        messages.append(ChatMessage(role: .assistant, content: "Hello! I'm your 42 Bank Assistant. How can I help you manage your money today?"))
    }
    
    func sendMessage(_ text: String) async {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        let userMessage = ChatMessage(role: .user, content: text.trimmingCharacters(in: .whitespaces))
        messages.append(userMessage)
        
        await fetchReply()
    }
    
    private func fetchReply() async {
        isTyping = true
        statusText = "Thinking..."
        
        do {
            let response = try await modelClient.generateCompletion(
                messages: messages,
                tools: ChatTools.definitions
            )
            
            guard let choice = response.choices.first else {
                throw NSError(domain: "Chat", code: 1, userInfo: [NSLocalizedDescriptionKey: "No response from assistant."])
            }
            
            let assistantMessage = choice.message
            messages.append(assistantMessage)
            
            // Handle Tool Calls if any
            if let toolCalls = assistantMessage.toolCalls, !toolCalls.isEmpty {
                for toolCall in toolCalls {
                    await handleToolCall(toolCall)
                }
            }
            
        } catch {
            let errorMsg = ChatMessage(role: .assistant, content: "Sorry, I had trouble processing that request: \(error.localizedDescription)")
            messages.append(errorMsg)
        }
        
        isTyping = false
        statusText = nil
    }
    
    // MARK: - Tool Execution Engine
    
    private func handleToolCall(_ toolCall: ToolCall) async {
        statusText = "Running \(toolCall.function.name)..."
        
        var toolResultJSON: String = ""
        
        // Parse arguments
        let argsData = toolCall.function.arguments.data(using: .utf8) ?? Data()
        let args = (try? JSONSerialization.jsonObject(with: argsData) as? [String: Any]) ?? [:]
        
        do {
            switch toolCall.function.name {
                
            case "get_balance":
                let resp = try await bankAPI.fetchBalance()
                toolResultJSON = try encodeJSON(resp)
                
            case "get_accounts":
                let resp = try await bankAPI.fetchAccounts()
                toolResultJSON = try encodeJSON(resp)
                
            case "get_history":
                let page = args["page"] as? Int ?? 1
                let perPage = args["per_page"] as? Int ?? 10
                let resp = try await bankAPI.fetchHistory(page: page, perPage: perPage)
                toolResultJSON = try encodeJSON(resp)
                
            case "get_pending":
                let page = args["page"] as? Int ?? 1
                let resp = try await bankAPI.fetchPending(page: page)
                toolResultJSON = try encodeJSON(resp)
                
            case "send_money":
                guard let to = args["to"] as? String,
                      let amount = args["amount"] as? Double,
                      let note = args["note"] as? String else {
                    throw NSError(domain: "Tool", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing arguments for send_money."])
                }
                
                // --- BIOMETRIC GATE ---
                statusText = "Authenticating..."
                let authorized = await authManager.authenticateForTransaction(reason: "Send $\(String(format: "%.2f", amount)) to \(to)")
                if !authorized {
                    toolResultJSON = "{\"error\": \"User cancelled or failed biometric authentication.\"}"
                } else {
                    statusText = "Sending transfer..."
                    let resp = try await bankAPI.sendMoney(to: to, amount: amount, note: note)
                    toolResultJSON = try encodeJSON(resp)
                }
                
            case "request_money":
                guard let fromUser = args["from_user"] as? String,
                      let amount = args["amount"] as? Double,
                      let note = args["note"] as? String else {
                    throw NSError(domain: "Tool", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing arguments for request_money."])
                }
                let resp = try await bankAPI.requestMoney(fromUser: fromUser, amount: amount, note: note)
                toolResultJSON = try encodeJSON(resp)
                
            case "approve_pending":
                guard let requestId = args["request_id"] as? String else {
                    throw NSError(domain: "Tool", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing request_id."])
                }
                
                // --- BIOMETRIC GATE ---
                statusText = "Authenticating..."
                let authorized = await authManager.authenticateForTransaction(reason: "Approve pending request")
                if !authorized {
                    toolResultJSON = "{\"error\": \"User cancelled or failed biometric authentication.\"}"
                } else {
                    statusText = "Approving..."
                    let resp = try await bankAPI.approveRequest(requestId: requestId)
                    toolResultJSON = try encodeJSON(resp)
                }
                
            case "decline_pending":
                guard let requestId = args["request_id"] as? String else {
                    throw NSError(domain: "Tool", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing request_id."])
                }
                let resp = try await bankAPI.declineRequest(requestId: requestId)
                toolResultJSON = try encodeJSON(resp)
                
            case "get_products":
                let resp = try await bankAPI.fetchProducts()
                toolResultJSON = try encodeJSON(resp)
                
            case "open_account":
                guard let accountType = args["account_type"] as? String else {
                    throw NSError(domain: "Tool", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing account_type."])
                }
                let resp = try await bankAPI.openAccount(accountType: accountType)
                toolResultJSON = try encodeJSON(resp)
                
            default:
                toolResultJSON = "{\"error\": \"Unknown tool function: \(toolCall.function.name)\"}"
            }
            
        } catch {
            toolResultJSON = "{\"error\": \"\(error.localizedDescription)\"}"
        }
        
        // Use Apple Intelligence to turn the raw JSON into friendly text if available
        var finalSummary = toolResultJSON
        
        #if canImport(FoundationModels)
        if #available(iOS 18.2, macOS 15.2, *) {
            statusText = "Summarizing..."
            do {
                let session = LanguageModelSession()
                let response = try await session.respond(to: "You are a helpful banking assistant. Read this raw JSON output from a banking API call and summarize it in 1-2 friendly, conversational sentences to the user directly: \(toolResultJSON)")
                
                // response is of type LanguageModelSession.Response<String>
                // We extract the actual generated text.
                finalSummary = response.content
                
                // Fallback struct parsing if .content isn't accessible on the user's beta toolchain
                if finalSummary.hasPrefix("Response") && finalSummary.contains("content: \"") {
                    if let start = finalSummary.range(of: "content: \"")?.upperBound,
                       let end = finalSummary[start...].range(of: "\"")?.lowerBound {
                        finalSummary = String(finalSummary[start..<end])
                    }
                }
            } catch {
                print("FoundationModels summarization failed: \(error)")
            }
        }
        #endif
        
        // Append result to messages as an assistant message directly
        messages.append(ChatMessage(role: .assistant, content: finalSummary))
    }
    
    private func encodeJSON<T: Encodable>(_ data: T) throws -> String {
        let encoder = JSONEncoder()
        let jsonData = try encoder.encode(data)
        return String(data: jsonData, encoding: .utf8) ?? "{}"
    }
}
