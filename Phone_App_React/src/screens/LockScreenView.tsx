import React, { useEffect, useState } from 'react';
import { View, Text, StyleSheet, TouchableOpacity } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { authManager } from '../services/BiometricAuthManager';
import { LinearGradient } from 'expo-linear-gradient';

interface Props {
    onUnlock: () => void;
}

export default function LockScreenView({ onUnlock }: Props) {
    const [isAuthenticating, setIsAuthenticating] = useState(false);
    const [errorMsg, setErrorMsg] = useState<string | null>(null);
    const [biometricName, setBiometricName] = useState('Passcode');

    useEffect(() => {
        async function initAuth() {
            await authManager.init();
            setBiometricName(authManager.biometricName);
            handleUnlock();
        }
        initAuth();
    }, []);

    const handleUnlock = async () => {
        setIsAuthenticating(true);
        setErrorMsg(null);
        const success = await authManager.authenticateToUnlock();
        setIsAuthenticating(false);

        if (success) {
            onUnlock();
        } else {
            setErrorMsg(authManager.errorMessage || 'Authentication failed');
        }
    };

    const iconName = biometricName === 'Face ID' ? 'scan-outline' : 'finger-print-outline';

    return (
        <View style={styles.container}>
            <LinearGradient
                colors={['#121226', '#1E1A40']}
                style={StyleSheet.absoluteFill}
                start={{ x: 0, y: 0 }}
                end={{ x: 1, y: 1 }}
            />

            <View style={styles.content}>
                <View style={styles.spacer} />

                <Ionicons name="business" size={64} color="#00e5ff" style={styles.logoIcon} />

                <View style={styles.titleContainer}>
                    <Text style={styles.title}>42 Bank</Text>
                    <Text style={styles.subtitle}>Secure Banking</Text>
                </View>

                <View style={styles.spacer} />

                <TouchableOpacity
                    style={[styles.button, isAuthenticating && styles.buttonDisabled]}
                    onPress={handleUnlock}
                    disabled={isAuthenticating}
                >
                    <LinearGradient
                        colors={['#008080', '#0000FF']}
                        style={styles.buttonGradient}
                        start={{ x: 0, y: 0 }}
                        end={{ x: 1, y: 0 }}
                    >
                        <Ionicons name={iconName} size={24} color="white" />
                        <Text style={styles.buttonText}>Unlock with {biometricName}</Text>
                    </LinearGradient>
                </TouchableOpacity>

                {errorMsg && (
                    <Text style={styles.errorText}>{errorMsg}</Text>
                )}

                <View style={{ height: 60 }} />
            </View>
        </View>
    );
}

const styles = StyleSheet.create({
    container: {
        flex: 1,
    },
    content: {
        flex: 1,
        padding: 32,
        alignItems: 'center',
    },
    spacer: {
        flex: 1,
    },
    logoIcon: {
        marginBottom: 24,
    },
    titleContainer: {
        alignItems: 'center',
        gap: 8,
    },
    title: {
        fontSize: 34,
        fontWeight: 'bold',
        color: 'white',
    },
    subtitle: {
        fontSize: 15,
        color: 'gray',
    },
    button: {
        width: '100%',
        borderRadius: 16,
        overflow: 'hidden',
        marginTop: 32,
        marginBottom: 16,
    },
    buttonDisabled: {
        opacity: 0.6,
    },
    buttonGradient: {
        flexDirection: 'row',
        alignItems: 'center',
        justifyContent: 'center',
        paddingVertical: 16,
        gap: 12,
    },
    buttonText: {
        color: 'white',
        fontSize: 17,
        fontWeight: '600',
    },
    errorText: {
        color: '#ff3b30',
        fontSize: 12,
        textAlign: 'center',
        marginTop: 8,
    },
});
