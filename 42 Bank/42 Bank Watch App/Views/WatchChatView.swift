//
//  WatchChatView.swift
//  42 Bank Watch App
//

import SwiftUI
import WatchKit

struct WatchChatView: View {
    @Environment(WatchBankAPIService.self) private var api
    
    enum AssistantState {
        case idle
        case processing(String)
        case result(String)
    }
    
    @State private var modelClient = ModelClient()
    @State private var messages: [ChatMessage] = []
    @State private var state: AssistantState = .idle
    
    // Command Confirmation State
    @State private var showConfirmation = false
    @State private var pendingToolCallMessage = ""
    @State private var toolContinuation: CheckedContinuation<Bool, Never>?
    
    var body: some View {
        VStack {
            Spacer()
            
            switch state {
            case .idle:
                Button {
                    WKExtension.shared().visibleInterfaceController?.presentTextInputController(
                        withSuggestions: nil,
                        allowedInputMode: .allowEmoji
                    ) { results in
                        if let results = results as? [String], let text = results.first, !text.isEmpty {
                            Task { @MainActor in
                                await processCommand(text)
                            }
                        }
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(colors: [.teal, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "mic.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)
                
                Text("Tap to speak")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .padding(.top, 8)
                
            case .processing(let status):
                ProgressView()
                    .controlSize(.large)
                    .tint(.teal)
                
                Text(status)
                    .font(.headline)
                    .padding(.top, 12)
                
            case .result(let text):
                ScrollView {
                    Text(text)
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .padding()
                }
                
                Button("Done") {
                    withAnimation { state = .idle }
                }
                .buttonStyle(.borderedProminent)
                .tint(.teal)
                .padding(.top, 8)
            }
            
            Spacer()
        }
        .navigationTitle("Assistant")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if messages.isEmpty {
                messages.append(ChatMessage(role: .system, content: ChatTools.systemPrompt))
            }
        }
        .confirmationDialog("Confirm Action", isPresented: $showConfirmation) {
            Button("Accept") {
                toolContinuation?.resume(returning: true)
                toolContinuation = nil
            }
            Button("Decline", role: .destructive) {
                toolContinuation?.resume(returning: false)
                toolContinuation = nil
            }
        } message: {
            Text(pendingToolCallMessage)
        }
    }
    
    // MARK: - Logic
    private func processCommand(_ text: String) async {
        guard !text.isEmpty else { return }
        messages.append(ChatMessage(role: .user, content: text))
        await fetchReply()
    }
    
    private func requestConfirmation(message: String) async -> Bool {
        pendingToolCallMessage = message
        return await withCheckedContinuation { continuation in
            self.toolContinuation = continuation
            self.showConfirmation = true
        }
    }
    
    private func fetchReply() async {
        withAnimation { state = .processing("Thinking...") }
        do {
            let response = try await modelClient.generateCompletion(messages: messages, tools: ChatTools.definitions)
            let assistantMsg = response.choices.first!.message
            messages.append(assistantMsg)
            
            if let tools = assistantMsg.toolCalls, !tools.isEmpty {
                for tool in tools {
                    await handleToolCall(tool)
                }
                // Send tools result back to model for a friendly summary since we don't have FoundationModels on watchOS
                await fetchReply()
            } else if let content = assistantMsg.content {
                withAnimation { state = .result(content) }
            }
        } catch {
            withAnimation { state = .result("Error: \(error.localizedDescription)") }
        }
    }
    
    private func handleToolCall(_ toolCall: ToolCall) async {
        withAnimation { state = .processing("Executing...") }
        var toolResultJSON = ""
        let argsData = toolCall.function.arguments.data(using: .utf8) ?? Data()
        let args = (try? JSONSerialization.jsonObject(with: argsData) as? [String: Any]) ?? [:]
        
        do {
            switch toolCall.function.name {
            case "get_balance":
                let r = try await api.fetchBalance(); toolResultJSON = try encodeJSON(r)
            case "get_history":
                let page = args["page"] as? Int ?? 1; let r = try await api.fetchHistory(page: page); toolResultJSON = try encodeJSON(r)
            case "get_pending":
                let page = args["page"] as? Int ?? 1; let r = try await api.fetchPending(page: page); toolResultJSON = try encodeJSON(r)
            case "send_money":
                guard let to = args["to"] as? String, let amount = args["amount"] as? Double, let note = args["note"] as? String else { throw URLError(.badURL) }
                
                let isConfirmed = await requestConfirmation(message: "Send $\(String(format: "%.2f", amount)) to \(to)?")
                if isConfirmed {
                    withAnimation { state = .processing("Sending...") }
                    let r = try await api.sendMoney(to: to, amount: amount, note: note)
                    toolResultJSON = try encodeJSON(r)
                } else {
                    toolResultJSON = "{\"error\": \"User declined the transaction.\"}"
                }
                
            case "request_money":
                guard let fromUser = args["from_user"] as? String, let amount = args["amount"] as? Double, let note = args["note"] as? String else { throw URLError(.badURL) }
                let r = try await api.requestMoney(fromUser: fromUser, amount: amount, note: note); toolResultJSON = try encodeJSON(r)
                
            case "approve_pending":
                guard let id = args["request_id"] as? String else { throw URLError(.badURL) }
                
                let isConfirmed = await requestConfirmation(message: "Approve this request?")
                if isConfirmed {
                    withAnimation { state = .processing("Approving...") }
                    let r = try await api.approveRequest(requestId: id)
                    toolResultJSON = try encodeJSON(r)
                } else {
                    toolResultJSON = "{\"error\": \"User declined the transaction.\"}"
                }
                
            case "decline_pending":
                 guard let id = args["request_id"] as? String else { throw URLError(.badURL) }
                 let r = try await api.declineRequest(requestId: id); toolResultJSON = try encodeJSON(r)
                 
            case "get_products":
                let r = try await api.fetchProducts(); toolResultJSON = try encodeJSON(r)
            case "open_account":
                guard let accountType = args["account_type"] as? String else { throw URLError(.badURL) }
                let r = try await api.openAccount(accountType: accountType); toolResultJSON = try encodeJSON(r)
            default:
                toolResultJSON = "{\"error\": \"Unsupported tool on watchOS\"}"
            }
        } catch {
            toolResultJSON = "{\"error\": \"\(error.localizedDescription)\"}"
        }
        
        messages.append(ChatMessage(role: .tool, content: toolResultJSON, toolCallId: toolCall.id))
    }
    
    private func encodeJSON<T: Encodable>(_ data: T) throws -> String {
        let d = try JSONEncoder().encode(data)
        return String(data: d, encoding: .utf8) ?? "{}"
    }
}
