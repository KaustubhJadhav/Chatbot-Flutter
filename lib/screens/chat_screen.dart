import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../models/message.dart';
import '../services/chat_service.dart';
import '../services/voice_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Message> _messages = [];
  final VoiceService _voiceService = VoiceService();
  bool _isTyping = false;
  bool _isListening = false;
  
  // Timer related variables
  Stopwatch _stopwatch = Stopwatch();
  String _timerText = '00:00';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initializeVoice();
  }

  Future<void> _initializeVoice() async {
    await _voiceService.initialize();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _stopwatch.start();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      final minutes = _stopwatch.elapsed.inMinutes;
      final seconds = _stopwatch.elapsed.inSeconds % 60;
      setState(() {
        _timerText = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
      });
    });
  }

  void _stopTimer() {
    _stopwatch.stop();
    _stopwatch.reset();
    _timer?.cancel();
    setState(() {
      _timerText = '00:00';
    });
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final message = Message(
      content: _messageController.text,
      sender: MessageSender.user,
    );

    setState(() {
      _messages.add(message);
      _isTyping = true;
      _messageController.clear();
    });

    try {
      final chatService = Provider.of<ChatService>(context, listen: false);
      final response = await chatService.processMessage(message);

      setState(() {
        _messages.add(response);
        _isTyping = false;
      });
      
      // Speak the bot's response
      await _voiceService.speak(response.content);
    } catch (e) {
      setState(() {
        _messages.add(
          Message(
            content: "Sorry, something went wrong. Please try again.",
            sender: MessageSender.bot,
          ),
        );
        _isTyping = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat Bot'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[_messages.length - 1 - index];
                return _MessageBubble(
                  message: message,
                  voiceService: _voiceService,
                );
              },
            ),
          ),
          if (_isTyping)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Future<void> _toggleListening() async {
    if (_voiceService.isListening) {
      await _voiceService.stopListening();
      setState(() => _isListening = false);
      _stopTimer();
    } else {
      setState(() => _isListening = true);
      _startTimer();
      await _voiceService.startListening((recognizedWords) {
        _messageController.text = recognizedWords;
        _sendMessage();
        _stopTimer();
      });
    }
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, -2),
            blurRadius: 4,
            color: Colors.black.withOpacity(0.1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Voice input button and timer
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(_isListening ? Icons.mic_off : Icons.mic,
                    color: _isListening ? Colors.red : null),
                onPressed: _toggleListening,
              ),
              if (_isListening)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    _timerText,
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          // Text input field
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                hintText: 'Type a message or tap mic to speak...',
                border: InputBorder.none,
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          // Send button
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final Message message;
  final VoiceService voiceService;

  const _MessageBubble({
    required this.message,
    required this.voiceService,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == MessageSender.user;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser)
            const CircleAvatar(
              child: Icon(Icons.android),
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isUser
                    ? Theme.of(context).primaryColor
                    : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          message.content,
                          style: TextStyle(
                            color: isUser ? Colors.white : null,
                          ),
                        ),
                      ),
                      if (!isUser) // Only show speak button for bot messages
                        IconButton(
                          icon: Icon(
                            Icons.volume_up,
                            size: 20,
                            color: isUser ? Colors.white : Colors.grey,
                          ),
                          onPressed: () => voiceService.speak(message.content),
                        ),
                    ],
                  ),
                  if (message.suggestions != null) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: message.suggestions!
                          .map((suggestion) => ActionChip(
                                label: Text(suggestion),
                                onPressed: () {
                                  // Handle suggestion tap
                                },
                              ))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (isUser)
            const CircleAvatar(
              child: Icon(Icons.person),
            ),
        ],
      ),
    );
  }
}
