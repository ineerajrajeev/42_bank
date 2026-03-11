import React, { useState } from 'react';
import { View, Text, StyleSheet, TextInput, TouchableOpacity, Alert, ActivityIndicator, KeyboardAvoidingView, ScrollView, Platform } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { BankAPIService } from '../services/BankAPIService';
import { authManager } from '../services/BiometricAuthManager';
import { LinearGradient } from 'expo-linear-gradient';

export default function TransferHubView() {
    const [selectedSegment, setSelectedSegment] = useState<0 | 1>(0);

    return (
        <View style={styles.container}>
            <Text style={styles.headerTitle}>Transfer</Text>

            <View style={styles.segmentedControl}>
                <TouchableOpacity
                    style={[styles.segmentButton, selectedSegment === 0 && styles.segmentButtonActive]}
                    onPress={() => setSelectedSegment(0)}
                >
                    <Text style={[styles.segmentText, selectedSegment === 0 && styles.segmentTextActive]}>Send</Text>
                </TouchableOpacity>
                <TouchableOpacity
                    style={[styles.segmentButton, selectedSegment === 1 && styles.segmentButtonActive]}
                    onPress={() => setSelectedSegment(1)}
                >
                    <Text style={[styles.segmentText, selectedSegment === 1 && styles.segmentTextActive]}>Request</Text>
                </TouchableOpacity>
            </View>

            <KeyboardAvoidingView
                behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
                style={{ flex: 1 }}
            >
                <ScrollView contentContainerStyle={styles.scrollContent}>
                    {selectedSegment === 0 ? <SendMoneyView /> : <RequestMoneyView />}
                </ScrollView>
            </KeyboardAvoidingView>
        </View>
    );
}

function SendMoneyView() {
    const [recipient, setRecipient] = useState('');
    const [amount, setAmount] = useState('');
    const [note, setNote] = useState('');
    const [isSending, setIsSending] = useState(false);

    const canSend = recipient.trim().length > 0 && parseFloat(amount || '0') > 0 && note.trim().length > 0;

    const handleSend = async () => {
        const amountValue = parseFloat(amount || '0');
        if (amountValue <= 0) return;

        // Biometric Auth
        const authorized = await authManager.authenticateForTransaction(`Send $${amountValue.toFixed(2)} to ${recipient}`);

        if (!authorized) {
            Alert.alert('Error', 'Authentication failed. Transfer cancelled.');
            return;
        }

        setIsSending(true);
        try {
            const resp = await BankAPIService.sendMoney(recipient.trim(), amountValue, note.trim());
            if (resp.success) {
                Alert.alert('Success', `Successfully sent $${amountValue.toFixed(2)} to ${recipient}`);
                setRecipient('');
                setAmount('');
                setNote('');
            } else {
                Alert.alert('Error', resp.message || resp.errors?.join('\n') || 'Transfer failed');
            }
        } catch (error: any) {
            Alert.alert('Error', error.message || 'Network error');
        } finally {
            setIsSending(false);
        }
    };

    return (
        <View style={styles.formContainer}>
            <View style={styles.formSection}>
                <Text style={styles.sectionTitle}>Transfer Details</Text>

                <View style={styles.inputContainer}>
                    <Ionicons name="person" size={24} color="#00e5ff" />
                    <TextInput
                        style={styles.input}
                        placeholder="Recipient username"
                        placeholderTextColor="gray"
                        value={recipient}
                        onChangeText={setRecipient}
                        autoCapitalize="none"
                        autoCorrect={false}
                    />
                </View>

                <View style={styles.inputContainer}>
                    <Ionicons name="logo-usd" size={24} color="#34C759" />
                    <TextInput
                        style={styles.input}
                        placeholder="Amount"
                        placeholderTextColor="gray"
                        value={amount}
                        onChangeText={setAmount}
                        keyboardType="decimal-pad"
                    />
                </View>

                <View style={[styles.inputContainer, { alignItems: 'flex-start' }]}>
                    <Ionicons name="document-text" size={24} color="#FF9500" style={{ marginTop: 8 }} />
                    <TextInput
                        style={[styles.input, { minHeight: 80, textAlignVertical: 'top', paddingTop: 10 }]}
                        placeholder="Note (e.g. Dinner split)"
                        placeholderTextColor="gray"
                        value={note}
                        onChangeText={setNote}
                        multiline
                        numberOfLines={3}
                    />
                </View>

                <Text style={styles.footerNote}>Biometric authentication is required to confirm the transfer.</Text>
            </View>

            <TouchableOpacity
                style={[styles.submitButton, (!canSend || isSending) && styles.submitButtonDisabled]}
                onPress={handleSend}
                disabled={!canSend || isSending}
            >
                {isSending && <ActivityIndicator color="white" style={{ marginRight: 8 }} />}
                <Ionicons name="paper-plane" size={20} color="white" style={{ marginRight: 8 }} />
                <Text style={styles.submitButtonText}>{isSending ? 'Sending...' : 'Send Money'}</Text>
            </TouchableOpacity>
        </View>
    );
}

function RequestMoneyView() {
    const [fromUser, setFromUser] = useState('');
    const [amount, setAmount] = useState('');
    const [note, setNote] = useState('');
    const [isRequesting, setIsRequesting] = useState(false);

    const canRequest = fromUser.trim().length > 0 && parseFloat(amount || '0') > 0 && note.trim().length > 0;

    const handleRequest = async () => {
        const amountValue = parseFloat(amount || '0');
        if (amountValue <= 0) return;

        setIsRequesting(true);
        try {
            const resp = await BankAPIService.requestMoney(fromUser.trim(), amountValue, note.trim());
            if (resp.success) {
                Alert.alert('Success', `Successfully requested $${amountValue.toFixed(2)} from ${fromUser}`);
                setFromUser('');
                setAmount('');
                setNote('');
            } else {
                Alert.alert('Error', resp.message || resp.errors?.join('\n') || 'Request failed');
            }
        } catch (error: any) {
            Alert.alert('Error', error.message || 'Network error');
        } finally {
            setIsRequesting(false);
        }
    };

    return (
        <View style={styles.formContainer}>
            <View style={styles.formSection}>
                <Text style={styles.sectionTitle}>Request Details</Text>

                <View style={styles.inputContainer}>
                    <Ionicons name="person" size={24} color="#00e5ff" />
                    <TextInput
                        style={styles.input}
                        placeholder="Request from (username)"
                        placeholderTextColor="gray"
                        value={fromUser}
                        onChangeText={setFromUser}
                        autoCapitalize="none"
                        autoCorrect={false}
                    />
                </View>

                <View style={styles.inputContainer}>
                    <Ionicons name="logo-usd" size={24} color="#34C759" />
                    <TextInput
                        style={styles.input}
                        placeholder="Amount"
                        placeholderTextColor="gray"
                        value={amount}
                        onChangeText={setAmount}
                        keyboardType="decimal-pad"
                    />
                </View>

                <View style={[styles.inputContainer, { alignItems: 'flex-start' }]}>
                    <Ionicons name="document-text" size={24} color="#FF9500" style={{ marginTop: 8 }} />
                    <TextInput
                        style={[styles.input, { minHeight: 80, textAlignVertical: 'top', paddingTop: 10 }]}
                        placeholder="Reason (e.g. Rent share)"
                        placeholderTextColor="gray"
                        value={note}
                        onChangeText={setNote}
                        multiline
                        numberOfLines={3}
                    />
                </View>
            </View>

            <TouchableOpacity
                style={[styles.submitButton, (!canRequest || isRequesting) && styles.submitButtonDisabled, { backgroundColor: '#34C759' }]}
                onPress={handleRequest}
                disabled={!canRequest || isRequesting}
            >
                {isRequesting && <ActivityIndicator color="white" style={{ marginRight: 8 }} />}
                <Ionicons name="arrow-down-circle" size={20} color="white" style={{ marginRight: 8 }} />
                <Text style={styles.submitButtonText}>{isRequesting ? 'Requesting...' : 'Request Money'}</Text>
            </TouchableOpacity>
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
    segmentedControl: {
        flexDirection: 'row',
        backgroundColor: '#1E1E1E',
        marginHorizontal: 16,
        borderRadius: 8,
        padding: 2,
        marginBottom: 16,
    },
    segmentButton: {
        flex: 1,
        paddingVertical: 8,
        alignItems: 'center',
        borderRadius: 6,
    },
    segmentButtonActive: {
        backgroundColor: '#3A3A3C',
    },
    segmentText: {
        color: 'gray',
        fontWeight: '600',
    },
    segmentTextActive: {
        color: 'white',
    },
    scrollContent: {
        padding: 16,
        paddingBottom: 40,
    },
    formContainer: {
        gap: 24,
    },
    formSection: {
        backgroundColor: '#1C1C1E',
        borderRadius: 16,
        overflow: 'hidden',
    },
    sectionTitle: {
        color: 'gray',
        fontSize: 13,
        fontWeight: '600',
        textTransform: 'uppercase',
        paddingHorizontal: 16,
        paddingTop: 16,
        paddingBottom: 8,
    },
    inputContainer: {
        flexDirection: 'row',
        alignItems: 'center',
        paddingHorizontal: 16,
        paddingVertical: 8,
        borderBottomWidth: StyleSheet.hairlineWidth,
        borderBottomColor: '#38383A',
    },
    input: {
        flex: 1,
        color: 'white',
        fontSize: 17,
        marginLeft: 12,
        minHeight: 44,
    },
    footerNote: {
        padding: 16,
        color: 'gray',
        fontSize: 12,
    },
    submitButton: {
        flexDirection: 'row',
        backgroundColor: '#00e5ff',
        paddingVertical: 16,
        borderRadius: 12,
        justifyContent: 'center',
        alignItems: 'center',
    },
    submitButtonDisabled: {
        opacity: 0.5,
    },
    submitButtonText: {
        color: 'white',
        fontSize: 17,
        fontWeight: 'bold',
    },
});
