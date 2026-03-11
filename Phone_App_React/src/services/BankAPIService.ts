import axios from 'axios';

// Change this to your Mac's local IP when testing on a real device
const API_BASE_URL = 'http://localhost:8000';

const apiClient = axios.create({
    baseURL: API_BASE_URL,
    timeout: 15000,
    headers: {
        'Content-Type': 'application/json',
    },
});

export interface Account {
    id: string;
    type: string;
    name: string;
    balance: number;
    currency: string;
}

export interface AccountsResponse {
    accounts: Account[];
    total: number;
}

export interface BalanceResponse {
    balance: number;
    currency: string;
    account: string;
    username: string;
    as_of: string;
}

export interface Transaction {
    id: string;
    type: string;
    amount: number;
    counterparty: string;
    note: string;
    date: string;
    status: string;
}

export interface HistoryResponse {
    transactions: Transaction[];
    page: number;
    per_page: number;
    total: number;
    total_pages: number;
    has_next: boolean;
}

export interface PendingRequest {
    id: string;
    from_user: string;
    amount: number;
    note: string;
    date: string;
    status: string;
}

export interface PendingResponse {
    requests: PendingRequest[];
    page: number;
    per_page: number;
    total: number;
    total_pages: number;
    has_next: boolean;
}

export interface Product {
    id: string;
    name: string;
    type: string;
    interest_rate: number;
    description: string;
}

export interface ProductsResponse {
    products: Product[];
    total: number;
}

export interface SendMoneyResponse {
    success: boolean;
    message?: string;
    transaction?: Transaction;
    new_balance?: number;
    errors?: string[];
}

export interface RequestMoneyResponse {
    success: boolean;
    message?: string;
    request?: PendingRequest;
    errors?: string[];
}

export interface ApproveDeclineResponse {
    success: boolean;
    message?: string;
    transaction?: Transaction;
    errors?: string[];
}

export interface OpenAccountResponse {
    success: boolean;
    message?: string;
    account?: Account;
    errors?: string[];
}

export const BankAPIService = {
    // GET Requests
    fetchBalance: async (): Promise<BalanceResponse> => {
        const response = await apiClient.get('/api/balance');
        return response.data;
    },

    fetchAccounts: async (): Promise<AccountsResponse> => {
        const response = await apiClient.get('/api/accounts');
        return response.data;
    },

    fetchHistory: async (page = 1, perPage = 10): Promise<HistoryResponse> => {
        const response = await apiClient.get(`/api/history?page=${page}&per_page=${perPage}`);
        return response.data;
    },

    fetchPending: async (page = 1, perPage = 10): Promise<PendingResponse> => {
        const response = await apiClient.get(`/api/pending?page=${page}&per_page=${perPage}`);
        return response.data;
    },

    fetchProducts: async (): Promise<ProductsResponse> => {
        const response = await apiClient.get('/api/products');
        return response.data;
    },

    // POST Requests
    sendMoney: async (to: string, amount: number, note: string) => {
        const response = await apiClient.post('/api/send', { to, amount, note });
        return response.data;
    },

    requestMoney: async (fromUser: string, amount: number, note: string) => {
        const response = await apiClient.post('/api/request', { from_user: fromUser, amount, note });
        return response.data;
    },

    approveRequest: async (requestId: string) => {
        const response = await apiClient.post('/api/approve', { request_id: requestId });
        return response.data;
    },

    declineRequest: async (requestId: string) => {
        const response = await apiClient.post('/api/decline', { request_id: requestId });
        return response.data;
    },

    openAccount: async (accountType: string) => {
        const response = await apiClient.post('/api/open-account', { account_type: accountType });
        return response.data;
    },
};
