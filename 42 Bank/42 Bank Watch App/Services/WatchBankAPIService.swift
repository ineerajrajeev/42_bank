//
//  WatchBankAPIService.swift
//  42 Bank Watch App
//

import Foundation

@Observable
class WatchBankAPIService {
    
    // For watchOS simulator, use localhost. For real device, use your Mac's IP.
    static let baseURL = "http://localhost:8000"
    
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 10
        session = URLSession(configuration: config)
        decoder = JSONDecoder()
    }
    
    // MARK: - GET
    
    func fetchBalance() async throws -> WatchBalanceResponse {
        return try await get("/api/balance")
    }
    
    func fetchHistory(page: Int = 1, perPage: Int = 10) async throws -> WatchHistoryResponse {
        return try await get("/api/history?page=\(page)&per_page=\(perPage)")
    }
    
    func fetchPending(page: Int = 1, perPage: Int = 10) async throws -> WatchPendingResponse {
        return try await get("/api/pending?page=\(page)&per_page=\(perPage)")
    }
    
    // MARK: - POST
    
    func sendMoney(to: String, amount: Double, note: String) async throws -> WatchSendResponse {
        return try await post("/api/send", body: ["to": to, "amount": amount, "note": note])
    }
    
    func requestMoney(fromUser: String, amount: Double, note: String) async throws -> WatchRequestResponse {
        return try await post("/api/request", body: ["from_user": fromUser, "amount": amount, "note": note])
    }
    
    func approveRequest(requestId: String) async throws -> WatchApproveDeclineResponse {
        return try await post("/api/approve", body: ["request_id": requestId])
    }
    
    func declineRequest(requestId: String) async throws -> WatchApproveDeclineResponse {
        return try await post("/api/decline", body: ["request_id": requestId])
    }
    
    func fetchProducts() async throws -> WatchProductsResponse {
        return try await get("/api/products")
    }
    
    func openAccount(accountType: String) async throws -> WatchOpenAccountResponse {
        return try await post("/api/open-account", body: ["account_type": accountType])
    }
    
    // MARK: - Helpers
    
    private func get<T: Decodable>(_ path: String) async throws -> T {
        guard let url = URL(string: "\(Self.baseURL)\(path)") else {
            throw URLError(.badURL)
        }
        let (data, _) = try await session.data(from: url)
        return try decoder.decode(T.self, from: data)
    }
    
    private func post<T: Decodable>(_ path: String, body: [String: Any]) async throws -> T {
        guard let url = URL(string: "\(Self.baseURL)\(path)") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, _) = try await session.data(for: request)
        return try decoder.decode(T.self, from: data)
    }
}
