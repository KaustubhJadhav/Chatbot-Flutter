import 'package:dart_openai/dart_openai.dart';
import '../models/message.dart';
import '../models/local_response.dart';

class ChatService {
  final OpenAI? openAI;
  final List<LocalResponse> localResponses;

  ChatService({
    this.openAI,
    this.localResponses = const [],
  });

  Future<Message> processMessage(Message userMessage) async {
    // First, try to find a local response
    final localResponse = _findLocalResponse(userMessage.content);
    
    // Debug print
    print('User message: ${userMessage.content}');
    print('Found local response: ${localResponse?.response}');
    
    if (localResponse != null) {
      return Message(
        content: localResponse.response,
        sender: MessageSender.bot,
        suggestions: localResponse.suggestions,
      );
    }

    // If no local response found, return default message
    return Message(
      content: "I can only understand basic commands right now. Try saying 'hi', 'help', or 'what can you do?'",
      sender: MessageSender.bot,
      suggestions: ['Hello', 'Help', 'What can you do?'],
    );

    // Fallback response if no OpenAI and no local match
    return Message(
      content: "I'm sorry, I couldn't process your request at this time.",
      sender: MessageSender.bot,
    );
  }

  LocalResponse? _findLocalResponse(String message) {
    final lowercaseMessage = message.toLowerCase().trim();
    
    for (final response in localResponses) {
      // First try exact pattern matches
      if (response.patterns.contains(lowercaseMessage)) {
        print('Found exact pattern match: $lowercaseMessage');
        return response;
      }
      
      // Then try partial pattern matches
      for (final pattern in response.patterns) {
        if (lowercaseMessage.contains(pattern.toLowerCase())) {
          print('Found partial pattern match: $pattern in $lowercaseMessage');
          return response;
        }
      }
      
      // Finally try keyword matching
      final messageWords = lowercaseMessage.split(' ');
      final matchedKeywords = response.keywords
          .where((keyword) => messageWords.contains(keyword.toLowerCase()))
          .length;
      
      if (matchedKeywords / response.keywords.length > 0.8) {
        print('Found keyword match: ${response.keywords}');
        return response;
      }
    }
    
    print('No match found for: $lowercaseMessage');
    return null;
  }

  Future<String> _getOpenAIResponse(String message) async {
    if (openAI == null) throw Exception('OpenAI not configured');

    try {
      final completion = await openAI!.chat.create(
        model: 'gpt-3.5-turbo',
        messages: [
          OpenAIChatCompletionChoiceMessageModel(
            content: [
              OpenAIChatCompletionChoiceMessageContentItemModel.text(message),
            ],
            role: OpenAIChatMessageRole.user,
          ),
        ],
      );

      final responseContent = completion.choices.first.message.content;
      if (responseContent != null && responseContent.isNotEmpty) {
        return responseContent.first.text ?? "I couldn't understand that.";
      }
      return "I couldn't understand that.";
    } catch (e) {
      print('OpenAI Error: $e');
      throw Exception('Failed to get response from OpenAI');
    }
  }
}
