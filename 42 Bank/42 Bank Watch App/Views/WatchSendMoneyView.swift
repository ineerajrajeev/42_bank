//
//  WatchSendMoneyView.swift
//  42 Bank Watch App
//

import SwiftUI

struct WatchSendMoneyView: View {
    @Environment(WatchBankAPIService.self) private var api
    @Environment(\.dismiss) private var dismiss
    
    @State private var recipient = ""
    @State private var amount = ""
    @State private var isSending = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isSuccess = false
    
    var body: some View {
        Form {
            Section {
                TextField("To (username)", text: $recipient)
                    .textContentType(.username)
                
                TextField("Amount", text: $amount)
            }
            
            Section {
                Button {
                    Task { await sendMoney() }
                } label: {
                    if isSending {
                        ProgressView()
                    } else {
                        Text("Send")
                            .foregroundColor(.orange)
                    }
                }
                .disabled(recipient.isEmpty || amount.isEmpty || isSending)
            }
        }
        .navigationTitle("Send")
        .alert(isSuccess ? "Sent" : "Error", isPresented: $showAlert) {
            Button("OK") {
                if isSuccess { dismiss() }
            }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func sendMoney() async {
        guard let amt = Double(amount), amt > 0 else { return }
        isSending = true
        do {
            let resp = try await api.sendMoney(to: recipient, amount: amt, note: "Sent from Watch")
            isSuccess = resp.success
            alertMessage = resp.message ?? "Transfer complete"
        } catch {
            isSuccess = false
            alertMessage = error.localizedDescription
        }
        isSending = false
        showAlert = true
    }
}
