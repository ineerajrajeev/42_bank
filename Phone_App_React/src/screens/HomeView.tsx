import React, { useEffect, useState, useCallback } from 'react';
import { View, Text, StyleSheet, ScrollView, RefreshControl, TouchableOpacity } from 'react-native';
import { BankAPIService, Transaction } from '../services/BankAPIService';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradient } from 'expo-linear-gradient';
import { useRouter } from 'expo-router';

export default function HomeView() {
  const [balance, setBalance] = useState<number>(0);
  const [recentTransactions, setRecentTransactions] = useState<Transaction[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [errorMessage, setErrorMessage] = useState<string | null>(null);
  const router = useRouter();

  const loadData = useCallback(async () => {
    setIsLoading(true);
    setErrorMessage(null);
    try {
      const [balanceResp, historyResp] = await Promise.all([
        BankAPIService.fetchBalance(),
        BankAPIService.fetchHistory(1, 5)
      ]);
      setBalance(balanceResp.balance);
      setRecentTransactions(historyResp.transactions);
    } catch (error: any) {
      setErrorMessage(error.message || 'Failed to fetch data');
    } finally {
      setIsLoading(false);
    }
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const QuickActionButton = ({ icon, label, color, onPress }: { icon: any, label: string, color: string, onPress: () => void }) => (
    <TouchableOpacity style={styles.actionButtonContainer} onPress={onPress}>
      <View style={[styles.actionIconContainer, { backgroundColor: `${color}25` }]}>
        <Ionicons name={icon} size={24} color={color} />
      </View>
      <Text style={styles.actionLabel}>{label}</Text>
    </TouchableOpacity>
  );

  return (
    <ScrollView
      style={styles.container}
      refreshControl={<RefreshControl refreshing={isLoading} onRefresh={loadData} tintColor="#fff" />}
    >
      <View style={styles.content}>
        {/* Balance Card */}
        <LinearGradient
          colors={['#7233cc', '#401999']}
          style={styles.balanceCard}
          start={{ x: 0, y: 0 }}
          end={{ x: 1, y: 1 }}
        >
          <Text style={styles.balanceSubtitle}>Available Balance</Text>
          {isLoading ? (
            <Text style={styles.balanceAmount}>---</Text>
          ) : (
            <Text style={styles.balanceAmount}>${balance.toFixed(2)}</Text>
          )}
          <Text style={styles.balanceFooter}>Checking Account</Text>
        </LinearGradient>

        {/* Quick Actions */}
        <View style={styles.quickActions}>
          <QuickActionButton
            icon="arrow-up-circle"
            label="Send"
            color="#FF9500"
            onPress={() => router.push('/(tabs)/transfer')}
          />
          <QuickActionButton
            icon="arrow-down-circle"
            label="Request"
            color="#34C759"
            onPress={() => router.push('/(tabs)/transfer')}
          />
          <QuickActionButton
            icon="time"
            label="Pending"
            color="#007AFF"
            onPress={() => router.push('/(tabs)/transfer')} // Replace when Pending view exists
          />
          <QuickActionButton
            icon="card"
            label="Products"
            color="#FF2D55"
            onPress={() => { }} // Replace when Products view exists
          />
        </View>

        {/* Recent Transactions */}
        <View style={styles.recentSection}>
          <View style={styles.recentHeader}>
            <Text style={styles.recentTitle}>Recent Transactions</Text>
            <TouchableOpacity onPress={() => router.push('/(tabs)/history')}>
              <Text style={styles.seeAllText}>See All</Text>
            </TouchableOpacity>
          </View>

          {isLoading ? (
            <Text style={styles.emptyText}>Loading...</Text>
          ) : recentTransactions.length === 0 ? (
            <Text style={styles.emptyText}>No transactions yet</Text>
          ) : (
            recentTransactions.map(txn => (
              <TransactionRow key={txn.id} transaction={txn} />
            ))
          )}

          {errorMessage && (
            <Text style={styles.errorText}>{errorMessage}</Text>
          )}
        </View>
      </View>
    </ScrollView>
  );
}

import { TransactionRow } from '../components/TransactionRow';

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#000000',
  },
  content: {
    padding: 16,
    gap: 24,
    paddingTop: 60,
  },
  balanceCard: {
    paddingVertical: 32,
    alignItems: 'center',
    borderRadius: 20,
    gap: 12,
    shadowColor: '#00e5ff',
    shadowOffset: { width: 0, height: 6 },
    shadowOpacity: 0.3,
    shadowRadius: 12,
    elevation: 10,
  },
  balanceSubtitle: {
    color: 'rgba(255, 255, 255, 0.8)',
    fontSize: 15,
  },
  balanceAmount: {
    color: 'white',
    fontSize: 42,
    fontWeight: 'bold',
  },
  balanceFooter: {
    color: 'rgba(255, 255, 255, 0.6)',
    fontSize: 12,
  },
  quickActions: {
    flexDirection: 'row',
    justifyContent: 'space-between',
  },
  actionButtonContainer: {
    alignItems: 'center',
    flex: 1,
    gap: 8,
  },
  actionIconContainer: {
    width: 48,
    height: 48,
    borderRadius: 24,
    justifyContent: 'center',
    alignItems: 'center',
  },
  actionLabel: {
    color: 'white',
    fontSize: 11,
    fontWeight: '600',
  },
  recentSection: {
    backgroundColor: '#1E1E1E',
    borderRadius: 16,
    padding: 16,
    gap: 12,
  },
  recentHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  recentTitle: {
    color: 'white',
    fontSize: 17,
    fontWeight: '600',
  },
  seeAllText: {
    color: '#00e5ff',
    fontSize: 15,
  },
  emptyText: {
    color: 'gray',
    textAlign: 'center',
    padding: 16,
  },
  errorText: {
    color: '#ff3b30',
    fontSize: 12,
  },
  transactionRow: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: 8,
    gap: 12,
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
    fontSize: 15,
    fontWeight: '600',
    textTransform: 'capitalize',
  },
  txNote: {
    color: 'gray',
    fontSize: 12,
  },
  txAmountContainer: {
    alignItems: 'flex-end',
    gap: 2,
  },
  txAmount: {
    fontSize: 15,
    fontWeight: 'bold',
  },
  txDate: {
    color: 'gray',
    fontSize: 10,
  },
});
