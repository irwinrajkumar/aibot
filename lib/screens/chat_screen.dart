import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/message_input_field.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late TextEditingController _messageController;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();

    final chatProvider = context.read<ChatProvider>();
    final sessionProvider = context.read<SessionProvider>();

    await chatProvider.sendMessage(text);

    // Update session
    sessionProvider.updateSession(
      chatProvider.currentSessionId,
      messageCount: chatProvider.getMessageCount(),
    );

    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, child) {
        return Column(
          children: [
            // Messages List
            Expanded(
              child: chatProvider.messages.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 64.0,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 16.0),
                          Text(
                            'No messages yet',
                            style: TextStyle(
                              fontSize: 18.0,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: 8.0),
                          Text(
                            'Start a conversation with the AI',
                            style: TextStyle(
                              fontSize: 14.0,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: chatProvider.messages.length,
                      itemBuilder: (context, index) {
                        final message = chatProvider.messages[index];
                        return ChatBubble(
                          message: message.text,
                          isUser: message.isUser,
                          timestamp: message.formattedTime,
                          onDelete: message.isUser
                              ? () {
                                  chatProvider.deleteMessage(message.id);
                                }
                              : null,
                        );
                      },
                    ),
            ),

            // Error Message
            if (chatProvider.error != null)
              Container(
                padding: EdgeInsets.all(12.0),
                margin: EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red),
                    SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        chatProvider.error!,
                        style: TextStyle(color: Colors.red[900]),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.red),
                      onPressed: chatProvider.clearError,
                      iconSize: 20.0,
                    ),
                  ],
                ),
              ),

            // Loading Indicator
            if (chatProvider.isLoading)
              LoadingIndicator(),

            // Message Input
            MessageInputField(
              controller: _messageController,
              onSend: _sendMessage,
              isLoading: chatProvider.isLoading,
            ),
          ],
        );
      },
    );
  }
}

