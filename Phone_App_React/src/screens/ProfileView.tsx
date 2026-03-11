import React, { useEffect, useState, useCallback } from 'react';
import { View, Text, StyleSheet, ScrollView, RefreshControl, TouchableOpacity, ActivityIndicator } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradient } from 'expo-linear-gradient';
import { useRouter } from 'expo-router';
import { BankAPIService, Account, Transaction } from '../services/BankAPIService';
import { TransactionRow } from '../components/TransactionRow';

export default function ProfileView() {
    const [accounts, setAccounts] = useState<Account[]>([]);
    const [recentHistory, setRecentHistory] = useState<Transaction[]>([]);
    const [isLoading, setIsLoading] = useState(true);
    const [errorMessage, setErrorMessage] = useState<string | null>(null);
    const router = useRouter();

    const loadData = useCallback(async () => {
        setIsLoading(true);
        setErrorMessage(null);
        try {
            const [accountsResp, historyResp] = await Promise.all([
                BankAPIService.fetchAccounts(),
                BankAPIService.fetchHistory(1, 10)
            ]);
            setAccounts(accountsResp.accounts || []);
            setRecentHistory(historyResp.transactions || []);
        } catch (error: any) {
            setErrorMessage(error.message || 'Failed to fetch profile data');
        } finally {
            setIsLoading(false);
        }
    }, []);

    useEffect(() => {
        loadData();
    }, [loadData]);

    const ActionRow = ({ icon, label, color, onPress }: { icon: any, label: string, color: string, onPress: () => void }) => (
        <TouchableOpacity style={styles.actionRow} onPress={onPress}>
            <View style={[styles.actionIconContainer, { backgroundColor: `${color}15` }]}>
                <Ionicons name={icon} size={18} color={color} />
            </View>
            <Text style={styles.actionLabel}>{label}</Text>
            <Ionicons name="chevron-forward" size={16} color="gray" style={{ marginLeft: 'auto' }} />
        </TouchableOpacity>
    );

    return (
        <ScrollView
            style={styles.container}
            refreshControl={<RefreshControl refreshing={isLoading} onRefresh={loadData} tintColor="#fff" />}
        >
            <View style={styles.content}>

                {/* Profile Header */}
                <View style={styles.profileHeader}>
                    <LinearGradient
                        colors={['#00e5ff', '#007AFF']}
                        style={styles.avatarGradient}
                        start={{ x: 0, y: 0 }}
                        end={{ x: 1, y: 1 }}
                    >
                        <Ionicons name="person" size={40} color="white" />
                    </LinearGradient>
                    <Text style={styles.profileName}>Alice Johnson</Text>
                    <Text style={styles.profileHandle}>@alice</Text>
                </View>

                {/* My Accounts */}
                <View style={styles.section}>
                    <View style={styles.sectionHeader}>
                        <Text style={styles.sectionTitle}>My Accounts</Text>
                        <TouchableOpacity onPress={() => { }}>
                            <Text style={styles.sectionActionText}>+ New</Text>
                        </TouchableOpacity>
                    </View>

                    {isLoading ? (
                        <ActivityIndicator color="#00e5ff" style={{ margin: 16 }} />
                    ) : accounts.length === 0 ? (
                        <Text style={styles.emptyText}>No accounts found</Text>
                    ) : (
                        accounts.map(account => (
                            <View key={account.id} style={styles.accountCard}>
                                <View style={styles.accountIconContainer}>
                                    <Ionicons
                                        name={account.type === 'checking' ? 'cash' : 'business'}
                                        size={20}
                                        color="#00e5ff"
                                    />
                                </View>
                                <View style={styles.accountDetails}>
                                    <Text style={styles.accountName}>{account.name}</Text>
                                    <Text style={styles.accountType}>{account.type}</Text>
                                </View>
                                <Text style={styles.accountBalance}>${account.balance.toFixed(2)}</Text>
                            </View>
                        ))
                    )}
                </View>

                {/* Recent Activity */}
                <View style={styles.section}>
                    <View style={styles.sectionHeader}>
                        <Text style={styles.sectionTitle}>Recent Activity</Text>
                        <TouchableOpacity onPress={() => router.push('/(tabs)/history')}>
                            <Text style={styles.sectionActionText}>See All</Text>
                        </TouchableOpacity>
                    </View>

                    {isLoading ? (
                        <ActivityIndicator color="#00e5ff" style={{ margin: 16 }} />
                    ) : recentHistory.length === 0 ? (
                        <Text style={styles.emptyText}>No recent activity</Text>
                    ) : (
                        recentHistory.map(txn => (
                            <TransactionRow key={txn.id} transaction={txn} />
                        ))
                    )}
                </View>

                {/* Actions */}
                <View style={styles.section}>
                    <ActionRow
                        icon="time"
                        label="Pending Requests"
                        color="#FF9500"
                        onPress={() => { }}
                    />
                    <ActionRow
                        icon="card"
                        label="Bank Products"
                        color="#007AFF"
                        onPress={() => { }}
                    />
                    <ActionRow
                        icon="add-circle"
                        label="Open New Account"
                        color="#34C759"
                        onPress={() => { }}
                    />
                </View>

                {errorMessage && (
                    <Text style={styles.errorText}>{errorMessage}</Text>
                )}
            </View>
        </ScrollView>
    );
}

const styles = StyleSheet.create({
    container: {
        flex: 1,
        backgroundColor: '#000000',
    },
    content: {
        padding: 16,
        gap: 24,
        paddingTop: 60,
        paddingBottom: 40,
    },
    profileHeader: {
        alignItems: 'center',
        gap: 8,
    },
    avatarGradient: {
        width: 80,
        height: 80,
        borderRadius: 40,
        justifyContent: 'center',
        alignItems: 'center',
        marginBottom: 8,
    },
    profileName: {
        color: 'white',
        fontSize: 22,
        fontWeight: 'bold',
    },
    profileHandle: {
        color: 'gray',
        fontSize: 15,
    },
    section: {
        backgroundColor: '#1E1E1E',
        borderRadius: 16,
        overflow: 'hidden',
    },
    sectionHeader: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        alignItems: 'center',
        padding: 16,
        borderBottomWidth: StyleSheet.hairlineWidth,
        borderBottomColor: '#38383A',
    },
    sectionTitle: {
        color: 'white',
        fontSize: 17,
        fontWeight: '600',
    },
    sectionActionText: {
        color: '#00e5ff',
        fontSize: 14,
        fontWeight: 'bold',
    },
    accountCard: {
        flexDirection: 'row',
        alignItems: 'center',
        padding: 16,
        borderBottomWidth: StyleSheet.hairlineWidth,
        borderBottomColor: '#38383A',
    },
    accountIconContainer: {
        width: 40,
        height: 40,
        borderRadius: 20,
        backgroundColor: 'rgba(0, 229, 255, 0.1)',
        justifyContent: 'center',
        alignItems: 'center',
        marginRight: 12,
    },
    accountDetails: {
        flex: 1,
        gap: 2,
    },
    accountName: {
        color: 'white',
        fontSize: 16,
        fontWeight: '600',
    },
    accountType: {
        color: 'gray',
        fontSize: 13,
        textTransform: 'capitalize',
    },
    accountBalance: {
        color: 'white',
        fontSize: 16,
        fontWeight: 'bold',
    },
    actionRow: {
        flexDirection: 'row',
        alignItems: 'center',
        padding: 16,
        borderBottomWidth: StyleSheet.hairlineWidth,
        borderBottomColor: '#38383A',
    },
    actionIconContainer: {
        width: 32,
        height: 32,
        borderRadius: 8,
        justifyContent: 'center',
        alignItems: 'center',
        marginRight: 12,
    },
    actionLabel: {
        color: 'white',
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
        textAlign: 'center',
    },
});
