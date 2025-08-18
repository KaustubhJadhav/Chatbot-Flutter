class LocalResponse {
  final String id;
  final List<String> patterns;
  final List<String> keywords;
  final String intent;
  final String response;
  final List<String>? suggestions;
  final double confidence;

  LocalResponse({
    required this.id,
    required this.patterns,
    required this.keywords,
    required this.intent,
    required this.response,
    this.suggestions,
    this.confidence = 0.0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patterns': patterns,
      'keywords': keywords,
      'intent': intent,
      'response': response,
      'suggestions': suggestions,
      'confidence': confidence,
    };
  }

  factory LocalResponse.fromJson(Map<String, dynamic> json) {
    return LocalResponse(
      id: json['id'],
      patterns: (json['patterns'] as List<dynamic>).cast<String>(),
      keywords: (json['keywords'] as List<dynamic>).cast<String>(),
      intent: json['intent'],
      response: json['response'],
      suggestions: (json['suggestions'] as List<dynamic>?)?.cast<String>(),
      confidence: json['confidence'] ?? 0.0,
    );
  }
}
