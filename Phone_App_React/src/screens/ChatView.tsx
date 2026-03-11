import React, { useState, useRef, useEffect } from 'react';
import { View, Text, StyleSheet, TextInput, TouchableOpacity, ScrollView, ActivityIndicator, KeyboardAvoidingView, Platform } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import uuid from 'react-native-uuid';

interface Message {
    id: string;
    role: 'user' | 'assistant';
    content: string;
}

const A2A_ENDPOINT = 'http://localhost:8000/a2a/triage/v1/message';

export default function ChatView() {
    const [messages, setMessages] = useState<Message[]>([
        { id: 'msg-init', role: 'assistant', content: "Hello! I'm your 42 Bank Assistant. How can I help you manage your money today?" }
    ]);
    const [inputText, setInputText] = useState('');
    const [isTyping, setIsTyping] = useState(false);
    const [contextId] = useState<string>(() => uuid.v4() as string);
    const scrollViewRef = useRef<ScrollView>(null);

    useEffect(() => {
        scrollViewRef.current?.scrollToEnd({ animated: true });
    }, [messages, isTyping]);

    const sendMessage = async () => {
        const text = inputText.trim();
        if (!text) return;

        const userMessage: Message = { id: uuid.v4() as string, role: 'user', content: text };
        setMessages(prev => [...prev, userMessage]);
        setInputText('');
        setIsTyping(true);

        try {
            const response = await fetch(A2A_ENDPOINT, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    message: {
                        contextId,
                        parts: [{ kind: 'text', text }]
                    }
                }),
            });

            if (!response.ok) {
                throw new Error(`HTTP error! status: ${response.status}`);
            }

            const data = await response.json();

            let assistantText = 'No response';
            if (data?.result?.parts && data.result.parts.length > 0) {
                assistantText = data.result.parts.map((p: any) => p.text).join('\n');
            }

            const assistantMessage: Message = { id: data?.result?.messageId || uuid.v4() as string, role: 'assistant', content: assistantText };
            setMessages(prev => [...prev, assistantMessage]);

        } catch (error: any) {
            setMessages(prev => [...prev, { id: uuid.v4() as string, role: 'assistant', content: `Sorry, I had trouble processing that request: ${error.message}` }]);
        } finally {
            setIsTyping(false);
        }
    };

    return (
        <KeyboardAvoidingView
            style={styles.container}
            behavior={Platform.OS === 'ios' ? 'padding' : undefined}
            keyboardVerticalOffset={Platform.OS === 'ios' ? 90 : 0}
        >
            <Text style={styles.headerTitle}>Assistant</Text>

            <ScrollView
                ref={scrollViewRef}
                style={styles.chatArea}
                contentContainerStyle={styles.chatContent}
            >
                {messages.map((msg) => (
                    <View key={msg.id} style={[styles.messageBubble, msg.role === 'user' ? styles.userBubble : styles.assistantBubble]}>
                        <Text style={[styles.messageText, msg.role === 'user' ? styles.userText : styles.assistantText]}>
                            {msg.content}
                        </Text>
                    </View>
                ))}

                {isTyping && (
                    <View style={styles.typingContainer}>
                        <ActivityIndicator size="small" color="#00e5ff" />
                        <Text style={styles.typingText}>Thinking...</Text>
                    </View>
                )}
            </ScrollView>

            <View style={styles.inputArea}>
                <View style={styles.inputContainer}>
                    <TextInput
                        style={styles.input}
                        placeholder="Ask anything..."
                        placeholderTextColor="gray"
                        value={inputText}
                        onChangeText={setInputText}
                        multiline
                        maxLength={500}
                    />
                    <TouchableOpacity
                        style={[styles.sendButton, (!inputText.trim() || isTyping) && styles.sendButtonDisabled]}
                        onPress={sendMessage}
                        disabled={!inputText.trim() || isTyping}
                    >
                        <Ionicons name="arrow-up-circle" size={36} color={(!inputText.trim() || isTyping) ? 'gray' : '#00e5ff'} />
                    </TouchableOpacity>
                </View>
            </View>
        </KeyboardAvoidingView>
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
        paddingBottom: 8,
        borderBottomWidth: StyleSheet.hairlineWidth,
        borderBottomColor: '#38383A',
    },
    chatArea: {
        flex: 1,
        backgroundColor: '#121212',
    },
    chatContent: {
        padding: 16,
        gap: 16,
    },
    messageBubble: {
        padding: 12,
        borderRadius: 16,
        maxWidth: '80%',
    },
    userBubble: {
        backgroundColor: '#00e5ff',
        alignSelf: 'flex-end',
        borderBottomRightRadius: 4,
    },
    assistantBubble: {
        backgroundColor: '#1E1E1E',
        alignSelf: 'flex-start',
        borderBottomLeftRadius: 4,
    },
    messageText: {
        fontSize: 16,
        lineHeight: 22,
    },
    userText: {
        color: '#000000',
        fontWeight: '500',
    },
    assistantText: {
        color: '#FFFFFF',
    },
    typingContainer: {
        flexDirection: 'row',
        alignItems: 'center',
        gap: 8,
        alignSelf: 'flex-start',
        padding: 8,
    },
    typingText: {
        color: 'gray',
        fontSize: 14,
    },
    inputArea: {
        padding: 12,
        backgroundColor: '#000000',
        borderTopWidth: StyleSheet.hairlineWidth,
        borderTopColor: '#38383A',
    },
    inputContainer: {
        flexDirection: 'row',
        alignItems: 'flex-end',
        backgroundColor: '#1C1C1E',
        borderRadius: 20,
        paddingHorizontal: 12,
        paddingVertical: 6,
    },
    input: {
        flex: 1,
        color: 'white',
        fontSize: 16,
        maxHeight: 120,
        minHeight: 36,
        paddingTop: 8,
        paddingBottom: 8,
    },
    sendButton: {
        marginLeft: 8,
        justifyContent: 'center',
        alignItems: 'center',
    },
    sendButtonDisabled: {
        opacity: 0.5,
    },
});
