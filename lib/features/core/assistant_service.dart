import 'package:flutter_tts/flutter_tts.dart';

class AssistantService {
  static final AssistantService _instance = AssistantService._internal();
  factory AssistantService() => _instance;
  AssistantService._internal();

  final FlutterTts _tts = FlutterTts();
  
  bool _isInitialized = false;
  
  // Getters
  bool get isInitialized => _isInitialized;
  bool get canListen => false; // TTS-only mode

  /// Initialize the assistant service (TTS-only)
  Future<bool> initialize() async {
    if (_isInitialized) return true;
    
    try {
      await _initializeTts();
      _isInitialized = true;
      return true;
    } catch (e) {
      print('TTS initialization failed: $e');
      return false;
    }
  }

  /// Initialize Text-to-Speech
  Future<void> _initializeTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
  }

  /// Speak text using TTS
  Future<void> speak(String text) async {
    if (!_isInitialized) return;
    
    try {
      await _tts.speak(text);
    } catch (e) {
      print('TTS error: $e');
    }
  }

  /// Start listening for voice input (not available in TTS-only mode)
  Future<void> startListening({
    required Function(String) onResult,
    required Function(String) onError,
  }) async {
    onError('Voice input not available - TTS-only mode');
  }

  /// Stop listening (not applicable in TTS-only mode)
  Future<void> stopListening() async {
    // No-op in TTS-only mode
  }

  /// Process voice command and return appropriate response
  String processVoiceCommand(String command) {
    final lowerCommand = command.toLowerCase();
    
    // Time-related commands
    if (lowerCommand.contains('time') || lowerCommand.contains('clock')) {
      if (lowerCommand.contains('in') || lowerCommand.contains('at')) {
        // Extract location from command
        return _handleTimeQuery(command);
      }
      return 'Current time is ${DateTime.now().toString().substring(11, 16)}';
    }
    
    // Meeting/scheduling commands
    if (lowerCommand.contains('meeting') || lowerCommand.contains('schedule')) {
      return 'Let me help you find the perfect meeting time. Opening Golden Window...';
    }
    
    // Travel commands
    if (lowerCommand.contains('travel') || lowerCommand.contains('trip') || lowerCommand.contains('jet lag')) {
      return 'I can help you prepare for your trip. Let me show you some jet lag tips...';
    }
    
    // Default greeting
    if (lowerCommand.contains('hello') || lowerCommand.contains('hi')) {
      return getContextualGreeting();
    }
    
    return 'I heard: "$command". How can I help you with time management today?';
  }

  /// Handle time queries for specific locations
  String _handleTimeQuery(String command) {
    // This would integrate with timezone service
    // For now, return a placeholder
    return 'Let me check the time for that location...';
  }

  /// Get contextual greeting based on time and user context
  String getContextualGreeting() {
    final hour = DateTime.now().hour;
    
    if (hour < 12) {
      return 'Good morning! Ready to conquer your day across time zones?';
    } else if (hour < 17) {
      return 'Good afternoon! How can I help you coordinate time today?';
    } else {
      return 'Good evening! Planning something for tomorrow, or checking in with the world?';
    }
  }

  /// Dispose resources
  void dispose() {
    _tts.stop();
  }
}