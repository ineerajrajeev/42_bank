//
//  ContentView.swift
//  42 Bank Watch App
//

import SwiftUI

struct ContentView: View {
    @State private var apiService = WatchBankAPIService()
    
    var body: some View {
        NavigationStack {
            WatchHomeView()
        }
        .environment(apiService)
    }
}

#Preview {
    ContentView()
}
