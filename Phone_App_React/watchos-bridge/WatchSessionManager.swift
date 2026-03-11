import Foundation
import WatchConnectivity
import Combine

class WatchSessionManager: NSObject, ObservableObject, WCSessionDelegate {
    @Published var balance: Double = 0.0
    @Published var isReachable = false

    static let shared = WatchSessionManager()

    override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }
    
    // MARK: - API Calls mapped to React Native Bridge
    
    func fetchBalance() async throws -> Double {
        return try await withCheckedThrowingContinuation { continuation in
            sendMessage(["type": "get_balance"]) { response in
                if let success = response["success"] as? Bool, success, let bal = response["balance"] as? Double {
                    DispatchQueue.main.async { self.balance = bal }
                    continuation.resume(returning: bal)
                } else {
                    let errorMsg = response["error"] as? String ?? "Unknown error"
                    continuation.resume(throwing: NSError(domain: "WatchBridge", code: 1, userInfo: [NSLocalizedDescriptionKey: errorMsg]))
                }
            } errorHandler: { error in
                continuation.resume(throwing: error)
            }
        }
    }
    
    func sendMoney(to: String, amount: Double, note: String) async throws -> Bool {
        return try await withCheckedThrowingContinuation { continuation in
            sendMessage(["type": "send_money", "to": to, "amount": amount, "note": note]) { response in
                if let success = response["success"] as? Bool, success {
                    continuation.resume(returning: true)
                } else {
                    let errorMsg = response["error"] as? String ?? "Unknown error"
                    continuation.resume(throwing: NSError(domain: "WatchBridge", code: 1, userInfo: [NSLocalizedDescriptionKey: errorMsg]))
                }
            } errorHandler: { error in
                continuation.resume(throwing: error)
            }
        }
    }

    // MARK: - WCSession Delegate Wrapper
    private func sendMessage(_ message: [String: Any], replyHandler: (([String: Any]) -> Void)?, errorHandler: ((Error) -> Void)?) {
        guard WCSession.default.activationState == .activated else {
            errorHandler?(NSError(domain: "WatchBridge", code: 0, userInfo: [NSLocalizedDescriptionKey: "WCSession is not activated yet."]))
            return
        }
        
        guard WCSession.default.isReachable else {
            errorHandler?(NSError(domain: "WatchBridge", code: 0, userInfo: [NSLocalizedDescriptionKey: "Phone is not reachable."]))
            return
        }

        WCSession.default.sendMessage(message, replyHandler: replyHandler, errorHandler: errorHandler)
    }

    // MARK: - WCSessionDelegate
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async {
            self.isReachable = session.isReachable
        }
    }
    
    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isReachable = session.isReachable
        }
    }
}
