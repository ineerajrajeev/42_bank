//
//  WatchHistoryView.swift
//  42 Bank Watch App
//

import SwiftUI

struct WatchHistoryView: View {
    @Environment(WatchBankAPIService.self) private var api
    
    @State private var transactions: [WatchTransaction] = []
    @State private var isLoading = true
    
    var body: some View {
        List {
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, alignment: .center)
            } else if transactions.isEmpty {
                Text("No history")
                    .foregroundColor(.secondary)
            } else {
                ForEach(transactions) { txn in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(txn.counterparty.capitalized)
                                .font(.headline)
                            Spacer()
                            Text("\(txn.isCredit ? "+" : "-")$\(txn.amount, specifier: "%.2f")")
                                .font(.subheadline.bold())
                                .foregroundColor(txn.isCredit ? .green : .white)
                        }
                        HStack {
                            Text(txn.note)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                            Spacer()
                            Text(txn.shortDate)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                Text("View More on iPhone")
                    .font(.footnote)
                    .foregroundColor(.teal)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical)
                    .listRowBackground(Color.clear)
            }
        }
        .navigationTitle("History")
        .task { await loadData() }
        .userActivity("com.42bank.viewHistory", isActive: true) { activity in
            activity.title = "View 42 Bank History"
            activity.isEligibleForHandoff = true
        }
    }
    
    private func loadData() async {
        isLoading = true
        do {
            let resp = try await api.fetchHistory(page: 1, perPage: 10)
            transactions = resp.transactions
        } catch {
            print("Error: \(error)")
        }
        isLoading = false
    }
}
