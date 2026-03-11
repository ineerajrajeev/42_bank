//
//  HomeView.swift
//  42 Bank
//

import SwiftUI

struct HomeView: View {
    @Environment(BankAPIService.self) private var api
    
    @State private var balance: Double = 0
    @State private var recentTransactions: [Transaction] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Balance Card
                balanceCard
                
                // Quick Actions
                quickActions
                
                // Recent Transactions
                recentSection
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("42 Bank")
        .refreshable { await loadData() }
        .task { await loadData() }
    }
    
    // MARK: - Balance Card
    
    private var balanceCard: some View {
        VStack(spacing: 12) {
            Text("Available Balance")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
            
            if isLoading {
                ProgressView()
                    .tint(.white)
            } else {
                Text("$\(balance, specifier: "%.2f")")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Text("Checking Account")
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(
            LinearGradient(
                colors: [Color(red: 0.45, green: 0.2, blue: 0.8), Color(red: 0.25, green: 0.1, blue: 0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .teal.opacity(0.3), radius: 12, y: 6)
    }
    
    // MARK: - Quick Actions
    
    private var quickActions: some View {
        HStack(spacing: 16) {
            NavigationLink(destination: SendMoneyView()) {
                quickActionButton(icon: "arrow.up.circle.fill", label: "Send", color: .orange)
            }
            NavigationLink(destination: RequestMoneyView()) {
                quickActionButton(icon: "arrow.down.circle.fill", label: "Request", color: .green)
            }
            NavigationLink(destination: PendingTransactionsView()) {
                quickActionButton(icon: "clock.fill", label: "Pending", color: .blue)
            }
            NavigationLink(destination: ProductsView()) {
                quickActionButton(icon: "creditcard.fill", label: "Products", color: .pink)
            }
        }
    }
    
    private func quickActionButton(icon: String, label: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 48, height: 48)
                .background(color.opacity(0.15))
                .clipShape(Circle())
            
            Text(label)
                .font(.caption2.bold())
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Recent Transactions
    
    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Transactions")
                    .font(.headline)
                Spacer()
                NavigationLink("See All") {
                    TransactionHistoryView()
                }
                .font(.subheadline)
                .foregroundColor(.teal)
            }
            
            if isLoading {
                ForEach(0..<5, id: \.self) { _ in
                    transactionRowPlaceholder
                }
            } else if recentTransactions.isEmpty {
                Text("No transactions yet")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(recentTransactions) { txn in
                    TransactionRow(transaction: txn)
                }
            }
            
            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private var transactionRowPlaceholder: some View {
        HStack {
            Circle()
                .fill(Color.gray.opacity(0.2))
                .frame(width: 40, height: 40)
            VStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 100, height: 14)
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.15))
                    .frame(width: 60, height: 12)
            }
            Spacer()
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.2))
                .frame(width: 60, height: 14)
        }
        .redacted(reason: .placeholder)
    }
    
    // MARK: - Data Loading
    
    private func loadData() async {
        isLoading = true
        errorMessage = nil
        do {
            async let balanceResp = api.fetchBalance()
            async let historyResp = api.fetchHistory(page: 1, perPage: 5)
            
            let (b, h) = try await (balanceResp, historyResp)
            balance = b.balance
            recentTransactions = h.transactions
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

// MARK: - Transaction Row (Reusable)

struct TransactionRow: View {
    let transaction: Transaction
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: transaction.isCredit ? "arrow.down.left.circle.fill" : "arrow.up.right.circle.fill")
                .font(.title3)
                .foregroundColor(transaction.isCredit ? .green : .orange)
                .frame(width: 40, height: 40)
                .background((transaction.isCredit ? Color.green : Color.orange).opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.counterparty.capitalized)
                    .font(.subheadline.bold())
                Text(transaction.note)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(transaction.isCredit ? "+" : "-")$\(transaction.amount, specifier: "%.2f")")
                    .font(.subheadline.bold())
                    .foregroundColor(transaction.isCredit ? .green : .primary)
                Text(transaction.formattedDate)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
