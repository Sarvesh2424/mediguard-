import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class FloatingVoiceButtonWidget extends StatefulWidget {
  final VoidCallback onPressed;
  final bool isListening;

  const FloatingVoiceButtonWidget({
    super.key,
    required this.onPressed,
    this.isListening = false,
  });

  @override
  State<FloatingVoiceButtonWidget> createState() =>
      _FloatingVoiceButtonWidgetState();
}

class _FloatingVoiceButtonWidgetState extends State<FloatingVoiceButtonWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (widget.isListening) {
      _animationController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(FloatingVoiceButtonWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isListening != oldWidget.isListening) {
      if (widget.isListening) {
        _animationController.repeat(reverse: true);
      } else {
        _animationController.stop();
        _animationController.reset();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isListening ? _scaleAnimation.value : 1.0,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.3),
                  blurRadius:
                      widget.isListening ? 20 * _pulseAnimation.value : 8,
                  spreadRadius:
                      widget.isListening ? 5 * _pulseAnimation.value : 0,
                ),
              ],
            ),
            child: FloatingActionButton(
              onPressed: () {
                HapticFeedback.mediumImpact();
                widget.onPressed();
              },
              backgroundColor: widget.isListening
                  ? theme.colorScheme.error
                  : theme.colorScheme.primary,
              foregroundColor: Colors.white,
              elevation: 8,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: widget.isListening
                    ? CustomIconWidget(
                        key: const ValueKey('stop'),
                        iconName: 'stop',
                        color: Colors.white,
                        size: 7.w,
                      )
                    : CustomIconWidget(
                        key: const ValueKey('mic'),
                        iconName: 'mic',
                        color: Colors.white,
                        size: 7.w,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
