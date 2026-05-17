abstract class AppConstants {
  static const String geminiModel = 'gemini-2.5-flash';
  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta';
  static const int maxTokens = 8192;
  static const Duration streamTimeout = Duration(seconds: 120);
  static const Duration typingAnimationDuration = Duration(milliseconds: 600);
  static const Duration bubbleEntranceDuration = Duration(milliseconds: 350);
  static const Duration themeSwitchDuration = Duration(milliseconds: 200);
  static const Duration copyRevertDuration = Duration(milliseconds: 1500);
  static const double bubbleMaxWidthFraction = 0.78;
  static const double drawerWidth = 300.0;
  static const int maxConversationHistory = 50;
  static const String conversationsBoxName = 'conversations';
  static const String settingsBoxName = 'settings';
  static const String themeKey = 'themeMode';
  static const String onboardingKey = 'onboardingComplete';
  static const String apiKeyHiveKey = 'geminiApiKey';
}

abstract class AppStrings {
  static const String appName = 'Manus';
  static const String tagline = 'Your intelligent assistant';
  static const String newChat = 'New Chat';
  static const String searchConversations = 'Search conversations';
  static const String settings = 'Settings';
  static const String appearance = 'Appearance';
  static const String systemDefault = 'System Default';
  static const String light = 'Light';
  static const String dark = 'Dark';
  static const String geminiApiKey = 'Gemini API Key';
  static const String pasteApiKey = 'Paste your API key';
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String deleteConversation = 'Delete conversation?';
  static const String deleteConfirm =
      'This will permanently remove this conversation.';
  static const String delete = 'Delete';
  static const String copied = 'Copied';
  static const String copy = 'Copy';
  static const String retry = 'Retry';
  static const String stopGeneration = 'Stop';
  static const String today = 'Today';
  static const String yesterday = 'Yesterday';
  static const String thisWeek = 'This Week';
  static const String older = 'Older';
}

abstract class SuggestionPrompts {
  static const List<String> defaults = [
    'Explain quantum computing in simple terms',
    'Write a Python script to sort a list',
    'Help me draft a professional email',
    'What are the best practices for REST APIs?',
    'Summarize the key ideas in clean code',
    'Create a weekly workout plan',
  ];
}
