//
//  Models.swift
//  42 Bank
//

import Foundation

// MARK: - Account

struct Account: Codable, Identifiable {
    let id: String
    let type: String
    let name: String
    let balance: Double
    let currency: String
}

struct AccountsResponse: Codable {
    let accounts: [Account]
    let total: Int
}

// MARK: - Balance

struct BalanceResponse: Codable {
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

struct Transaction: Codable, Identifiable {
    let id: String
    let type: String           // "credit" or "debit"
    let amount: Double
    let counterparty: String
    let note: String
    let date: String
    let status: String
    
    var isCredit: Bool { type == "credit" }
    
    var formattedDate: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = formatter.date(from: date) {
            let display = DateFormatter()
            display.dateStyle = .medium
            display.timeStyle = .short
            return display.string(from: d)
        }
        // Fallback: try without fractional seconds
        formatter.formatOptions = [.withInternetDateTime]
        if let d = formatter.date(from: date) {
            let display = DateFormatter()
            display.dateStyle = .medium
            display.timeStyle = .short
            return display.string(from: d)
        }
        return date
    }
}

struct HistoryResponse: Codable {
    let transactions: [Transaction]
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

struct PendingRequest: Codable, Identifiable {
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
    
    var formattedDate: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = formatter.date(from: date) {
            let display = DateFormatter()
            display.dateStyle = .medium
            display.timeStyle = .short
            return display.string(from: d)
        }
        formatter.formatOptions = [.withInternetDateTime]
        if let d = formatter.date(from: date) {
            let display = DateFormatter()
            display.dateStyle = .medium
            display.timeStyle = .short
            return display.string(from: d)
        }
        return date
    }
}

struct PendingResponse: Codable {
    let requests: [PendingRequest]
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

// MARK: - Product

struct Product: Codable, Identifiable {
    let id: String
    let name: String
    let type: String
    let interestRate: Double
    let description: String
    
    enum CodingKeys: String, CodingKey {
        case id, name, type, description
        case interestRate = "interest_rate"
    }
}

struct ProductsResponse: Codable {
    let products: [Product]
    let total: Int
}

// MARK: - Action Responses

struct SendMoneyResponse: Codable {
    let success: Bool
    let message: String?
    let transaction: Transaction?
    let newBalance: Double?
    let errors: [String]?
    
    enum CodingKeys: String, CodingKey {
        case success, message, transaction, errors
        case newBalance = "new_balance"
    }
}

struct RequestMoneyResponse: Codable {
    let success: Bool
    let message: String?
    let request: PendingRequest?
    let errors: [String]?
}

struct ApproveDeclineResponse: Codable {
    let success: Bool
    let message: String?
    let transaction: Transaction?
    let errors: [String]?
}

struct OpenAccountResponse: Codable {
    let success: Bool
    let message: String?
    let account: Account?
    let errors: [String]?
}

// MARK: - Health

struct HealthResponse: Codable {
    let status: String
    let version: String
    let timestamp: String
}
