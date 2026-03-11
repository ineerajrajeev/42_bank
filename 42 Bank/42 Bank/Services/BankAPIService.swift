//
//  BankAPIService.swift
//  42 Bank
//

import Foundation

@Observable
class BankAPIService {
    
    // Change this to your Mac's local IP when testing on a real device
    #if targetEnvironment(simulator)
    static let baseURL = "http://localhost:8000"
    #else
    static let baseURL = "http://localhost:8000"
    #endif
    
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        session = URLSession(configuration: config)
        decoder = JSONDecoder()
    }
    
    // MARK: - GET Requests
    
    func fetchBalance() async throws -> BalanceResponse {
        return try await get("/api/balance")
    }
    
    func fetchAccounts() async throws -> AccountsResponse {
        return try await get("/api/accounts")
    }
    
    func fetchHistory(page: Int = 1, perPage: Int = 10) async throws -> HistoryResponse {
        return try await get("/api/history?page=\(page)&per_page=\(perPage)")
    }
    
    func fetchPending(page: Int = 1, perPage: Int = 10) async throws -> PendingResponse {
        return try await get("/api/pending?page=\(page)&per_page=\(perPage)")
    }
    
    func fetchProducts() async throws -> ProductsResponse {
        return try await get("/api/products")
    }
    
    // MARK: - POST Requests
    
    func sendMoney(to: String, amount: Double, note: String) async throws -> SendMoneyResponse {
        let body: [String: Any] = ["to": to, "amount": amount, "note": note]
        return try await post("/api/send", body: body)
    }
    
    func requestMoney(fromUser: String, amount: Double, note: String) async throws -> RequestMoneyResponse {
        let body: [String: Any] = ["from_user": fromUser, "amount": amount, "note": note]
        return try await post("/api/request", body: body)
    }
    
    func approveRequest(requestId: String) async throws -> ApproveDeclineResponse {
        let body: [String: Any] = ["request_id": requestId]
        return try await post("/api/approve", body: body)
    }
    
    func declineRequest(requestId: String) async throws -> ApproveDeclineResponse {
        let body: [String: Any] = ["request_id": requestId]
        return try await post("/api/decline", body: body)
    }
    
    func openAccount(accountType: String) async throws -> OpenAccountResponse {
        let body: [String: Any] = ["account_type": accountType]
        return try await post("/api/open-account", body: body)
    }
    
    // MARK: - Networking Helpers
    
    private func get<T: Decodable>(_ path: String) async throws -> T {
        guard let url = URL(string: "\(Self.baseURL)\(path)") else {
            throw APIError.invalidURL
        }
        let (data, response) = try await session.data(from: url)
        try validateResponse(response)
        return try decoder.decode(T.self, from: data)
    }
    
    private func post<T: Decodable>(_ path: String, body: [String: Any]) async throws -> T {
        guard let url = URL(string: "\(Self.baseURL)\(path)") else {
            throw APIError.invalidURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await session.data(for: request)
        try validateResponse(response)
        return try decoder.decode(T.self, from: data)
    }
    
    private func validateResponse(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        // We accept all 2xx and 4xx (validation errors are decoded by the caller)
        guard (200...499).contains(http.statusCode) else {
            throw APIError.serverError(http.statusCode)
        }
    }
}

// MARK: - Errors

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(Int)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .invalidResponse: return "Invalid server response"
        case .serverError(let code): return "Server error (\(code))"
        }
    }
}
