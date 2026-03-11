"""
Dummy Flask server for iOS/watchOS app testing.
Returns structured JSON for all banking operations.
"""

from flask import Flask, request, jsonify
import uuid
import random
from datetime import datetime, timedelta

app = Flask(__name__)

# ─── Dummy Data ───────────────────────────────────────────────────────────────

USERS = {
    "alice": {"balance": 1000.00, "username": "alice", "full_name": "Alice Johnson"},
    "bob": {"balance": 500.00, "username": "bob", "full_name": "Bob Smith"},
}

CURRENT_USER = "alice"

def _generate_transactions(count=50):
    """Generate a list of dummy transactions."""
    txns = []
    names = ["bob", "charlie", "diana", "eve", "frank", "grace"]
    notes = [
        "Dinner split", "Rent payment", "Coffee", "Groceries",
        "Movie tickets", "Gym membership", "Uber ride", "Birthday gift",
        "Freelance work", "Utilities bill", "Concert tickets", "Lunch",
        "Book purchase", "Phone bill", "Subscription"
    ]
    for i in range(count):
        is_credit = random.choice([True, False])
        amount = round(random.uniform(5.0, 500.0), 2)
        counterparty = random.choice(names)
        txns.append({
            "id": str(uuid.uuid4()),
            "type": "credit" if is_credit else "debit",
            "amount": amount,
            "counterparty": counterparty,
            "note": random.choice(notes),
            "date": (datetime.now() - timedelta(days=i, hours=random.randint(0, 23))).isoformat(),
            "status": "completed"
        })
    return txns

def _generate_pending_requests(count=25):
    """Generate dummy pending payment requests."""
    reqs = []
    names = ["bob", "charlie", "diana", "eve", "frank"]
    notes = [
        "Dinner split", "Rent share", "Concert tickets",
        "Group gift", "Trip expenses", "Utilities", "Parking fee"
    ]
    for i in range(count):
        reqs.append({
            "id": str(uuid.uuid4()),
            "from_user": random.choice(names),
            "amount": round(random.uniform(10.0, 300.0), 2),
            "note": random.choice(notes),
            "date": (datetime.now() - timedelta(days=i)).isoformat(),
            "status": "pending"
        })
    return reqs

# Pre-generate data so it stays consistent across requests
TRANSACTIONS = _generate_transactions(50)
PENDING_REQUESTS = _generate_pending_requests(25)

PRODUCTS = [
    {"id": "savings", "name": "High-Yield Savings", "type": "savings", "interest_rate": 4.5, "description": "Earn 4.5% APY on your savings with no minimum balance."},
    {"id": "checking", "name": "Premium Checking", "type": "checking", "interest_rate": 0.5, "description": "Fee-free checking with unlimited transactions and ATM access."},
    {"id": "money_market", "name": "Money Market Account", "type": "money_market", "interest_rate": 3.8, "description": "Higher rates with check-writing privileges."},
    {"id": "cd_6month", "name": "6-Month CD", "type": "certificate_of_deposit", "interest_rate": 5.0, "description": "Lock in 5.0% APY for 6 months."},
    {"id": "cd_12month", "name": "12-Month CD", "type": "certificate_of_deposit", "interest_rate": 5.25, "description": "Lock in 5.25% APY for 12 months."},
]

ACCOUNTS = [
    {"id": "acc_checking_1", "type": "checking", "name": "Primary Checking", "balance": 1000.00, "currency": "USD"},
    {"id": "acc_savings_1", "type": "savings", "name": "Emergency Fund", "balance": 5420.50, "currency": "USD"},
]


# ─── API Routes ───────────────────────────────────────────────────────────────

@app.route("/health", methods=["GET"])
def health():
    return jsonify({
        "status": "healthy",
        "version": "1.0.0",
        "timestamp": datetime.now().isoformat()
    })


@app.route("/api/balance", methods=["GET"])
def get_balance():
    return jsonify({
        "balance": USERS[CURRENT_USER]["balance"],
        "currency": "USD",
        "account": "checking",
        "username": CURRENT_USER,
        "as_of": datetime.now().isoformat()
    })


@app.route("/api/accounts", methods=["GET"])
def get_accounts():
    return jsonify({
        "accounts": ACCOUNTS,
        "total": len(ACCOUNTS)
    })


@app.route("/api/history", methods=["GET"])
def get_history():
    page = request.args.get("page", 1, type=int)
    per_page = request.args.get("per_page", 10, type=int)
    
    start = (page - 1) * per_page
    end = start + per_page
    page_items = TRANSACTIONS[start:end]
    
    return jsonify({
        "transactions": page_items,
        "page": page,
        "per_page": per_page,
        "total": len(TRANSACTIONS),
        "total_pages": (len(TRANSACTIONS) + per_page - 1) // per_page,
        "has_next": end < len(TRANSACTIONS)
    })


@app.route("/api/pending", methods=["GET"])
def get_pending():
    page = request.args.get("page", 1, type=int)
    per_page = request.args.get("per_page", 10, type=int)
    
    # Filter only pending items
    pending = [r for r in PENDING_REQUESTS if r["status"] == "pending"]
    start = (page - 1) * per_page
    end = start + per_page
    page_items = pending[start:end]
    
    return jsonify({
        "requests": page_items,
        "page": page,
        "per_page": per_page,
        "total": len(pending),
        "total_pages": (len(pending) + per_page - 1) // per_page,
        "has_next": end < len(pending)
    })


@app.route("/api/send", methods=["POST"])
def send_money():
    data = request.json or {}
    to = data.get("to", "").strip()
    amount = data.get("amount", 0)
    note = data.get("note", "").strip()
    
    # Validation
    errors = []
    if not to:
        errors.append("Recipient username is required.")
    if not isinstance(amount, (int, float)) or amount <= 0:
        errors.append("Amount must be a positive number.")
    if not note:
        errors.append("A note/description is required.")
    
    if errors:
        return jsonify({"success": False, "errors": errors}), 400
    
    if to not in USERS and to not in ["charlie", "diana", "eve", "frank", "grace"]:
        return jsonify({"success": False, "errors": [f"User '{to}' not found."]}), 404
    
    if amount > USERS[CURRENT_USER]["balance"]:
        return jsonify({
            "success": False,
            "errors": [f"Insufficient funds. Balance: ${USERS[CURRENT_USER]['balance']:.2f}"]
        }), 400
    
    # "Process" the transfer
    USERS[CURRENT_USER]["balance"] -= amount
    ACCOUNTS[0]["balance"] -= amount
    
    txn = {
        "id": str(uuid.uuid4()),
        "type": "debit",
        "amount": amount,
        "counterparty": to,
        "note": note,
        "date": datetime.now().isoformat(),
        "status": "completed"
    }
    TRANSACTIONS.insert(0, txn)
    
    return jsonify({
        "success": True,
        "message": f"Transferred ${amount:.2f} to {to}.",
        "transaction": txn,
        "new_balance": USERS[CURRENT_USER]["balance"]
    })


@app.route("/api/request", methods=["POST"])
def request_money():
    data = request.json or {}
    from_user = data.get("from_user", "").strip()
    amount = data.get("amount", 0)
    note = data.get("note", "").strip()
    
    errors = []
    if not from_user:
        errors.append("Username to request from is required.")
    if not isinstance(amount, (int, float)) or amount <= 0:
        errors.append("Amount must be a positive number.")
    if not note:
        errors.append("A note/reason is required.")
    
    if errors:
        return jsonify({"success": False, "errors": errors}), 400
    
    req = {
        "id": str(uuid.uuid4()),
        "from_user": from_user,
        "amount": amount,
        "note": note,
        "date": datetime.now().isoformat(),
        "status": "pending"
    }
    PENDING_REQUESTS.insert(0, req)
    
    return jsonify({
        "success": True,
        "message": f"Requested ${amount:.2f} from {from_user}.",
        "request": req
    })


@app.route("/api/approve", methods=["POST"])
def approve_request():
    data = request.json or {}
    request_id = data.get("request_id", "").strip()
    
    if not request_id:
        return jsonify({"success": False, "errors": ["request_id is required."]}), 400
    
    for req in PENDING_REQUESTS:
        if req["id"] == request_id and req["status"] == "pending":
            req["status"] = "approved"
            # Add to transactions
            txn = {
                "id": str(uuid.uuid4()),
                "type": "debit",
                "amount": req["amount"],
                "counterparty": req["from_user"],
                "note": f"Approved: {req['note']}",
                "date": datetime.now().isoformat(),
                "status": "completed"
            }
            TRANSACTIONS.insert(0, txn)
            return jsonify({
                "success": True,
                "message": f"Payment of ${req['amount']:.2f} to {req['from_user']} approved.",
                "transaction": txn
            })
    
    return jsonify({"success": False, "errors": ["Request not found or already processed."]}), 404


@app.route("/api/decline", methods=["POST"])
def decline_request():
    data = request.json or {}
    request_id = data.get("request_id", "").strip()
    
    if not request_id:
        return jsonify({"success": False, "errors": ["request_id is required."]}), 400
    
    for req in PENDING_REQUESTS:
        if req["id"] == request_id and req["status"] == "pending":
            req["status"] = "declined"
            return jsonify({
                "success": True,
                "message": f"Request from {req['from_user']} for ${req['amount']:.2f} declined."
            })
    
    return jsonify({"success": False, "errors": ["Request not found or already processed."]}), 404


@app.route("/api/products", methods=["GET"])
def get_products():
    return jsonify({
        "products": PRODUCTS,
        "total": len(PRODUCTS)
    })


@app.route("/v1/chat/completions", methods=["POST"])
def chat_completions():
    """Mock Foundation Model endpoint simulating OpenAI tool calling."""
    data = request.json or {}
    messages = data.get("messages", [])
    
    if not messages:
        return jsonify({"error": "No messages provided"}), 400
        
    # Get the last message
    last_message = messages[-1]
    
    # Check if the last message is a tool response, if so, summarize it
    if last_message.get("role") == "tool":
        content = "Here is the result: " + str(last_message.get("content", ""))
        return jsonify({
            "id": f"chatcmpl-{uuid.uuid4()}",
            "object": "chat.completion",
            "created": int(datetime.now().timestamp()),
            "model": data.get("model", "mock-model"),
            "choices": [{
                "index": 0,
                "message": {"role": "assistant", "content": content},
                "finish_reason": "stop"
            }]
        })
    
    # Otherwise, parse the user's prompt to simulate a tool call
    user_text = last_message.get("content", "").lower()
    tool_calls = []
    
    if "balance" in user_text:
        tool_calls.append({
            "id": f"call_{uuid.uuid4().hex[:8]}",
            "type": "function",
            "function": {"name": "get_balance", "arguments": "{}"}
        })
    elif "history" in user_text or "transactions" in user_text:
        tool_calls.append({
            "id": f"call_{uuid.uuid4().hex[:8]}",
            "type": "function",
            "function": {"name": "get_history", "arguments": '{"page": 1, "per_page": 5}'}
        })
    elif "send" in user_text or "transfer" in user_text:
        # Extremely basic parsing for simulation
        tool_calls.append({
            "id": f"call_{uuid.uuid4().hex[:8]}",
            "type": "function",
            "function": {
                "name": "send_money", 
                "arguments": '{"to": "bob", "amount": 50.0, "note": "Dinner"}'
            }
        })
    
    # If we decided to call tools, return them
    if tool_calls:
        return jsonify({
            "id": f"chatcmpl-{uuid.uuid4()}",
            "object": "chat.completion",
            "created": int(datetime.now().timestamp()),
            "model": data.get("model", "mock-model"),
            "choices": [{
                "index": 0,
                "message": {
                    "role": "assistant", 
                    "content": None,
                    "tool_calls": tool_calls
                },
                "finish_reason": "tool_calls"
            }]
        })
    
    # Otherwise return a generic text response
    return jsonify({
        "id": f"chatcmpl-{uuid.uuid4()}",
        "object": "chat.completion",
        "created": int(datetime.now().timestamp()),
        "model": data.get("model", "mock-model"),
        "choices": [{
            "index": 0,
            "message": {
                "role": "assistant", 
                "content": "I am the dummy LLM. Ask me to check your balance, view history, or send money!"
            },
            "finish_reason": "stop"
        }]
    })


@app.route("/api/open-account", methods=["POST"])
def open_account():
    data = request.json or {}
    account_type = data.get("account_type", "").strip()
    
    if not account_type:
        return jsonify({"success": False, "errors": ["account_type is required."]}), 400
    
    valid_types = [p["id"] for p in PRODUCTS]
    if account_type not in valid_types:
        return jsonify({
            "success": False,
            "errors": [f"Invalid account type '{account_type}'. Valid: {', '.join(valid_types)}"]
        }), 400
    
    product = next(p for p in PRODUCTS if p["id"] == account_type)
    new_account = {
        "id": f"acc_{account_type}_{uuid.uuid4().hex[:6]}",
        "type": product["type"],
        "name": product["name"],
        "balance": 0.00,
        "currency": "USD"
    }
    ACCOUNTS.append(new_account)
    
    return jsonify({
        "success": True,
        "message": f"Opened new {product['name']} account.",
        "account": new_account
    })


if __name__ == "__main__":
    print("\n📱 42 Bank - Dummy iOS/watchOS API Server")
    print("=" * 45)
    print(f"  GET  /health")
    print(f"  GET  /api/balance")
    print(f"  GET  /api/accounts")
    print(f"  GET  /api/history?page=1&per_page=10")
    print(f"  GET  /api/pending?page=1&per_page=10")
    print(f"  POST /api/send")
    print(f"  POST /api/request")
    print(f"  POST /api/approve")
    print(f"  POST /api/decline")
    print(f"  GET  /api/products")
    print(f"  POST /api/open-account")
    print("=" * 45)
    app.run(host="0.0.0.0", port=8000, debug=True)
