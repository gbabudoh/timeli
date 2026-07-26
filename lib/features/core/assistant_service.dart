import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class AssistantService {
  static final AssistantService _instance = AssistantService._internal();
  factory AssistantService() => _instance;
  AssistantService._internal();

  final FlutterTts _tts = FlutterTts();
  final SpeechToText _speech = SpeechToText();

  bool _isInitialized = false;
  bool _speechAvailable = false;
  bool _isListening = false;
  Function(String)? _activeOnError;
  Timer? _noSpeechTimer;

  static const _listenFor = Duration(seconds: 15);
  static const _pauseFor = Duration(seconds: 3);

  // Getters
  bool get isInitialized => _isInitialized;
  bool get canListen => _speechAvailable;
  bool get isListening => _isListening;

  /// Initialize the assistant service (TTS + speech recognition)
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      await _initializeTts();
      _speechAvailable = await _speech.initialize(
        onError: (error) {
          _isListening = false;
          _resolveActiveError(error.errorMsg);
        },
        onStatus: (status) {
          _isListening = status == 'listening';
        },
      );
      _isInitialized = true;
      return true;
    } catch (e) {
      print('Assistant initialization failed: $e');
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

  /// Stop any ongoing speech
  Future<void> stopSpeaking() async {
    await _tts.stop();
  }

  /// Resolve the pending listen session's error callback exactly once,
  /// whichever path (real error or the fallback timer) gets there first.
  void _resolveActiveError(String message) {
    final callback = _activeOnError;
    _activeOnError = null;
    _noSpeechTimer?.cancel();
    _noSpeechTimer = null;
    callback?.call(message);
  }

  /// Start listening for voice input
  Future<void> startListening({
    required Function(String) onResult,
    required Function(String) onError,
  }) async {
    if (!_speechAvailable) {
      onError('Voice input is not available on this device');
      return;
    }

    if (_isListening) return;

    _activeOnError = onError;

    await _speech.listen(
      onResult: (result) {
        if (result.finalResult && result.recognizedWords.isNotEmpty) {
          _activeOnError = null;
          _noSpeechTimer?.cancel();
          _noSpeechTimer = null;
          onResult(result.recognizedWords);
        }
      },
      listenOptions: SpeechListenOptions(
        partialResults: false,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
        listenFor: _listenFor,
        pauseFor: _pauseFor,
      ),
    );
    _isListening = true;

    // Fallback in case the session ends (silence, platform quirk) without
    // ever delivering a final result or an explicit error. Runs after the
    // full listen window plus a buffer so it never races a real result.
    _noSpeechTimer?.cancel();
    _noSpeechTimer = Timer(_listenFor + _pauseFor + const Duration(seconds: 2), () {
      _resolveActiveError('No speech detected. Please try again.');
    });
  }

  /// Stop listening
  Future<void> stopListening() async {
    _noSpeechTimer?.cancel();
    _noSpeechTimer = null;
    _activeOnError = null;
    if (_isListening) {
      await _speech.stop();
      _isListening = false;
    }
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
    _noSpeechTimer?.cancel();
    _tts.stop();
    _speech.stop();
  }
}
