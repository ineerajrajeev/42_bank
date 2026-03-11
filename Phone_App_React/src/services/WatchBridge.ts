import { BankAPIService } from './BankAPIService';
import { Platform } from 'react-native';
import Constants, { ExecutionEnvironment } from 'expo-constants';

let watchEvents: any = null;
let sendMessage: any = null;

try {
    const isExpoGo = Constants.executionEnvironment === ExecutionEnvironment.StoreClient;
    if (Platform.OS === 'ios' && !isExpoGo) {
        const RNWatch = require('react-native-watch-connectivity');
        watchEvents = RNWatch.watchEvents;
        sendMessage = RNWatch.sendMessage;
    }
} catch (e) {
    console.warn('react-native-watch-connectivity is unavailable. Watch bridge will not work in this environment.');
}

export class WatchBridgeService {
    static init() {
        if (!watchEvents) return;

        watchEvents.on('message', async (message: any, reply: ((payload: any) => void) | null) => {
            try {
                if (message.type === 'get_balance') {
                    const balanceResp = await BankAPIService.fetchBalance();
                    if (reply) reply({ success: true, balance: balanceResp.balance });
                } else if (message.type === 'get_history') {
                    const historyResp = await BankAPIService.fetchHistory(1, 10);
                    if (reply) reply({ success: true, transactions: historyResp.transactions });
                } else if (message.type === 'send_money') {
                    const to = String(message.to);
                    const amount = Number(message.amount);
                    const note = String(message.note);
                    const resp = await BankAPIService.sendMoney(to, amount, note);
                    if (reply) reply({ success: resp.success, message: resp.message });
                } else {
                    if (reply) reply({ success: false, error: 'Unknown command type' });
                }
            } catch (error: any) {
                if (reply) reply({ success: false, error: error.message });
            }
        });
    }

    static sendUpdateToWatch(data: any) {
        if (!sendMessage) return;
        sendMessage(data, (resp: any) => {
            console.log('Watch received payload: ', resp);
        });
    }
}
