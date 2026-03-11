//
//  _2_BankApp.swift
//  42 Bank
//

import SwiftUI
import LocalAuthentication

@main
struct _2_BankApp: App {
    @State private var apiService = BankAPIService()
    @State private var authManager = BiometricAuthManager()
    
    var body: some Scene {
        WindowGroup {
            if authManager.isUnlocked {
                ContentView()
                    .environment(apiService)
                    .environment(authManager)
            } else {
                LockScreenView()
                    .environment(authManager)
            }
        }
    }
}

// MARK: - Lock Screen

struct LockScreenView: View {
    @Environment(BiometricAuthManager.self) private var auth
    @State private var isAuthenticating = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.07, green: 0.07, blue: 0.15), Color(red: 0.12, green: 0.10, blue: 0.25)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 32) {
                Spacer()
                
                Image(systemName: "building.columns.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(
                        LinearGradient(colors: [.teal, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                
                VStack(spacing: 8) {
                    Text("42 Bank")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                    
                    Text("Secure Banking")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Button {
                    isAuthenticating = true
                    Task {
                        _ = await auth.authenticateToUnlock()
                        isAuthenticating = false
                    }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: auth.biometricType == .faceID ? "faceid" : "touchid")
                            .font(.title2)
                        Text("Unlock with \(auth.biometricName)")
                            .font(.headline)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(colors: [.teal, .blue], startPoint: .leading, endPoint: .trailing)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(isAuthenticating)
                .padding(.horizontal, 32)
                
                if let error = auth.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                Spacer()
                    .frame(height: 60)
            }
        }
        .task {
            _ = await auth.authenticateToUnlock()
        }
    }
}
