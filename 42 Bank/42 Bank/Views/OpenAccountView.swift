//
//  OpenAccountView.swift
//  42 Bank
//

import SwiftUI

struct OpenAccountView: View {
    @Environment(BankAPIService.self) private var api
    
    var preselectedProductId: String?
    
    @State private var products: [Product] = []
    @State private var selectedProductId: String = ""
    @State private var isLoading = true
    @State private var isOpening = false
    @State private var resultMessage: String?
    @State private var isSuccess = false
    @State private var showResult = false
    @State private var errorMessage: String?
    
    var body: some View {
        Form {
            Section {
                if isLoading {
                    ProgressView("Loading products...")
                } else {
                    Picker("Account Type", selection: $selectedProductId) {
                        Text("Select a product").tag("")
                        ForEach(products) { product in
                            HStack {
                                Text(product.name)
                                Text(String(format: "(%.1f%% APY)", product.interestRate))
                                    .foregroundColor(.secondary)
                            }
                            .tag(product.id)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }
            } header: {
                Text("Select Account Type")
            } footer: {
                Text("Choose from available banking products to open a new account.")
            }
            
            if let product = selectedProduct {
                Section("Product Details") {
                    LabeledContent("Name", value: product.name)
                    LabeledContent("Type", value: product.type.replacingOccurrences(of: "_", with: " ").capitalized)
                    LabeledContent("Interest Rate", value: String(format: "%.2f%% APY", product.interestRate))
                    Text(product.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Section {
                Button {
                    Task { await openAccount() }
                } label: {
                    HStack {
                        Spacer()
                        if isOpening {
                            ProgressView()
                                .tint(.white)
                                .padding(.trailing, 8)
                        }
                        Image(systemName: "plus.rectangle.fill")
                        Text(isOpening ? "Opening..." : "Open Account")
                            .font(.headline)
                        Spacer()
                    }
                    .foregroundColor(.white)
                    .padding(.vertical, 12)
                    .background(canOpen ? Color.teal : Color.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .disabled(!canOpen || isOpening)
            }
            .listRowBackground(Color.clear)
        }
        .navigationTitle("Open Account")
        .task {
            await loadProducts()
            if let preId = preselectedProductId {
                selectedProductId = preId
            }
        }
        .alert(isSuccess ? "Success" : "Error", isPresented: $showResult) {
            Button("OK") {
                if isSuccess {
                    selectedProductId = ""
                }
            }
        } message: {
            Text(resultMessage ?? "")
        }
    }
    
    private var selectedProduct: Product? {
        products.first { $0.id == selectedProductId }
    }
    
    private var canOpen: Bool {
        !selectedProductId.isEmpty
    }
    
    private func loadProducts() async {
        isLoading = true
        do {
            let resp = try await api.fetchProducts()
            products = resp.products
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    private func openAccount() async {
        isOpening = true
        do {
            let resp = try await api.openAccount(accountType: selectedProductId)
            resultMessage = resp.message ?? resp.errors?.joined(separator: "\n") ?? "Unknown result"
            isSuccess = resp.success
        } catch {
            resultMessage = error.localizedDescription
            isSuccess = false
        }
        isOpening = false
        showResult = true
    }
}
