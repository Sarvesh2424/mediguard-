import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/conversation_history_widget.dart';
import './widgets/language_selector_widget.dart';
import './widgets/voice_control_widget.dart';
import './widgets/voice_waveform_widget.dart';

class VoiceAssistant extends StatefulWidget {
  const VoiceAssistant({super.key});

  @override
  State<VoiceAssistant> createState() => _VoiceAssistantState();
}

class _VoiceAssistantState extends State<VoiceAssistant>
    with TickerProviderStateMixin {
  // Voice recording
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isListening = false;
  bool _isProcessing = false;
  double _audioLevel = 0.0;
  Timer? _audioLevelTimer;
  String? _currentRecordingPath;

  // Language and conversation
  String _selectedLanguage = 'en';
  final List<ConversationMessage> _conversationHistory = [];
  final ScrollController _scrollController = ScrollController();

  // Mock data for demonstration
  final List<Map<String, dynamic>> _mockResponses = [
    {
      "query": "drug interaction",
      "response":
          "I found potential interactions between aspirin and warfarin. This combination may increase bleeding risk. Please consult your doctor before taking these medications together.",
      "type": MessageType.warning,
      "audioPath": "mock_audio_1.mp3"
    },
    {
      "query": "set reminder",
      "response":
          "I've set a medication reminder for insulin at 8:00 AM daily. You'll receive notifications 15 minutes before each dose.",
      "type": MessageType.success,
      "audioPath": "mock_audio_2.mp3"
    },
    {
      "query": "pharmacy",
      "response":
          "I found 3 pharmacies within 2km of your location. Apollo Pharmacy is the closest at 0.8km away. Would you like directions?",
      "type": MessageType.normal,
      "audioPath": "mock_audio_3.mp3"
    },
    {
      "query": "what is",
      "response":
          "Metformin is a medication used to treat type 2 diabetes. It helps control blood sugar levels by reducing glucose production in the liver.",
      "type": MessageType.normal,
      "audioPath": "mock_audio_4.mp3"
    },
    {
      "query": "blood pressure",
      "response":
          "CRITICAL: Ibuprofen can interfere with blood pressure medications and may increase your blood pressure. Avoid this combination and contact your doctor immediately.",
      "type": MessageType.critical,
      "audioPath": "mock_audio_5.mp3"
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeVoiceAssistant();
    _addWelcomeMessage();
  }

  @override
  void dispose() {
    _audioLevelTimer?.cancel();
    _audioRecorder.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeVoiceAssistant() async {
    await _requestMicrophonePermission();
  }

  Future<bool> _requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  void _addWelcomeMessage() {
    final welcomeMessage = ConversationMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text:
          "Hello! I'm your medical voice assistant. I can help you check drug interactions, set medication reminders, find pharmacies, and answer questions about medications. How can I assist you today?",
      isUser: false,
      timestamp: DateTime.now(),
      type: MessageType.normal,
      audioPath: "welcome_audio.mp3",
    );

    setState(() {
      _conversationHistory.add(welcomeMessage);
    });
  }

  Future<void> _startListening() async {
    if (!await _requestMicrophonePermission()) {
      _showPermissionDialog();
      return;
    }

    try {
      if (await _audioRecorder.hasPermission()) {
        setState(() {
          _isListening = true;
          _isProcessing = false;
        });

        // Start recording
        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: 'voice_input_${DateTime.now().millisecondsSinceEpoch}.m4a',
        );

        // Start audio level monitoring
        _startAudioLevelMonitoring();

        // Auto-stop after 30 seconds
        Timer(const Duration(seconds: 30), () {
          if (_isListening) {
            _stopListening();
          }
        });

        HapticFeedback.mediumImpact();
      }
    } catch (e) {
      setState(() {
        _isListening = false;
      });
      _showErrorMessage('Failed to start voice recording. Please try again.');
    }
  }

  Future<void> _stopListening() async {
    if (!_isListening) return;

    try {
      _currentRecordingPath = await _audioRecorder.stop();
      _audioLevelTimer?.cancel();

      setState(() {
        _isListening = false;
        _isProcessing = true;
        _audioLevel = 0.0;
      });

      HapticFeedback.lightImpact();

      // Simulate processing delay
      await Future.delayed(const Duration(seconds: 2));

      // Process the voice input
      await _processVoiceInput();
    } catch (e) {
      setState(() {
        _isListening = false;
        _isProcessing = false;
      });
      _showErrorMessage('Failed to process voice input. Please try again.');
    }
  }

  void _startAudioLevelMonitoring() {
    _audioLevelTimer =
        Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!_isListening) {
        timer.cancel();
        return;
      }

      // Simulate audio level changes
      setState(() {
        _audioLevel = math.Random().nextDouble() * 0.8 + 0.2;
      });
    });
  }

  Future<void> _processVoiceInput() async {
    // Simulate voice-to-text conversion
    final mockUserInput = _generateMockUserInput();

    // Add user message to conversation
    final userMessage = ConversationMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: mockUserInput,
      isUser: true,
      timestamp: DateTime.now(),
    );

    setState(() {
      _conversationHistory.add(userMessage);
      _isProcessing = false;
    });

    _scrollToBottom();

    // Generate AI response
    await Future.delayed(const Duration(milliseconds: 500));
    _generateAIResponse(mockUserInput);
  }

  String _generateMockUserInput() {
    final mockInputs = [
      "Can I take aspirin with warfarin?",
      "Set a reminder for my insulin at 8 AM",
      "Find a pharmacy near me",
      "What is metformin used for?",
      "Can I take ibuprofen with my blood pressure medicine?",
      "How much paracetamol can I take?",
      "What are the side effects of atorvastatin?",
      "Is it safe to take vitamin D with calcium?",
    ];

    return mockInputs[math.Random().nextInt(mockInputs.length)];
  }

  void _generateAIResponse(String userInput) {
    // Find appropriate response based on keywords
    Map<String, dynamic>? responseData;

    for (final response in _mockResponses) {
      if (userInput.toLowerCase().contains(response["query"])) {
        responseData = response;
        break;
      }
    }

    // Default response if no match found
    responseData ??= {
      "response":
          "I understand you're asking about medication. For specific medical advice, please consult with your healthcare provider. I can help with general drug information, interaction checks, and medication reminders.",
      "type": MessageType.normal,
      "audioPath": "default_audio.mp3"
    };

    final aiMessage = ConversationMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: responseData["response"],
      isUser: false,
      timestamp: DateTime.now(),
      type: responseData["type"],
      audioPath: responseData["audioPath"],
    );

    setState(() {
      _conversationHistory.add(aiMessage);
    });

    _scrollToBottom();

    // Trigger haptic feedback for critical messages
    if (responseData["type"] == MessageType.critical) {
      HapticFeedback.heavyImpact();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _onLanguageChanged(String languageCode) {
    setState(() {
      _selectedLanguage = languageCode;
    });

    // Add language change confirmation message
    final confirmationMessage = ConversationMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text:
          "Language changed to ${_getLanguageName(languageCode)}. I'll now respond in this language.",
      isUser: false,
      timestamp: DateTime.now(),
      type: MessageType.success,
    );

    setState(() {
      _conversationHistory.add(confirmationMessage);
    });

    _scrollToBottom();
  }

  String _getLanguageName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'ta':
        return 'Tamil';
      case 'te':
        return 'Telugu';
      case 'hi':
        return 'Hindi';
      case 'ml':
        return 'Malayalam';
      default:
        return 'English';
    }
  }

  void _clearConversationHistory() {
    setState(() {
      _conversationHistory.clear();
    });
    _addWelcomeMessage();
  }

  void _playAudio(String messageId) {
    // Find message and update playing state
    final messageIndex =
        _conversationHistory.indexWhere((msg) => msg.id == messageId);
    if (messageIndex != -1) {
      setState(() {
        // Stop all other audio
        for (int i = 0; i < _conversationHistory.length; i++) {
          _conversationHistory[i] =
              _conversationHistory[i].copyWith(isPlaying: false);
        }
        // Start playing this audio
        _conversationHistory[messageIndex] =
            _conversationHistory[messageIndex].copyWith(isPlaying: true);
      });

      // Simulate audio playback duration
      Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _conversationHistory[messageIndex] =
                _conversationHistory[messageIndex].copyWith(isPlaying: false);
          });
        }
      });
    }
  }

  void _stopAudio(String messageId) {
    final messageIndex =
        _conversationHistory.indexWhere((msg) => msg.id == messageId);
    if (messageIndex != -1) {
      setState(() {
        _conversationHistory[messageIndex] =
            _conversationHistory[messageIndex].copyWith(isPlaying: false);
      });
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Microphone Permission Required',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: Text(
          'Voice Assistant needs microphone access to listen to your voice commands. Please grant permission in your device settings.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Voice Assistant',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.pop(context);
          },
          icon: CustomIconWidget(
            iconName: 'arrow_back_ios',
            size: 24,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pushNamed(context, '/dashboard');
            },
            icon: CustomIconWidget(
              iconName: 'dashboard',
              size: 24,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Language selector
            LanguageSelectorWidget(
              selectedLanguage: _selectedLanguage,
              onLanguageChanged: _onLanguageChanged,
            ),

            SizedBox(height: 2.h),

            // Voice waveform visualization
            VoiceWaveformWidget(
              isListening: _isListening,
              isProcessing: _isProcessing,
              audioLevel: _audioLevel,
            ),

            SizedBox(height: 2.h),

            // Conversation history
            Expanded(
              child: ConversationHistoryWidget(
                messages: _conversationHistory,
                onPlayAudio: _playAudio,
                onStopAudio: _stopAudio,
                scrollController: _scrollController,
              ),
            ),

            // Voice controls
            VoiceControlWidget(
              isListening: _isListening,
              isProcessing: _isProcessing,
              onStartListening: _startListening,
              onStopListening: _stopListening,
              onClearHistory: _clearConversationHistory,
              selectedLanguage: _selectedLanguage,
            ),
          ],
        ),
      ),
    );
  }
}
