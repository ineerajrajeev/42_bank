//
//  BiometricAuthManager.swift
//  42 Bank
//

import Foundation
import LocalAuthentication

@Observable
class BiometricAuthManager {
    
    var isUnlocked = false
    var biometricType: LABiometryType = .none
    var errorMessage: String?
    
    init() {
        checkBiometricType()
    }
    
    private func checkBiometricType() {
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            biometricType = context.biometryType
        } else {
            biometricType = .none
        }
    }
    
    var biometricName: String {
        switch biometricType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .opticID: return "Optic ID"
        default: return "Passcode"
        }
    }
    
    /// Authenticate to unlock the app on launch.
    func authenticateToUnlock() async -> Bool {
        let success = await authenticate(reason: "Unlock 42 Bank")
        if success {
            isUnlocked = true
        }
        return success
    }
    
    /// Authenticate before a sensitive action (send money, approve request).
    func authenticateForTransaction(reason: String) async -> Bool {
        return await authenticate(reason: reason)
    }
    
    private func authenticate(reason: String) async -> Bool {
        let context = LAContext()
        context.localizedFallbackTitle = "Use Passcode"
        
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            // Fallback to device passcode
            do {
                let result = try await context.evaluatePolicy(
                    .deviceOwnerAuthentication,
                    localizedReason: reason
                )
                return result
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
                return false
            }
        }
        
        do {
            let result = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            )
            return result
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
            return false
        }
    }
}
