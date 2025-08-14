import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mediguard/widgets/custom_bottom_bar.dart';
import 'package:path_provider/path_provider.dart';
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
    await _requestPermission();
  }

  Future<bool> _requestPermission() async {
    final status = await Permission.microphone.status;
    if (!status.isGranted) {
      final result = await Permission.microphone.request();
      return result.isGranted;
    }
    return true;
  }

  Future<String> _getFilePath() async {
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/voice_input_${DateTime.now().millisecondsSinceEpoch}.m4a';
    return path;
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
    if (!await _requestPermission()) {
      _showPermissionDialog();
      return;
    }

    try {
      if (await _audioRecorder.hasPermission()) {
        final filePath = await _getFilePath();
        // Start recording
        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: filePath,
        );

        setState(() {
          _isListening = true;
          _isProcessing = false;
        });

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
      backgroundColor: const Color(0xFFF8F9FA), // Light gray background
      body: Column(
        children: [
          // Modern App Bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  offset: const Offset(0, 2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                child: Row(
                  children: [
                    // Title and status
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Medical Assistant',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF2D3748),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: _isListening 
                                    ? Colors.red 
                                    : _isProcessing 
                                      ? Colors.orange 
                                      : Colors.green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _isListening 
                                  ? 'Listening...' 
                                  : _isProcessing 
                                    ? 'Processing...' 
                                    : 'Ready to help',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: const Color(0xFF64748B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    // Actions
                    Row(
                      children: [
                        // Language selector (compact)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F0F0),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButton<String>(
                            value: _selectedLanguage,
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                _onLanguageChanged(newValue);
                              }
                            },
                            underline: const SizedBox(),
                            isDense: true,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFF2D3748),
                              fontWeight: FontWeight.w600,
                            ),
                            items: const [
                              DropdownMenuItem(value: 'en', child: Text('EN')),
                              DropdownMenuItem(value: 'ta', child: Text('தமிழ்')),
                              DropdownMenuItem(value: 'te', child: Text('తెలుగు')),
                              DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
                              DropdownMenuItem(value: 'ml', child: Text('മലയാളം')),
                            ],
                          ),
                        ),
                        
                        const SizedBox(width: 8),
                        
                        // Clear chat button
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F0F0),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            onPressed: _clearConversationHistory,
                            icon: CustomIconWidget(
                              iconName: 'refresh',
                              size: 18,
                              color: const Color(0xFF64748B),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Chat messages area
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: ConversationHistoryWidget(
                messages: _conversationHistory,
                onPlayAudio: _playAudio,
                onStopAudio: _stopAudio,
                scrollController: _scrollController,
              ),
            ),
          ),
          
          // Voice input area
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  offset: const Offset(0, -2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Voice waveform (compact) - remove this section
                    
                    // Voice control button - single purple mic
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Single purple mic button with wave animation when listening
                        GestureDetector(
                          onTap: _isListening ? _stopListening : _startListening,
                          child: Container(
                            width: 80,
                            height: 80,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Animated wave circles when listening
                                if (_isListening) ...[
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 1000),
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF8B5CF6).withOpacity(0.3),
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 1500),
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF8B5CF6).withOpacity(0.2),
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 2000),
                                    width: 120,
                                    height: 120,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF8B5CF6).withOpacity(0.1),
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                ],
                                
                                // Main mic button
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF9F7AEA), Color(0xFF8B5CF6)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF8B5CF6).withOpacity(0.4),
                                        offset: const Offset(0, 4),
                                        blurRadius: 12,
                                        spreadRadius: 0,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    _isListening 
                                      ? Icons.stop_rounded
                                      : _isProcessing
                                        ? Icons.hourglass_empty_rounded
                                        : Icons.mic_rounded,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    // Status text below button
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        _isListening 
                          ? 'Listening... Tap to stop' 
                          : _isProcessing 
                            ? 'Processing your request...' 
                            : 'Tap to speak',
                        style: TextStyle(
                          color: _isListening 
                            ? const Color(0xFF8B5CF6)
                            : const Color(0xFF64748B),
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    
                    // Hint text
                    if (!_isListening && !_isProcessing)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Ask about medications, drug interactions, or set reminders',
                          style: TextStyle(
                            color: const Color(0xFF64748B),
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomBar.voiceAssistant(
        onTap: (route) {
          HapticFeedback.lightImpact();
          Navigator.pushNamedAndRemoveUntil(
            context,
            route,
            (Route<dynamic> route) => false,
          );
        },
      ),
    );
  }
}