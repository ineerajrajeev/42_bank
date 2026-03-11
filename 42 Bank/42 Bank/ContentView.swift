//
//  ContentView.swift
//  42 Bank
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Home", systemImage: "house.fill", value: 0) {
                NavigationStack {
                    HomeView()
                }
            }
            
            Tab("History", systemImage: "clock.arrow.circlepath", value: 1) {
                NavigationStack {
                    TransactionHistoryView()
                }
            }
            
            Tab("Transfer", systemImage: "arrow.left.arrow.right", value: 2) {
                NavigationStack {
                    TransferHubView()
                }
            }
            
            Tab("Assistant", systemImage: "sparkles", value: 3) {
                NavigationStack {
                    ChatView()
                }
            }
            
            Tab("Profile", systemImage: "person.circle.fill", value: 4) {
                NavigationStack {
                    ProfileView()
                }
            }
        }
        .tint(.teal)
    }
}

// MARK: - Transfer Hub (Send / Request)

struct TransferHubView: View {
    @State private var selectedSegment = 0
    
    var body: some View {
        VStack(spacing: 0) {
            Picker("Transfer Type", selection: $selectedSegment) {
                Text("Send").tag(0)
                Text("Request").tag(1)
            }
            .pickerStyle(.segmented)
            .padding()
            
            if selectedSegment == 0 {
                SendMoneyView()
            } else {
                RequestMoneyView()
            }
        }
        .navigationTitle("Transfer")
    }
}

#Preview {
    ContentView()
        .environment(BankAPIService())
        .environment(BiometricAuthManager())
}
