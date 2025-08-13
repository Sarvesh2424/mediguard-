import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

/// OCR detection overlay with bounding boxes and confidence indicators
class OcrDetectionWidget extends StatelessWidget {
  final List<Map<String, dynamic>> detectedTexts;
  final bool showBoundingBoxes;
  final double imageWidth;
  final double imageHeight;

  const OcrDetectionWidget({
    super.key,
    required this.detectedTexts,
    this.showBoundingBoxes = true,
    required this.imageWidth,
    required this.imageHeight,
  });

  @override
  Widget build(BuildContext context) {
    if (!showBoundingBoxes || detectedTexts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: detectedTexts.map((textData) {
        return _buildTextBoundingBox(textData);
      }).toList(),
    );
  }

  Widget _buildTextBoundingBox(Map<String, dynamic> textData) {
    final String text = textData['text'] as String? ?? '';
    final double confidence = textData['confidence'] as double? ?? 0.0;
    final Map<String, dynamic> bounds =
        textData['bounds'] as Map<String, dynamic>? ?? {};

    final double left = (bounds['left'] as double? ?? 0.0) * imageWidth;
    final double top = (bounds['top'] as double? ?? 0.0) * imageHeight;
    final double width = (bounds['width'] as double? ?? 0.0) * imageWidth;
    final double height = (bounds['height'] as double? ?? 0.0) * imageHeight;

    // Color coding based on confidence level
    Color borderColor;
    Color backgroundColor;

    if (confidence >= 0.8) {
      borderColor = AppTheme.successLight;
      backgroundColor = AppTheme.successLight.withValues(alpha: 0.1);
    } else if (confidence >= 0.6) {
      borderColor = AppTheme.warningLight;
      backgroundColor = AppTheme.warningLight.withValues(alpha: 0.1);
    } else {
      borderColor = AppTheme.errorLight;
      backgroundColor = AppTheme.errorLight.withValues(alpha: 0.1);
    }

    return Positioned(
      left: left,
      top: top,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          border: Border.all(
            color: borderColor,
            width: 2,
          ),
          color: backgroundColor,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Stack(
          children: [
            // Confidence indicator
            Positioned(
              top: -8,
              right: -8,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${(confidence * 100).toInt()}%',
                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontSize: 8.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            // Text preview (for debugging)
            if (text.isNotEmpty && text.length <= 20)
              Positioned(
                bottom: -20,
                left: 0,
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 1.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    text,
                    style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontSize: 8.sp,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// OCR processing status widget
class OcrProcessingStatusWidget extends StatefulWidget {
  final bool isProcessing;
  final String statusMessage;
  final double progress;

  const OcrProcessingStatusWidget({
    super.key,
    required this.isProcessing,
    required this.statusMessage,
    this.progress = 0.0,
  });

  @override
  State<OcrProcessingStatusWidget> createState() =>
      _OcrProcessingStatusWidgetState();
}

class _OcrProcessingStatusWidgetState extends State<OcrProcessingStatusWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (widget.isProcessing) {
      _animationController.forward();
    }
  }

  @override
  void didUpdateWidget(OcrProcessingStatusWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isProcessing && !oldWidget.isProcessing) {
      _animationController.forward();
    } else if (!widget.isProcessing && oldWidget.isProcessing) {
      _animationController.reverse();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isProcessing) {
      return const SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Container(
            margin: EdgeInsets.all(4.w),
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Processing icon
                Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: AppTheme.accentLight.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: SizedBox(
                      width: 6.w,
                      height: 6.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.accentLight,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 2.h),

                // Status message
                Text(
                  widget.statusMessage,
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 1.h),

                // Progress bar
                if (widget.progress > 0)
                  Container(
                    width: double.infinity,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: widget.progress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.accentLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
