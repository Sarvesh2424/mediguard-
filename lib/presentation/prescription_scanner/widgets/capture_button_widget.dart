import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Large accessible capture button with voice guidance
class CaptureButtonWidget extends StatefulWidget {
  final VoidCallback onCapture;
  final bool isProcessing;
  final bool isAutoCapture;

  const CaptureButtonWidget({
    super.key,
    required this.onCapture,
    this.isProcessing = false,
    this.isAutoCapture = false,
  });

  @override
  State<CaptureButtonWidget> createState() => _CaptureButtonWidgetState();
}

class _CaptureButtonWidgetState extends State<CaptureButtonWidget>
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
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (widget.isAutoCapture) {
      _animationController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(CaptureButtonWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAutoCapture && !oldWidget.isAutoCapture) {
      _animationController.repeat(reverse: true);
    } else if (!widget.isAutoCapture && oldWidget.isAutoCapture) {
      _animationController.stop();
      _animationController.reset();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        children: [
          // Voice guidance text
          if (widget.isAutoCapture)
            Container(
              margin: EdgeInsets.only(bottom: 2.h),
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: AppTheme.successLight.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.successLight.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: 'auto_awesome',
                    color: AppTheme.successLight,
                    size: 4.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Auto-capture enabled',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.successLight,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

          // Main capture button
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.scale(
                scale: widget.isAutoCapture ? _pulseAnimation.value : 1.0,
                child: GestureDetector(
                  onTapDown: (_) {
                    if (!widget.isProcessing) {
                      _animationController.forward();
                    }
                  },
                  onTapUp: (_) {
                    if (!widget.isProcessing) {
                      _animationController.reverse();
                      HapticFeedback.mediumImpact();
                      widget.onCapture();
                    }
                  },
                  onTapCancel: () {
                    if (!widget.isProcessing) {
                      _animationController.reverse();
                    }
                  },
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Container(
                      width: 20.w,
                      height: 20.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.isProcessing
                            ? AppTheme.textSecondaryLight
                            : AppTheme.accentLight,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentLight.withValues(alpha: 0.3),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer ring
                          Container(
                            width: 18.w,
                            height: 18.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),
                            ),
                          ),

                          // Inner circle or processing indicator
                          widget.isProcessing
                              ? SizedBox(
                                  width: 8.w,
                                  height: 8.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Container(
                                  width: 12.w,
                                  height: 12.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                  child: Center(
                                    child: CustomIconWidget(
                                      iconName: 'camera_alt',
                                      color: AppTheme.accentLight,
                                      size: 6.w,
                                    ),
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          SizedBox(height: 2.h),

          // Capture instruction
          Text(
            widget.isProcessing
                ? 'Processing...'
                : widget.isAutoCapture
                    ? 'Hold steady for auto-capture'
                    : 'Tap to capture prescription',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),

          // Additional controls
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Manual mode toggle
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    // Toggle auto-capture mode
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 1.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: widget.isAutoCapture
                            ? AppTheme.successLight
                            : Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: widget.isAutoCapture
                              ? 'auto_awesome'
                              : 'touch_app',
                          color: widget.isAutoCapture
                              ? AppTheme.successLight
                              : Colors.white,
                          size: 4.w,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          widget.isAutoCapture ? 'Auto' : 'Manual',
                          style:
                              AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                            color: widget.isAutoCapture
                                ? AppTheme.successLight
                                : Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Voice guidance toggle
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    // Toggle voice guidance
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 1.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: 'volume_up',
                          color: Colors.white,
                          size: 4.w,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          'Voice',
                          style:
                              AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
