import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class VoiceControlWidget extends StatefulWidget {
  final bool isListening;
  final bool isProcessing;
  final Function() onStartListening;
  final Function() onStopListening;
  final Function() onClearHistory;
  final String selectedLanguage;

  const VoiceControlWidget({
    super.key,
    required this.isListening,
    required this.isProcessing,
    required this.onStartListening,
    required this.onStopListening,
    required this.onClearHistory,
    required this.selectedLanguage,
  });

  @override
  State<VoiceControlWidget> createState() => _VoiceControlWidgetState();
}

class _VoiceControlWidgetState extends State<VoiceControlWidget>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.15,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    if (widget.isListening) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(VoiceControlWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isListening && !oldWidget.isListening) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isListening && oldWidget.isListening) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90.w,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
      child: Column(
        children: [
          // Main voice button
          _buildMainVoiceButton(context),

          SizedBox(height: 3.h),

          // Status text
          _buildStatusText(context),

          SizedBox(height: 2.h),

          // Control buttons
          _buildControlButtons(context),

          SizedBox(height: 2.h),

          // Quick commands
          _buildQuickCommands(context),
        ],
      ),
    );
  }

  Widget _buildMainVoiceButton(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isListening ? _pulseAnimation.value : 1.0,
          child: GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              if (widget.isListening) {
                widget.onStopListening();
              } else {
                widget.onStartListening();
              }
            },
            child: Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                color: _getButtonColor(),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _getButtonColor().withValues(alpha: 0.3),
                    blurRadius: widget.isListening ? 20 : 10,
                    spreadRadius: widget.isListening ? 5 : 2,
                  ),
                ],
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: _getButtonIcon(),
                  size: 32,
                  color: AppTheme.lightTheme.colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusText(BuildContext context) {
    String statusText;
    Color statusColor;

    if (widget.isProcessing) {
      statusText = 'Processing your request...';
      statusColor = AppTheme.lightTheme.colorScheme.tertiary;
    } else if (widget.isListening) {
      statusText = 'Listening... Speak now';
      statusColor = AppTheme.lightTheme.colorScheme.primary;
    } else {
      statusText = 'Tap to start voice assistant';
      statusColor = AppTheme.lightTheme.colorScheme.onSurfaceVariant;
    }

    return Column(
      children: [
        Text(
          statusText,
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            color: statusColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          'Language: ${_getLanguageName(widget.selectedLanguage)}',
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildControlButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildControlButton(
          context,
          icon: 'delete_outline',
          label: 'Clear',
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onClearHistory();
          },
          isEnabled: !widget.isListening && !widget.isProcessing,
        ),
        _buildControlButton(
          context,
          icon: 'help_outline',
          label: 'Help',
          onTap: () {
            HapticFeedback.lightImpact();
            _showHelpDialog(context);
          },
          isEnabled: true,
        ),
        _buildControlButton(
          context,
          icon: 'settings',
          label: 'Settings',
          onTap: () {
            HapticFeedback.lightImpact();
            _showSettingsDialog(context);
          },
          isEnabled: !widget.isListening && !widget.isProcessing,
        ),
      ],
    );
  }

  Widget _buildControlButton(
    BuildContext context, {
    required String icon,
    required String label,
    required VoidCallback onTap,
    required bool isEnabled,
  }) {
    return Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: GestureDetector(
        onTap: isEnabled ? onTap : null,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomIconWidget(
                iconName: icon,
                size: 20,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
              SizedBox(height: 0.5.h),
              Text(
                label,
                style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickCommands(BuildContext context) {
    final commands = [
      'Check drug interactions',
      'Set medication reminder',
      'Find nearby pharmacy',
      'What is aspirin used for?',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Commands:',
          style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: 1.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: commands.map((command) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                command,
                style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Color _getButtonColor() {
    if (widget.isProcessing) {
      return AppTheme.lightTheme.colorScheme.tertiary;
    } else if (widget.isListening) {
      return AppTheme.lightTheme.colorScheme.primary;
    } else {
      return AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.8);
    }
  }

  String _getButtonIcon() {
    if (widget.isProcessing) {
      return 'hourglass_empty';
    } else if (widget.isListening) {
      return 'stop';
    } else {
      return 'mic';
    }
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

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Voice Assistant Help',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Voice Commands:',
                style: AppTheme.lightTheme.textTheme.titleMedium,
              ),
              SizedBox(height: 1.h),
              ...[
                '• "Check interaction between aspirin and warfarin"',
                '• "Set reminder for insulin at 8 AM"',
                '• "Find pharmacy near me"',
                '• "What is metformin used for?"',
                '• "Can I take ibuprofen with my blood pressure medicine?"',
              ].map((command) => Padding(
                    padding: EdgeInsets.only(bottom: 0.5.h),
                    child: Text(
                      command,
                      style: AppTheme.lightTheme.textTheme.bodySmall,
                    ),
                  )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Voice Settings',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CustomIconWidget(
                iconName: 'volume_up',
                size: 24,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
              title: Text('Voice Speed'),
              subtitle: Text('Normal'),
              trailing: CustomIconWidget(
                iconName: 'arrow_forward_ios',
                size: 16,
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'accessibility',
                size: 24,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
              title: Text('High Contrast'),
              trailing: Switch(
                value: false,
                onChanged: (value) {},
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
}
