class Env {
  // TODO: In a real production app, use --dart-define or a .env file.
  // For now, we keep it here but separated from the service logic.
  static const String groqApiKey = String.fromEnvironment('GROQ_API_KEY', defaultValue: '');
  static const String groqBaseUrl = 'https://api.groq.com/openai/v1/chat/completions';
  static const String groqModel = 'llama-3.1-8b-instant';
}
