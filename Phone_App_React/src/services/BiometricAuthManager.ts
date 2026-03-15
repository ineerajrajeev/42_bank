import * as LocalAuthentication from 'expo-local-authentication';
import { Platform } from 'react-native';

class BiometricAuthManager {
    isUnlocked: boolean = false;
    biometricType: LocalAuthentication.AuthenticationType | null = null;
    errorMessage: string | null = null;
    biometricName: string = 'Passcode';

    async init() {
        if (Platform.OS === 'web') {
            this.biometricName = 'Browser Passcode';
            return;
        }
        await this.checkBiometricType();
    }

    private async checkBiometricType() {
        const hasHardware = await LocalAuthentication.hasHardwareAsync();
        const isEnrolled = await LocalAuthentication.isEnrolledAsync();

        if (hasHardware && isEnrolled) {
            const types = await LocalAuthentication.supportedAuthenticationTypesAsync();
            if (types.includes(LocalAuthentication.AuthenticationType.FACIAL_RECOGNITION)) {
                this.biometricType = LocalAuthentication.AuthenticationType.FACIAL_RECOGNITION;
                this.biometricName = 'Face ID';
            } else if (types.includes(LocalAuthentication.AuthenticationType.FINGERPRINT)) {
                this.biometricType = LocalAuthentication.AuthenticationType.FINGERPRINT;
                this.biometricName = 'Touch ID';
            } else if (types.includes(LocalAuthentication.AuthenticationType.IRIS)) {
                this.biometricType = LocalAuthentication.AuthenticationType.IRIS;
                this.biometricName = 'Iris';
            }
        } else {
            this.biometricType = null;
            this.biometricName = 'Passcode';
        }
    }

    async authenticateToUnlock(): Promise<boolean> {
        const success = await this.authenticate('Unlock 42 Bank');
        if (success) {
            this.isUnlocked = true;
        }
        return success;
    }

    async authenticateForTransaction(reason: string): Promise<boolean> {
        return await this.authenticate(reason);
    }

    private async authenticate(reason: string): Promise<boolean> {
        if (Platform.OS === 'web') {
            this.errorMessage = null;
            return true;
        }

        try {
            const result = await LocalAuthentication.authenticateAsync({
                promptMessage: reason,
                fallbackLabel: 'Use Passcode',
                disableDeviceFallback: false,
            });

            if (result.success) {
                this.errorMessage = null;
                return true;
            } else {
                this.errorMessage = result.error || 'Authentication failed';
                return false;
            }
        } catch (error: any) {
            this.errorMessage = error.message;
            return false;
        }
    }
}

export const authManager = new BiometricAuthManager();
