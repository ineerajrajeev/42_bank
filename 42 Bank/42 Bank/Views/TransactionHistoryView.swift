//
//  TransactionHistoryView.swift
//  42 Bank
//

import SwiftUI

struct TransactionHistoryView: View {
    @Environment(BankAPIService.self) private var api
    
    @State private var transactions: [Transaction] = []
    @State private var currentPage = 1
    @State private var hasNext = false
    @State private var totalCount = 0
    @State private var isLoading = false
    @State private var isLoadingMore = false
    @State private var errorMessage: String?
    
    var body: some View {
        List {
            if isLoading && transactions.isEmpty {
                ForEach(0..<10, id: \.self) { _ in
                    placeholderRow
                }
            } else {
                ForEach(transactions) { txn in
                    TransactionRow(transaction: txn)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                }
                
                if hasNext {
                    Button {
                        Task { await loadMore() }
                    } label: {
                        HStack {
                            Spacer()
                            if isLoadingMore {
                                ProgressView()
                                    .padding(.trailing, 8)
                            }
                            Text(isLoadingMore ? "" : "Load More")
                                .font(.subheadline.bold())
                                .foregroundColor(.teal)
                            Spacer()
                        }
                        .padding(.vertical, 8)
                    }
                    .disabled(isLoadingMore)
                }
                
                if !hasNext && !transactions.isEmpty {
                    HStack {
                        Spacer()
                        Text("\(totalCount) transactions total")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }
            }
            
            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Transaction History")
        .refreshable {
            currentPage = 1
            await loadData(reset: true)
        }
        .task { await loadData(reset: true) }
    }
    
    private var placeholderRow: some View {
        HStack {
            Circle().fill(Color.gray.opacity(0.2)).frame(width: 36, height: 36)
            VStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3).fill(Color.gray.opacity(0.2)).frame(width: 80, height: 12)
                RoundedRectangle(cornerRadius: 3).fill(Color.gray.opacity(0.15)).frame(width: 50, height: 10)
            }
            Spacer()
            RoundedRectangle(cornerRadius: 3).fill(Color.gray.opacity(0.2)).frame(width: 50, height: 12)
        }
        .redacted(reason: .placeholder)
    }
    
    private func loadData(reset: Bool) async {
        isLoading = true
        errorMessage = nil
        if reset { currentPage = 1 }
        do {
            let resp = try await api.fetchHistory(page: currentPage, perPage: 10)
            if reset {
                transactions = resp.transactions
            } else {
                transactions.append(contentsOf: resp.transactions)
            }
            hasNext = resp.hasNext
            totalCount = resp.total
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    private func loadMore() async {
        isLoadingMore = true
        currentPage += 1
        await loadData(reset: false)
        isLoadingMore = false
    }
}
