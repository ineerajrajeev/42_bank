import React from 'react';
import { View, Text, StyleSheet } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { Transaction } from '../services/BankAPIService';

interface Props {
    transaction: Transaction;
}

export function TransactionRow({ transaction }: Props) {
    const isCredit = transaction.type === "credit";
    const color = isCredit ? '#34C759' : '#FF9500';
    const icon = isCredit ? 'arrow-down-left' : 'arrow-up-right';

    const displayDate = new Date(transaction.date).toLocaleString(undefined, {
        year: 'numeric', month: 'short', day: 'numeric',
        hour: '2-digit', minute: '2-digit'
    });

    return (
        <View style={styles.transactionRow}>
            <View style={[styles.txIconContainer, { backgroundColor: `${color}15` }]}>
                <Ionicons name={icon as any} size={20} color={color} />
            </View>

            <View style={styles.txDetails}>
                <Text style={styles.txCounterparty}>{transaction.counterparty}</Text>
                <Text style={styles.txNote} numberOfLines={1}>{transaction.note}</Text>
            </View>

            <View style={styles.txAmountContainer}>
                <Text style={[styles.txAmount, { color: isCredit ? '#34C759' : '#FFFFFF' }]}>
                    {isCredit ? '+' : '-'}${transaction.amount.toFixed(2)}
                </Text>
                <Text style={styles.txDate}>{displayDate}</Text>
            </View>
        </View>
    );
}

const styles = StyleSheet.create({
    transactionRow: {
        flexDirection: 'row',
        alignItems: 'center',
        paddingVertical: 12,
        paddingHorizontal: 16,
        gap: 12,
        backgroundColor: '#1C1C1E',
        borderBottomWidth: StyleSheet.hairlineWidth,
        borderBottomColor: '#38383A',
    },
    txIconContainer: {
        width: 40,
        height: 40,
        borderRadius: 20,
        justifyContent: 'center',
        alignItems: 'center',
    },
    txDetails: {
        flex: 1,
        gap: 2,
    },
    txCounterparty: {
        color: 'white',
        fontSize: 16,
        fontWeight: '600',
        textTransform: 'capitalize',
    },
    txNote: {
        color: 'gray',
        fontSize: 13,
    },
    txAmountContainer: {
        alignItems: 'flex-end',
        gap: 2,
    },
    txAmount: {
        fontSize: 16,
        fontWeight: 'bold',
    },
    txDate: {
        color: 'gray',
        fontSize: 11,
    },
});
