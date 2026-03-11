//
//  ProfileView.swift
//  42 Bank
//

import SwiftUI

struct ProfileView: View {
    @Environment(BankAPIService.self) private var api
    
    @State private var accounts: [Account] = []
    @State private var recentHistory: [Transaction] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // User Avatar
                profileHeader
                
                // My Accounts
                accountsSection
                
                // Recent Activity (last 10)
                recentActivitySection
                
                // Actions
                actionsSection
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Profile")
        .refreshable { await loadData() }
        .task { await loadData() }
    }
    
    // MARK: - Profile Header
    
    private var profileHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(
                    LinearGradient(colors: [.teal, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
            
            Text("Alice Johnson")
                .font(.title2.bold())
            
            Text("@alice")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Accounts Section
    
    private var accountsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("My Accounts")
                    .font(.headline)
                Spacer()
                NavigationLink(destination: OpenAccountView()) {
                    Label("New", systemImage: "plus.circle.fill")
                        .font(.caption.bold())
                        .foregroundColor(.teal)
                }
            }
            
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                ForEach(accounts) { account in
                    accountCard(account)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private func accountCard(_ account: Account) -> some View {
        HStack {
            Image(systemName: account.type == "checking" ? "banknote.fill" : "building.columns.fill")
                .font(.title3)
                .foregroundColor(.teal)
                .frame(width: 40, height: 40)
                .background(Color.teal.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(account.name)
                    .font(.subheadline.bold())
                Text(account.type.capitalized)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text("$\(account.balance, specifier: "%.2f")")
                .font(.subheadline.bold())
                .foregroundColor(.primary)
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - Recent Activity
    
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Activity")
                    .font(.headline)
                Spacer()
                NavigationLink("See All") {
                    TransactionHistoryView()
                }
                .font(.subheadline)
                .foregroundColor(.teal)
            }
            
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding()
            } else if recentHistory.isEmpty {
                Text("No recent activity")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                ForEach(recentHistory) { txn in
                    TransactionRow(transaction: txn)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    // MARK: - Actions
    
    private var actionsSection: some View {
        VStack(spacing: 12) {
            NavigationLink(destination: PendingTransactionsView()) {
                actionRow(icon: "clock.badge.exclamationmark", label: "Pending Requests", color: .orange)
            }
            
            NavigationLink(destination: ProductsView()) {
                actionRow(icon: "creditcard.fill", label: "Bank Products", color: .blue)
            }
            
            NavigationLink(destination: OpenAccountView()) {
                actionRow(icon: "plus.rectangle.on.folder.fill", label: "Open New Account", color: .green)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private func actionRow(icon: String, label: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                .foregroundColor(color)
                .frame(width: 32, height: 32)
                .background(color.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            
            Text(label)
                .font(.subheadline)
                .foregroundColor(.primary)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Data
    
    private func loadData() async {
        isLoading = true
        errorMessage = nil
        do {
            async let accts = api.fetchAccounts()
            async let hist = api.fetchHistory(page: 1, perPage: 10)
            
            let (a, h) = try await (accts, hist)
            accounts = a.accounts
            recentHistory = h.transactions
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
