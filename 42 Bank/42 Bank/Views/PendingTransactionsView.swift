//
//  PendingTransactionsView.swift
//  42 Bank
//

import SwiftUI

struct PendingTransactionsView: View {
    @Environment(BankAPIService.self) private var api
    @Environment(BiometricAuthManager.self) private var auth
    
    @State private var requests: [PendingRequest] = []
    @State private var currentPage = 1
    @State private var hasNext = false
    @State private var totalCount = 0
    @State private var isLoading = false
    @State private var isLoadingMore = false
    @State private var processingId: String?
    @State private var alertMessage: String?
    @State private var showAlert = false
    @State private var errorMessage: String?
    
    var body: some View {
        List {
            if isLoading && requests.isEmpty {
                ForEach(0..<5, id: \.self) { _ in
                    placeholderRow
                }
            } else if requests.isEmpty {
                ContentUnavailableView(
                    "No Pending Requests",
                    systemImage: "checkmark.circle",
                    description: Text("You're all caught up!")
                )
            } else {
                ForEach(requests) { req in
                    PendingRequestRow(
                        request: req,
                        isProcessing: processingId == req.id,
                        onApprove: { await approveRequest(req) },
                        onDecline: { await declineRequest(req) }
                    )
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
                            } else {
                                Text("Load More")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.teal)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 8)
                    }
                    .disabled(isLoadingMore)
                }
                
                if !hasNext && !requests.isEmpty {
                    HStack {
                        Spacer()
                        Text("\(totalCount) pending requests total")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Pending Requests")
        .refreshable {
            currentPage = 1
            await loadData(reset: true)
        }
        .task { await loadData(reset: true) }
        .alert("Result", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage ?? "")
        }
    }
    
    private var placeholderRow: some View {
        HStack {
            VStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3).fill(Color.gray.opacity(0.2)).frame(width: 100, height: 14)
                RoundedRectangle(cornerRadius: 3).fill(Color.gray.opacity(0.15)).frame(width: 60, height: 12)
            }
            Spacer()
            RoundedRectangle(cornerRadius: 3).fill(Color.gray.opacity(0.2)).frame(width: 60, height: 14)
        }
        .redacted(reason: .placeholder)
    }
    
    private func loadData(reset: Bool) async {
        isLoading = true
        errorMessage = nil
        if reset { currentPage = 1 }
        do {
            let resp = try await api.fetchPending(page: currentPage, perPage: 10)
            if reset {
                requests = resp.requests
            } else {
                requests.append(contentsOf: resp.requests)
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
    
    private func approveRequest(_ req: PendingRequest) async {
        // Biometric auth required before approval
        let authorized = await auth.authenticateForTransaction(
            reason: "Approve payment of $\(String(format: "%.2f", req.amount)) to \(req.fromUser)"
        )
        guard authorized else {
            alertMessage = "Authentication failed. Approval cancelled."
            showAlert = true
            return
        }
        
        processingId = req.id
        do {
            let resp = try await api.approveRequest(requestId: req.id)
            alertMessage = resp.message ?? (resp.success ? "Approved!" : resp.errors?.joined(separator: ", ") ?? "Failed")
            showAlert = true
            if resp.success {
                requests.removeAll { $0.id == req.id }
                totalCount -= 1
            }
        } catch {
            alertMessage = error.localizedDescription
            showAlert = true
        }
        processingId = nil
    }
    
    private func declineRequest(_ req: PendingRequest) async {
        processingId = req.id
        do {
            let resp = try await api.declineRequest(requestId: req.id)
            alertMessage = resp.message ?? (resp.success ? "Declined." : resp.errors?.joined(separator: ", ") ?? "Failed")
            showAlert = true
            if resp.success {
                requests.removeAll { $0.id == req.id }
                totalCount -= 1
            }
        } catch {
            alertMessage = error.localizedDescription
            showAlert = true
        }
        processingId = nil
    }
}

// MARK: - Pending Request Row

struct PendingRequestRow: View {
    let request: PendingRequest
    let isProcessing: Bool
    let onApprove: () async -> Void
    let onDecline: () async -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(request.fromUser.capitalized)
                        .font(.subheadline.bold())
                    Text(request.note)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("$\(request.amount, specifier: "%.2f")")
                        .font(.subheadline.bold())
                        .foregroundColor(.orange)
                    Text(request.formattedDate)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            if isProcessing {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
            } else {
                HStack(spacing: 12) {
                    Button {
                        Task { await onApprove() }
                    } label: {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Approve")
                        }
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.green)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        Task { await onDecline() }
                    } label: {
                        HStack {
                            Image(systemName: "xmark.circle.fill")
                            Text("Decline")
                        }
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.red.opacity(0.8))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
