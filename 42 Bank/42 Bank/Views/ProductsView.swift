//
//  ProductsView.swift
//  42 Bank
//

import SwiftUI

struct ProductsView: View {
    @Environment(BankAPIService.self) private var api
    
    @State private var products: [Product] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    
    var body: some View {
        List {
            if isLoading {
                ForEach(0..<5, id: \.self) { _ in
                    placeholderRow
                }
            } else {
                ForEach(products) { product in
                    NavigationLink(destination: OpenAccountView(preselectedProductId: product.id)) {
                        productRow(product)
                    }
                }
            }
            
            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Bank Products")
        .task { await loadProducts() }
    }
    
    private var placeholderRow: some View {
        VStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 3).fill(Color.gray.opacity(0.2)).frame(width: 120, height: 14)
            RoundedRectangle(cornerRadius: 3).fill(Color.gray.opacity(0.15)).frame(height: 12)
        }
        .redacted(reason: .placeholder)
    }
    
    private func productRow(_ product: Product) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(product.name)
                    .font(.subheadline.bold())
                Spacer()
                Text("\(product.interestRate, specifier: "%.1f")% APY")
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.teal)
                    .clipShape(Capsule())
            }
            
            Text(product.description)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(product.type.replacingOccurrences(of: "_", with: " ").capitalized)
                .font(.caption2)
                .foregroundColor(.teal)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.teal.opacity(0.1))
                .clipShape(Capsule())
        }
        .padding(.vertical, 4)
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
}
