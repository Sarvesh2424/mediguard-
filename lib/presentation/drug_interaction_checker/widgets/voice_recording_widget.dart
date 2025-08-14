import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_icon_widget.dart';

class VoiceRecordingWidget extends StatefulWidget {
  final Function(File) onVoiceResult;

  const VoiceRecordingWidget({
    super.key,
    required this.onVoiceResult,
  });

  @override
  State<VoiceRecordingWidget> createState() => _VoiceRecordingWidgetState();
}

class _VoiceRecordingWidgetState extends State<VoiceRecordingWidget>
    with TickerProviderStateMixin {
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  bool _isProcessing = false;
  String _recordingPath = '';

  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _waveController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _waveController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<bool> _requestMicrophonePermission() async {
    if (kIsWeb) return true; // Browser handles permissions

    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<void> _startRecording() async {
    try {
      if (!await _requestMicrophonePermission()) {
        _showPermissionDeniedDialog();
        return;
      }

      if (await _audioRecorder.hasPermission()) {
        final Directory tempDir = await getTemporaryDirectory();
        final String fileExtension = kIsWeb ? '.wav' : '.aac';

        final String filePath = '${tempDir.path}/recording$fileExtension';

        setState(() {
          _isRecording = true;
        });

        _pulseController.repeat(reverse: true);
        _waveController.repeat();

        await _audioRecorder.start(
          kIsWeb
              ? const RecordConfig(encoder: AudioEncoder.wav)
              : const RecordConfig(encoder: AudioEncoder.aacLc),
          path: filePath,
        );

        HapticFeedback.lightImpact();
      }
    } catch (e) {
      setState(() {
        _isRecording = false;
      });
      _showErrorDialog('Failed to start recording');
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();

      setState(() {
        _isRecording = false;
        _isProcessing = true;
        _recordingPath = path ?? '';
      });

      _pulseController.stop();
      _waveController.stop();

      // Simulate voice processing with mock results
      await Future.delayed(const Duration(seconds: 2));

      // Mock voice recognition results
      final mockResults = [
        "Paracetamol 500mg",
        "Aspirin 75mg",
        "Metformin 500mg",
        "Amlodipine 5mg",
        "Omeprazole 20mg"
      ];

      final randomResult =
          mockResults[DateTime.now().millisecond % mockResults.length];

      setState(() {
        _isProcessing = false;
      });

      if (_recordingPath.isNotEmpty) {
        widget.onVoiceResult(File(_recordingPath));
      }
      Navigator.pop(context);

      HapticFeedback.mediumImpact();
    } catch (e) {
      setState(() {
        _isRecording = false;
        _isProcessing = false;
      });
      _showErrorDialog('Failed to process recording');
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Microphone Permission Required',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Please allow microphone access to use voice search for medications.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text('Settings'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Error',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Text(
          message,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 2.h),
            width: 10.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          SizedBox(height: 4.h),

          // Status text
          Text(
            _isProcessing
                ? 'Processing voice...'
                : _isRecording
                    ? 'Listening for medication names...'
                    : 'Voice Search',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 2.h),

          // Instructions
          if (!_isRecording && !_isProcessing)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Text(
                'Tap and hold to record medication names in English, Hindi, Tamil, Telugu, or Malayalam',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),

          SizedBox(height: 6.h),

          // Recording visualization
          SizedBox(
            height: 30.h,
            child: Center(
              child: _isProcessing
                  ? _buildProcessingIndicator()
                  : _buildRecordingButton(),
            ),
          ),

          SizedBox(height: 4.h),

          // Language support indicator
          if (!_isRecording && !_isProcessing)
            Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'language',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 16,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Supports: English • हिंदी • தமிழ் • తెలుగు • മലയാളം',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),

          SizedBox(height: 4.h),
        ],
      ),
    );
  }

  Widget _buildRecordingButton() {
    return GestureDetector(
      onTapDown: (_) => _startRecording(),
      onTapUp: (_) => _stopRecording(),
      onTapCancel: () => _stopRecording(),
      child: AnimatedBuilder(
        animation:
            _isRecording ? _pulseAnimation : const AlwaysStoppedAnimation(1.0),
        builder: (context, child) {
          return Transform.scale(
            scale: _pulseAnimation.value,
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isRecording
                    ? AppTheme.lightTheme.colorScheme.error
                    : AppTheme.lightTheme.colorScheme.primary,
                boxShadow: [
                  BoxShadow(
                    color: (_isRecording
                            ? AppTheme.lightTheme.colorScheme.error
                            : AppTheme.lightTheme.colorScheme.primary)
                        .withValues(alpha: 0.3),
                    blurRadius: 20,
                    spreadRadius: _isRecording ? 10 : 0,
                  ),
                ],
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: _isRecording ? 'stop' : 'mic',
                  color: AppTheme.lightTheme.colorScheme.onPrimary,
                  size: 48,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProcessingIndicator() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 20.w,
          height: 20.w,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(
              AppTheme.lightTheme.colorScheme.primary,
            ),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          'Analyzing speech...',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
