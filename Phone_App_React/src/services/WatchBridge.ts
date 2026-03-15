/**
 * Stub implementation for non-iOS platforms (Web, Android)
 * react-native-watch-connectivity is strictly iOS-only.
 */
export class WatchBridgeService {
    static init() {
        console.log('WatchBridge is only available on iOS.');
    }

    static sendUpdateToWatch(data: any) {
        console.log('sendUpdateToWatch is only available on iOS.', data);
    }
}
