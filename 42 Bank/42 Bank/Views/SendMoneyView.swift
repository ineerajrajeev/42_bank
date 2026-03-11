//
//  SendMoneyView.swift
//  42 Bank
//

import SwiftUI

struct SendMoneyView: View {
    @Environment(BankAPIService.self) private var api
    @Environment(BiometricAuthManager.self) private var auth
    
    @State private var recipient = ""
    @State private var amount = ""
    @State private var note = ""
    @State private var isSending = false
    @State private var resultMessage: String?
    @State private var isSuccess = false
    @State private var showResult = false
    
    var body: some View {
        Form {
            Section {
                HStack {
                    Image(systemName: "person.fill")
                        .foregroundColor(.teal)
                        .frame(width: 24)
                    TextField("Recipient username", text: $recipient)
                        .textContentType(.username)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }
                
                HStack {
                    Image(systemName: "dollarsign.circle.fill")
                        .foregroundColor(.green)
                        .frame(width: 24)
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                }
                
                HStack(alignment: .top) {
                    Image(systemName: "note.text")
                        .foregroundColor(.orange)
                        .frame(width: 24)
                        .padding(.top, 2)
                    TextField("Note (e.g. Dinner split)", text: $note, axis: .vertical)
                        .lineLimit(2...4)
                }
            } header: {
                Text("Transfer Details")
            } footer: {
                Text("Biometric authentication is required to confirm the transfer.")
                    .font(.caption2)
            }
            
            Section {
                Button {
                    Task { await sendMoney() }
                } label: {
                    HStack {
                        Spacer()
                        if isSending {
                            ProgressView()
                                .tint(.white)
                                .padding(.trailing, 8)
                        }
                        Image(systemName: "paperplane.fill")
                        Text(isSending ? "Sending..." : "Send Money")
                            .font(.headline)
                        Spacer()
                    }
                    .foregroundColor(.white)
                    .padding(.vertical, 12)
                    .background(canSend ? Color.teal : Color.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .disabled(!canSend || isSending)
            }
            .listRowBackground(Color.clear)
        }
        .navigationTitle("Send Money")
        .alert(isSuccess ? "Success" : "Error", isPresented: $showResult) {
            Button("OK") {
                if isSuccess {
                    recipient = ""
                    amount = ""
                    note = ""
                }
            }
        } message: {
            Text(resultMessage ?? "")
        }
    }
    
    private var canSend: Bool {
        !recipient.trimmingCharacters(in: .whitespaces).isEmpty &&
        (Double(amount) ?? 0) > 0 &&
        !note.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    private func sendMoney() async {
        guard let amountValue = Double(amount), amountValue > 0 else { return }
        
        // Biometric auth before sending
        let authorized = await auth.authenticateForTransaction(
            reason: "Send $\(String(format: "%.2f", amountValue)) to \(recipient)"
        )
        guard authorized else {
            resultMessage = "Authentication failed. Transfer cancelled."
            isSuccess = false
            showResult = true
            return
        }
        
        isSending = true
        do {
            let resp = try await api.sendMoney(
                to: recipient.trimmingCharacters(in: .whitespaces),
                amount: amountValue,
                note: note.trimmingCharacters(in: .whitespaces)
            )
            resultMessage = resp.message ?? resp.errors?.joined(separator: "\n") ?? "Unknown result"
            isSuccess = resp.success
        } catch {
            resultMessage = error.localizedDescription
            isSuccess = false
        }
        isSending = false
        showResult = true
    }
}
