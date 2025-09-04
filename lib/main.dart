import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dart_openai/dart_openai.dart';
import 'screens/chat_screen.dart';
import 'services/chat_service.dart';
import 'models/local_response.dart';
import 'config/env.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize OpenAI - Replace with your API key
  OpenAI.apiKey = Environment.openAiKey;
  
  // Sample local responses
  final localResponses = [
    LocalResponse(
      id: '1',
      patterns: ['hello', 'hi', 'hey'],
      keywords: ['hello', 'hi', 'hey'],
      intent: 'greeting',
      response: 'Hello! I am Kalki. Welcome to RTW, How can I help you today?',
      suggestions: ['Tell me about your services', 'I need help', 'How does this work?'],
    ),
    LocalResponse(
      id: '2',
      patterns: ['bye', 'goodbye', 'see you'],
      keywords: ['bye', 'goodbye', 'later'],
      intent: 'farewell',
      response: 'Goodbye! Have a great day! Feel free to come back if you need anything else.',
      suggestions: ['Start new chat', 'Give feedback'],
    ),
    LocalResponse(
      id: '3',
      patterns: ['help', 'support', 'assist'],
      keywords: ['help', 'support', 'how', 'can', 'assist'],
      intent: 'help_request',
      response: 'I\'m here to help! What specific assistance do you need?',
      suggestions: ['Technical support', 'General questions', 'Feature information'],
    ),
    LocalResponse(
      id: '4',
      patterns: ['thank', 'thanks', 'appreciate'],
      keywords: ['thank', 'thanks', 'appreciate'],
      intent: 'gratitude',
      response: 'You\'re welcome! Is there anything else you\'d like to know?',
      suggestions: ['Yes, I have another question', 'No, that\'s all'],
    ),
    LocalResponse(
      id: '5',
      patterns: ['how does this work', 'what can you do', 'how do you work'],
      keywords: ['how does this work', 'what can you do', 'how do you work'],
      intent: 'functionality',
      response: 'I\'m an AI assistant that can help you with various tasks. I can answer questions, provide information, and assist with different topics. For complex queries, I use advanced AI to generate helpful responses.',
      suggestions: ['Show examples', 'Ask a question', 'Get help'],
    ),
    // RTW-specific responses
    LocalResponse(
      id: '6',
      patterns: ['what is rtw', 'tell me about rtw', 'explain rtw'],
      keywords: ['what', 'rtw', 'about', 'explain'],
      intent: 'rtw_info',
      response: 'RTW is a crypto project that rewards users for planting and growing trees 🌱.',
      suggestions: ['How do I earn?', 'Why RTW?', 'Public sale info'],
    ),
    LocalResponse(
      id: '7',
      patterns: ['how do i earn', 'earning', 'make money', 'rewards'],
      keywords: ['earn', 'earning', 'rewards', 'money'],
      intent: 'earning_info',
      response: 'You earn by planting trees, tracking their growth, and getting rewarded in RTW tokens 💰.',
      suggestions: ['Tell me more about RTW', 'Public sale info', 'Why RTW?'],
    ),
    LocalResponse(
      id: '8',
      patterns: ['why rtw', 'why choose rtw', 'benefits'],
      keywords: ['why', 'benefits', 'choose'],
      intent: 'rtw_benefits',
      response: 'Because every tree you plant not only helps the planet 🌍 but also rewards you financially.',
      suggestions: ['How do I earn?', 'Public sale info', 'What is RTW?'],
    ),
    LocalResponse(
      id: '9',
      patterns: ['public sale', 'token sale', 'buy rtw', 'sale info'],
      keywords: ['sale', 'public', 'token', 'buy'],
      intent: 'sale_info',
      response: 'The RTW public sale is live 🚀 — don\'t miss your chance to be part of the movement!',
      suggestions: ['What is RTW?', 'How do I earn?', 'Why RTW?'],
    ),
  ];

  // Debug print local responses
  print('Available responses: ${localResponses.length}');
  for (var response in localResponses) {
    print('Response ID: ${response.id}');
    print('Patterns: ${response.patterns}');
  }

  runApp(
    Provider(
      create: (context) => ChatService(
        openAI: OpenAI.instance,
        localResponses: localResponses,
      ),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chat Bot',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const ChatScreen(),
    );
  }
}