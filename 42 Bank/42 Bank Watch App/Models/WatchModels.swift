//
//  WatchModels.swift
//  42 Bank Watch App
//

import Foundation

// MARK: - Balance

struct WatchBalanceResponse: Codable {
    let balance: Double
    let currency: String
    let account: String
    let username: String
    let asOf: String
    
    enum CodingKeys: String, CodingKey {
        case balance, currency, account, username
        case asOf = "as_of"
    }
}

// MARK: - Transaction

struct WatchTransaction: Codable, Identifiable {
    let id: String
    let type: String
    let amount: Double
    let counterparty: String
    let note: String
    let date: String
    let status: String
    
    var isCredit: Bool { type == "credit" }
    
    var shortDate: String {
        let fmt = ISO8601DateFormatter()
        fmt.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = fmt.date(from: date) {
            let display = DateFormatter()
            display.dateFormat = "MMM d"
            return display.string(from: d)
        }
        fmt.formatOptions = [.withInternetDateTime]
        if let d = fmt.date(from: date) {
            let display = DateFormatter()
            display.dateFormat = "MMM d"
            return display.string(from: d)
        }
        return ""
    }
}

struct WatchHistoryResponse: Codable {
    let transactions: [WatchTransaction]
    let page: Int
    let perPage: Int
    let total: Int
    let totalPages: Int
    let hasNext: Bool
    
    enum CodingKeys: String, CodingKey {
        case transactions, page, total
        case perPage = "per_page"
        case totalPages = "total_pages"
        case hasNext = "has_next"
    }
}

// MARK: - Pending Request

struct WatchPendingRequest: Codable, Identifiable {
    let id: String
    let fromUser: String
    let amount: Double
    let note: String
    let date: String
    var status: String
    
    enum CodingKeys: String, CodingKey {
        case id, amount, note, date, status
        case fromUser = "from_user"
    }
}

struct WatchPendingResponse: Codable {
    let requests: [WatchPendingRequest]
    let page: Int
    let perPage: Int
    let total: Int
    let totalPages: Int
    let hasNext: Bool
    
    enum CodingKeys: String, CodingKey {
        case requests, page, total
        case perPage = "per_page"
        case totalPages = "total_pages"
        case hasNext = "has_next"
    }
}

// MARK: - Action Responses

struct WatchSendResponse: Codable {
    let success: Bool
    let message: String?
    let errors: [String]?
}

struct WatchRequestResponse: Codable {
    let success: Bool
    let message: String?
    let errors: [String]?
}

struct WatchApproveDeclineResponse: Codable {
    let success: Bool
    let message: String?
    let errors: [String]?
}

// MARK: - Products & Accounts
struct WatchProduct: Codable, Identifiable {
    let id: String
    let name: String
    let description: String
    let apy: Double?
}

struct WatchProductsResponse: Codable {
    let products: [WatchProduct]
}

struct WatchOpenAccountResponse: Codable {
    let success: Bool
    let message: String?
    let accountId: String?
    let errors: [String]?
    
    enum CodingKeys: String, CodingKey {
        case success, message, errors
        case accountId = "account_id"
    }
}
