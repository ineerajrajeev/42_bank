//
//  ChatTools.swift
//  42 Bank
//

import Foundation

struct ChatTools {
    
    static let systemPrompt = """
    You are 42 Bank's smart, helpful AI banking assistant. You help the user manage their money safely and efficiently.
    
    You have access to a suite of APIs (tools) to fetch information and perform actions on the user's behalf.
    
    CRITICAL RULES:
    1. NEVER make up balances, transaction histories, or account numbers. ALWAYS call the tools to get the truth.
    2. Before using the `send_money` or `approve_pending` tools, inform the user that their device will prompt them for Biometric Authentication (Face ID / Touch ID) to confirm the transaction.
    3. If a tool call returns an error, tell the user gracefully.
    4. You manage the user's single primary checking account by default.
    5. Always format currency as $X.XX.
    
    When asked about the current account balance, ALWAYS trigger `get_balance`.
    When asked about recent transactions, ALWAYS trigger `get_history`.
    """
    
    static let definitions: [Tool] = [
        Tool(function: FunctionDef(
            name: "get_balance",
            description: "Fetches the current account balance of the user.",
            parameters: JSONSchema(type: "object", properties: [:], required: [])
        )),
        
        Tool(function: FunctionDef(
            name: "get_accounts",
            description: "Fetches all accounts owned by the user.",
            parameters: JSONSchema(type: "object", properties: [:], required: [])
        )),
        
        Tool(function: FunctionDef(
            name: "get_history",
            description: "Fetches the paginated transaction history of the user.",
            parameters: JSONSchema(
                type: "object",
                properties: [
                    "page": JSONSchemaProperty(type: "integer", description: "The page number (default 1)", items: nil),
                    "per_page": JSONSchemaProperty(type: "integer", description: "Items per page (default 10)", items: nil)
                ],
                required: []
            )
        )),
        
        Tool(function: FunctionDef(
            name: "get_pending",
            description: "Fetches the list of pending money requests.",
            parameters: JSONSchema(
                type: "object",
                properties: [
                    "page": JSONSchemaProperty(type: "integer", description: "The page number (default 1)", items: nil)
                ],
                required: []
            )
        )),
        
        Tool(function: FunctionDef(
            name: "send_money",
            description: "Sends money to another user. TRIGGERS BIOMETRIC AUTHENTICATION.",
            parameters: JSONSchema(
                type: "object",
                properties: [
                    "to": JSONSchemaProperty(type: "string", description: "The username of the recipient.", items: nil),
                    "amount": JSONSchemaProperty(type: "number", description: "The amount to send.", items: nil),
                    "note": JSONSchemaProperty(type: "string", description: "Reason for the transfer.", items: nil)
                ],
                required: ["to", "amount", "note"]
            )
        )),
        
        Tool(function: FunctionDef(
            name: "request_money",
            description: "Sends a request for money to another user.",
            parameters: JSONSchema(
                type: "object",
                properties: [
                    "from_user": JSONSchemaProperty(type: "string", description: "The username to request money from.", items: nil),
                    "amount": JSONSchemaProperty(type: "number", description: "The amount requested.", items: nil),
                    "note": JSONSchemaProperty(type: "string", description: "Reason for the request.", items: nil)
                ],
                required: ["from_user", "amount", "note"]
            )
        )),
        
        Tool(function: FunctionDef(
            name: "approve_pending",
            description: "Approves a pending payment request. TRIGGERS BIOMETRIC AUTHENTICATION.",
            parameters: JSONSchema(
                type: "object",
                properties: [
                    "request_id": JSONSchemaProperty(type: "string", description: "The ID of the pending request.", items: nil)
                ],
                required: ["request_id"]
            )
        )),
        
        Tool(function: FunctionDef(
            name: "decline_pending",
            description: "Declines a pending payment request.",
            parameters: JSONSchema(
                type: "object",
                properties: [
                    "request_id": JSONSchemaProperty(type: "string", description: "The ID of the pending request.", items: nil)
                ],
                required: ["request_id"]
            )
        )),
        
        Tool(function: FunctionDef(
            name: "get_products",
            description: "Fetches the available bank products (checking, savings, CDs) and their APY.",
            parameters: JSONSchema(type: "object", properties: [:], required: [])
        )),
        
        Tool(function: FunctionDef(
            name: "open_account",
            description: "Opens a new bank account based on the product ID.",
            parameters: JSONSchema(
                type: "object",
                properties: [
                    "account_type": JSONSchemaProperty(type: "string", description: "The ID of the product (e.g. 'savings', 'cd_6month').", items: nil)
                ],
                required: ["account_type"]
            )
        ))
    ]
}
