//
//  WatchRequestMoneyView.swift
//  42 Bank Watch App
//

import SwiftUI

struct WatchRequestMoneyView: View {
    @Environment(WatchBankAPIService.self) private var api
    @Environment(\.dismiss) private var dismiss
    
    @State private var fromUser = ""
    @State private var amount = ""
    @State private var isRequesting = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isSuccess = false
    
    var body: some View {
        Form {
            Section {
                TextField("From (username)", text: $fromUser)
                    .textContentType(.username)
                
                TextField("Amount", text: $amount)
            }
            
            Section {
                Button {
                    Task { await requestMoney() }
                } label: {
                    if isRequesting {
                        ProgressView()
                    } else {
                        Text("Request")
                            .foregroundColor(.green)
                    }
                }
                .disabled(fromUser.isEmpty || amount.isEmpty || isRequesting)
            }
        }
        .navigationTitle("Request")
        .alert(isSuccess ? "Requested" : "Error", isPresented: $showAlert) {
            Button("OK") {
                if isSuccess { dismiss() }
            }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func requestMoney() async {
        guard let amt = Double(amount), amt > 0 else { return }
        isRequesting = true
        do {
            let resp = try await api.requestMoney(fromUser: fromUser, amount: amt, note: "Requested from Watch")
            isSuccess = resp.success
            alertMessage = resp.message ?? "Request sent"
        } catch {
            isSuccess = false
            alertMessage = error.localizedDescription
        }
        isRequesting = false
        showAlert = true
    }
}
