//
//  WatchPendingView.swift
//  42 Bank Watch App
//

import SwiftUI

struct WatchPendingView: View {
    @Environment(WatchBankAPIService.self) private var api
    
    @State private var requests: [WatchPendingRequest] = []
    @State private var isLoading = true
    @State private var processingId: String?
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        List {
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, alignment: .center)
            } else if requests.isEmpty {
                Text("No pending requests")
                    .foregroundColor(.secondary)
            } else {
                ForEach(requests) { req in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(req.fromUser.capitalized)
                                .font(.headline)
                            Spacer()
                            Text("$\(req.amount, specifier: "%.2f")")
                                .font(.subheadline.bold())
                                .foregroundColor(.orange)
                        }
                        
                        Text(req.note)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        if processingId == req.id {
                            ProgressView()
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.top, 4)
                        } else {
                            HStack {
                                Button {
                                    Task { await approve(req) }
                                } label: {
                                    Text("Approve")
                                        .font(.caption2.bold())
                                        .foregroundColor(.green)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 4)
                                        .background(Color.green.opacity(0.2))
                                        .cornerRadius(4)
                                }
                                .buttonStyle(.plain)
                                
                                Button {
                                    Task { await decline(req) }
                                } label: {
                                    Text("Decline")
                                        .font(.caption2.bold())
                                        .foregroundColor(.red)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 4)
                                        .background(Color.red.opacity(0.2))
                                        .cornerRadius(4)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.top, 4)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Pending")
        .task { await loadData() }
        .alert("Result", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
        .userActivity("com.42bank.viewPending", isActive: true) { activity in
            activity.title = "View 42 Bank Pending Requests"
            activity.isEligibleForHandoff = true
        }
    }
    
    private func loadData() async {
        isLoading = true
        do {
            let resp = try await api.fetchPending(page: 1, perPage: 10)
            requests = resp.requests
        } catch {
            print("Error: \(error)")
        }
        isLoading = false
    }
    
    private func approve(_ req: WatchPendingRequest) async {
        processingId = req.id
        do {
            let resp = try await api.approveRequest(requestId: req.id)
            if resp.success {
                requests.removeAll(where: { $0.id == req.id })
            }
            alertMessage = resp.message ?? "Approved"
        } catch {
            alertMessage = error.localizedDescription
        }
        processingId = nil
        showAlert = true
    }
    
    private func decline(_ req: WatchPendingRequest) async {
        processingId = req.id
        do {
            let resp = try await api.declineRequest(requestId: req.id)
            if resp.success {
                requests.removeAll(where: { $0.id == req.id })
            }
            alertMessage = resp.message ?? "Declined"
        } catch {
            alertMessage = error.localizedDescription
        }
        processingId = nil
        showAlert = true
    }
}
