//
//  WatchHomeView.swift
//  42 Bank Watch App
//

import SwiftUI

struct WatchHomeView: View {
    @Environment(WatchBankAPIService.self) private var api
    
    @State private var balance: Double = 0
    @State private var isLoading = true
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Balance
                VStack(spacing: 4) {
                    Text("Balance")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    
                    if isLoading {
                        ProgressView()
                    } else {
                        Text("$\(balance, specifier: "%.2f")")
                            .font(.title2.bold())
                            .foregroundColor(.teal)
                    }
                }
                .padding(.top, 8)
                
                // Transfer Actions
                HStack(spacing: 8) {
                    NavigationLink(destination: WatchSendMoneyView()) {
                        VStack {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.title3)
                            Text("Send")
                                .font(.caption2)
                        }
                        .foregroundColor(.orange)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.orange.opacity(0.15))
                        .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                    
                    NavigationLink(destination: WatchRequestMoneyView()) {
                        VStack {
                            Image(systemName: "arrow.down.circle.fill")
                                .font(.title3)
                            Text("Request")
                                .font(.caption2)
                        }
                        .foregroundColor(.green)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.green.opacity(0.15))
                        .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                }
                
                // Other views
                VStack(spacing: 8) {
                    NavigationLink(destination: WatchChatView()) {
                        HStack {
                            Image(systemName: "sparkles")
                                .foregroundColor(.teal)
                            Text("Assistant")
                            Spacer()
                        }
                    }
                    
                    NavigationLink(destination: WatchHistoryView()) {
                        HStack {
                            Image(systemName: "clock.fill")
                                .foregroundColor(.blue)
                            Text("History")
                            Spacer()
                        }
                    }
                    
                    NavigationLink(destination: WatchPendingView()) {
                        HStack {
                            Image(systemName: "exclamationmark.circle.fill")
                                .foregroundColor(.red)
                            Text("Pending")
                            Spacer()
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
        .navigationTitle("42 Bank")
        .task { await loadData() }
    }
    
    private func loadData() async {
        isLoading = true
        do {
            let resp = try await api.fetchBalance()
            balance = resp.balance
        } catch {
            print("Error: \(error)")
        }
        isLoading = false
    }
}
