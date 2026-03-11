//
//  ChatView.swift
//  42 Bank
//

import SwiftUI

struct ChatView: View {
    @Environment(BankAPIService.self) private var api
    @Environment(BiometricAuthManager.self) private var auth
    
    @State private var viewModel: ChatViewModel?
    @State private var inputText = ""
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            if let vm = viewModel {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(vm.messages.filter { $0.role != .system }) { msg in
                                if msg.role == .tool {
                                    // Normally we don't display raw tool responses, the assistant summarizes them.
                                    EmptyView()
                                } else {
                                    messageBubble(msg)
                                        .id(msg.id)
                                }
                            }
                            
                            if vm.isTyping {
                                HStack {
                                    ProgressView()
                                        .controlSize(.small)
                                    if let status = vm.statusText {
                                        Text(status)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    } else {
                                        Text("Typing...")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                }
                                .padding(.horizontal)
                                .id("typingIndicator")
                            }
                        }
                        .padding()
                    }
                    .onChange(of: vm.messages.count) {
                        scrollToBottom(proxy: proxy)
                    }
                    .onChange(of: vm.isTyping) {
                        scrollToBottom(proxy: proxy)
                    }
                }
                
                Divider()
                
                HStack(alignment: .bottom) {
                    TextField("Ask anything...", text: $inputText, axis: .vertical)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .lineLimit(1...5)
                        .focused($isFocused)
                    
                    Button {
                        if !inputText.isEmpty {
                            let text = inputText
                            inputText = ""
                            isFocused = false
                            Task {
                                await vm.sendMessage(text)
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(inputText.isEmpty ? .gray : .teal)
                    }
                    .disabled(inputText.isEmpty || vm.isTyping)
                }
                .padding()
                .background(Color(.systemBackground))
            } else {
                ProgressView()
            }
        }
        .navigationTitle("Assistant")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if viewModel == nil {
                viewModel = ChatViewModel(bankAPI: api, authManager: auth)
            }
        }
    }
    
    @ViewBuilder
    private func messageBubble(_ message: ChatMessage) -> some View {
        HStack {
            if message.role == .user {
                Spacer()
                Text(message.content ?? "")
                    .padding(12)
                    .background(Color.teal)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.leading, 40)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    if let content = message.content, !content.isEmpty {
                        Text(content)
                            .padding(12)
                            .background(Color(.secondarySystemBackground))
                            .foregroundColor(.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    
                    if let toolCalls = message.toolCalls, !toolCalls.isEmpty {
                        ForEach(toolCalls, id: \.id) { call in
                            HStack(spacing: 6) {
                                Image(systemName: "wrench.and.screwdriver.fill")
                                Text("Using \(call.function.name)...")
                            }
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                        }
                    }
                }
                .padding(.trailing, 40)
                Spacer()
            }
        }
    }
    
    private func scrollToBottom(proxy: ScrollViewProxy) {
        withAnimation {
            if viewModel?.isTyping == true {
                proxy.scrollTo("typingIndicator", anchor: .bottom)
            } else if let lastId = viewModel?.messages.last?.id {
                proxy.scrollTo(lastId, anchor: .bottom)
            }
        }
    }
}
