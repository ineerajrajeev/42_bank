//
//  RequestMoneyView.swift
//  42 Bank
//

import SwiftUI

struct RequestMoneyView: View {
    @Environment(BankAPIService.self) private var api
    
    @State private var fromUser = ""
    @State private var amount = ""
    @State private var note = ""
    @State private var isRequesting = false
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
                    TextField("Request from (username)", text: $fromUser)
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
                    TextField("Reason (e.g. Rent share)", text: $note, axis: .vertical)
                        .lineLimit(2...4)
                }
            } header: {
                Text("Request Details")
            }
            
            Section {
                Button {
                    Task { await requestMoney() }
                } label: {
                    HStack {
                        Spacer()
                        if isRequesting {
                            ProgressView()
                                .tint(.white)
                                .padding(.trailing, 8)
                        }
                        Image(systemName: "arrow.down.circle.fill")
                        Text(isRequesting ? "Requesting..." : "Request Money")
                            .font(.headline)
                        Spacer()
                    }
                    .foregroundColor(.white)
                    .padding(.vertical, 12)
                    .background(canRequest ? Color.green : Color.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .disabled(!canRequest || isRequesting)
            }
            .listRowBackground(Color.clear)
        }
        .navigationTitle("Request Money")
        .alert(isSuccess ? "Success" : "Error", isPresented: $showResult) {
            Button("OK") {
                if isSuccess {
                    fromUser = ""
                    amount = ""
                    note = ""
                }
            }
        } message: {
            Text(resultMessage ?? "")
        }
    }
    
    private var canRequest: Bool {
        !fromUser.trimmingCharacters(in: .whitespaces).isEmpty &&
        (Double(amount) ?? 0) > 0 &&
        !note.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    private func requestMoney() async {
        guard let amountValue = Double(amount), amountValue > 0 else { return }
        
        isRequesting = true
        do {
            let resp = try await api.requestMoney(
                fromUser: fromUser.trimmingCharacters(in: .whitespaces),
                amount: amountValue,
                note: note.trimmingCharacters(in: .whitespaces)
            )
            resultMessage = resp.message ?? resp.errors?.joined(separator: "\n") ?? "Unknown result"
            isSuccess = resp.success
        } catch {
            resultMessage = error.localizedDescription
            isSuccess = false
        }
        isRequesting = false
        showResult = true
    }
}
