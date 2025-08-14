import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Camera overlay widget with prescription capture frame and guides
class CameraOverlayWidget extends StatelessWidget {
  final bool isFlashOn;
  final VoidCallback onFlashToggle;
  final VoidCallback onGalleryTap;
  final VoidCallback onCloseTap;
  final bool showGuides;

  const CameraOverlayWidget({
    super.key,
    required this.isFlashOn,
    required this.onFlashToggle,
    required this.onGalleryTap,
    required this.onCloseTap,
    this.showGuides = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Top controls bar
        Positioned(
          top: MediaQuery.of(context).padding.top + 2.h,
          left: 4.w,
          right: 4.w,
          child: _buildTopControls(context),
        ),

        // Prescription capture frame with corner guides - transparent overlay
        if (showGuides)
          Positioned(
            top: 20.h,
            left: 8.w,
            right: 8.w,
            child: _buildCaptureFrame(context),
          ),
      ],
    );
  }

  Widget _buildTopControls(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Close button
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                onCloseTap();
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: EdgeInsets.all(2.w),
                child: CustomIconWidget(
                  iconName: 'close',
                  color: Colors.white,
                  size: 6.w,
                ),
              ),
            ),
          ),

          // Title
          Text(
            'Scan Prescription',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),

          // Right controls
          Row(
            children: [
              // Flash toggle
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onFlashToggle();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: EdgeInsets.all(2.w),
                    child: CustomIconWidget(
                      iconName: isFlashOn ? 'flash_on' : 'flash_off',
                      color: isFlashOn ? AppTheme.warningLight : Colors.white,
                      size: 6.w,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              // Gallery access
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onGalleryTap();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: EdgeInsets.all(2.w),
                    child: CustomIconWidget(
                      iconName: 'photo_library',
                      color: Colors.white,
                      size: 6.w,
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

  Widget _buildCaptureFrame(BuildContext context) {
    return Container(
      height: 40.h,
      decoration: BoxDecoration(
        // Removed solid border, using only corner guides
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // Corner guides only - no full border
          ..._buildCornerGuides(),

          // Optional: Subtle center focus indicator (much smaller and transparent)
          Center(
            child: Container(
              width: 1.w,
              height: 1.w,
              decoration: BoxDecoration(
                color: AppTheme.accentLight.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(0.5.w),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCornerGuides() {
    final cornerSize = 8.w;
    final borderWidth = 3.0;
    final cornerLength = 6.w;

    return [
      // Top-left corner
      Positioned(
        top: 0,
        left: 0,
        child: Container(
          width: cornerSize,
          height: cornerSize,
          child: CustomPaint(
            painter: CornerGuidePainter(
              color: AppTheme.successLight,
              borderWidth: borderWidth,
              cornerLength: cornerLength,
              corner: Corner.topLeft,
            ),
          ),
        ),
      ),
      // Top-right corner
      Positioned(
        top: 0,
        right: 0,
        child: Container(
          width: cornerSize,
          height: cornerSize,
          child: CustomPaint(
            painter: CornerGuidePainter(
              color: AppTheme.successLight,
              borderWidth: borderWidth,
              cornerLength: cornerLength,
              corner: Corner.topRight,
            ),
          ),
        ),
      ),
      // Bottom-left corner
      Positioned(
        bottom: 0,
        left: 0,
        child: Container(
          width: cornerSize,
          height: cornerSize,
          child: CustomPaint(
            painter: CornerGuidePainter(
              color: AppTheme.successLight,
              borderWidth: borderWidth,
              cornerLength: cornerLength,
              corner: Corner.bottomLeft,
            ),
          ),
        ),
      ),
      // Bottom-right corner
      Positioned(
        bottom: 0,
        right: 0,
        child: Container(
          width: cornerSize,
          height: cornerSize,
          child: CustomPaint(
            painter: CornerGuidePainter(
              color: AppTheme.successLight,
              borderWidth: borderWidth,
              cornerLength: cornerLength,
              corner: Corner.bottomRight,
            ),
          ),
        ),
      ),
    ];
  }
}

/// Enum for corner positions
enum Corner { topLeft, topRight, bottomLeft, bottomRight }

/// Custom painter for corner guides only
class CornerGuidePainter extends CustomPainter {
  final Color color;
  final double borderWidth;
  final double cornerLength;
  final Corner corner;

  CornerGuidePainter({
    required this.color,
    required this.borderWidth,
    required this.cornerLength,
    required this.corner,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = borderWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    switch (corner) {
      case Corner.topLeft:
        // Horizontal line
        canvas.drawLine(
          Offset(0, borderWidth / 2),
          Offset(cornerLength, borderWidth / 2),
          paint,
        );
        // Vertical line
        canvas.drawLine(
          Offset(borderWidth / 2, 0),
          Offset(borderWidth / 2, cornerLength),
          paint,
        );
        break;
      case Corner.topRight:
        // Horizontal line
        canvas.drawLine(
          Offset(size.width - cornerLength, borderWidth / 2),
          Offset(size.width, borderWidth / 2),
          paint,
        );
        // Vertical line
        canvas.drawLine(
          Offset(size.width - borderWidth / 2, 0),
          Offset(size.width - borderWidth / 2, cornerLength),
          paint,
        );
        break;
      case Corner.bottomLeft:
        // Horizontal line
        canvas.drawLine(
          Offset(0, size.height - borderWidth / 2),
          Offset(cornerLength, size.height - borderWidth / 2),
          paint,
        );
        // Vertical line
        canvas.drawLine(
          Offset(borderWidth / 2, size.height - cornerLength),
          Offset(borderWidth / 2, size.height),
          paint,
        );
        break;
      case Corner.bottomRight:
        // Horizontal line
        canvas.drawLine(
          Offset(size.width - cornerLength, size.height - borderWidth / 2),
          Offset(size.width, size.height - borderWidth / 2),
          paint,
        );
        // Vertical line
        canvas.drawLine(
          Offset(size.width - borderWidth / 2, size.height - cornerLength),
          Offset(size.width - borderWidth / 2, size.height),
          paint,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
