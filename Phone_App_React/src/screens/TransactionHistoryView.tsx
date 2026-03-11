import React, { useEffect, useState, useCallback } from 'react';
import { View, Text, StyleSheet, FlatList, ActivityIndicator, TouchableOpacity, RefreshControl } from 'react-native';
import { BankAPIService, Transaction } from '../services/BankAPIService';
import { TransactionRow } from '../components/TransactionRow';

export default function TransactionHistoryView() {
    const [transactions, setTransactions] = useState<Transaction[]>([]);
    const [currentPage, setCurrentPage] = useState(1);
    const [hasNext, setHasNext] = useState(false);
    const [totalCount, setTotalCount] = useState(0);
    const [isLoading, setIsLoading] = useState(false);
    const [isLoadingMore, setIsLoadingMore] = useState(false);
    const [errorMessage, setErrorMessage] = useState<string | null>(null);

    const loadData = useCallback(async (reset = false) => {
        if (reset) {
            setIsLoading(true);
            setCurrentPage(1);
        } else {
            setIsLoadingMore(true);
        }
        setErrorMessage(null);

        try {
            const pageToLoad = reset ? 1 : currentPage + 1;
            const response = await BankAPIService.fetchHistory(pageToLoad, 10);

            if (reset) {
                setTransactions(response.transactions);
            } else {
                setTransactions(prev => [...prev, ...response.transactions]);
            }

            setHasNext(response.has_next);
            setTotalCount(response.total);
            if (!reset) {
                setCurrentPage(pageToLoad);
            }
        } catch (error: any) {
            setErrorMessage(error.message || 'Failed to fetch transaction history');
        } finally {
            setIsLoading(false);
            setIsLoadingMore(false);
        }
    }, [currentPage]);

    useEffect(() => {
        loadData(true);
    }, [loadData]);

    const renderFooter = () => {
        if (hasNext) {
            return (
                <TouchableOpacity
                    style={styles.loadMoreButton}
                    onPress={() => loadData(false)}
                    disabled={isLoadingMore}
                >
                    {isLoadingMore ? (
                        <ActivityIndicator color="#00e5ff" />
                    ) : (
                        <Text style={styles.loadMoreText}>Load More</Text>
                    )}
                </TouchableOpacity>
            );
        }

        if (!hasNext && transactions.length > 0) {
            return (
                <View style={styles.footerContainer}>
                    <Text style={styles.footerText}>{totalCount} transactions total</Text>
                </View>
            );
        }

        return null;
    };

    return (
        <View style={styles.container}>
            <Text style={styles.headerTitle}>Transaction History</Text>

            <FlatList
                data={transactions}
                keyExtractor={(item) => item.id}
                renderItem={({ item }) => <TransactionRow transaction={item} />}
                contentContainerStyle={styles.listContent}
                ListFooterComponent={renderFooter}
                refreshControl={
                    <RefreshControl
                        refreshing={isLoading && transactions.length > 0}
                        onRefresh={() => loadData(true)}
                        tintColor="#fff"
                    />
                }
                ListEmptyComponent={
                    isLoading ? (
                        <ActivityIndicator size="large" color="#00e5ff" style={{ marginTop: 40 }} />
                    ) : (
                        <Text style={styles.emptyText}>No transactions found</Text>
                    )
                }
            />

            {errorMessage && (
                <Text style={styles.errorText}>{errorMessage}</Text>
            )}
        </View>
    );
}

const styles = StyleSheet.create({
    container: {
        flex: 1,
        backgroundColor: '#000000',
    },
    headerTitle: {
        fontSize: 28,
        fontWeight: 'bold',
        color: 'white',
        paddingHorizontal: 16,
        paddingTop: 60,
        paddingBottom: 16,
    },
    listContent: {
        flexGrow: 1,
        paddingBottom: 40,
    },
    loadMoreButton: {
        paddingVertical: 16,
        alignItems: 'center',
        justifyContent: 'center',
    },
    loadMoreText: {
        color: '#00e5ff',
        fontSize: 15,
        fontWeight: 'bold',
    },
    footerContainer: {
        paddingVertical: 16,
        alignItems: 'center',
    },
    footerText: {
        color: 'gray',
        fontSize: 12,
    },
    emptyText: {
        color: 'gray',
        textAlign: 'center',
        padding: 32,
        fontSize: 16,
    },
    errorText: {
        color: '#ff3b30',
        fontSize: 13,
        textAlign: 'center',
        padding: 16,
    },
});
