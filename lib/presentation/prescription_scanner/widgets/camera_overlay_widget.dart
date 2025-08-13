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
        // Dark overlay with prescription frame cutout
        Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.black.withValues(alpha: 0.6),
          child: CustomPaint(
            painter: _PrescriptionFramePainter(),
          ),
        ),

        // Top controls bar
        Positioned(
          top: 8.h,
          left: 4.w,
          right: 4.w,
          child: _buildTopControls(context),
        ),

        // Prescription capture frame with corner guides
        if (showGuides)
          Positioned(
            top: 20.h,
            left: 8.w,
            right: 8.w,
            child: _buildCaptureFrame(context),
          ),

        // Instructions text
        Positioned(
          bottom: 25.h,
          left: 4.w,
          right: 4.w,
          child: _buildInstructions(context),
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
        border: Border.all(
          color: AppTheme.accentLight,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // Corner guides
          ..._buildCornerGuides(),

          // Center focus indicator
          Center(
            child: Container(
              width: 8.w,
              height: 8.w,
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppTheme.accentLight,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(4.w),
              ),
              child: Center(
                child: Container(
                  width: 2.w,
                  height: 2.w,
                  decoration: BoxDecoration(
                    color: AppTheme.accentLight,
                    borderRadius: BorderRadius.circular(1.w),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCornerGuides() {
    return [
      // Top-left corner
      Positioned(
        top: -1,
        left: -1,
        child: Container(
          width: 6.w,
          height: 6.w,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppTheme.successLight, width: 4),
              left: BorderSide(color: AppTheme.successLight, width: 4),
            ),
          ),
        ),
      ),
      // Top-right corner
      Positioned(
        top: -1,
        right: -1,
        child: Container(
          width: 6.w,
          height: 6.w,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppTheme.successLight, width: 4),
              right: BorderSide(color: AppTheme.successLight, width: 4),
            ),
          ),
        ),
      ),
      // Bottom-left corner
      Positioned(
        bottom: -1,
        left: -1,
        child: Container(
          width: 6.w,
          height: 6.w,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppTheme.successLight, width: 4),
              left: BorderSide(color: AppTheme.successLight, width: 4),
            ),
          ),
        ),
      ),
      // Bottom-right corner
      Positioned(
        bottom: -1,
        right: -1,
        child: Container(
          width: 6.w,
          height: 6.w,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppTheme.successLight, width: 4),
              right: BorderSide(color: AppTheme.successLight, width: 4),
            ),
          ),
        ),
      ),
    ];
  }

  Widget _buildInstructions(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: 'camera_alt',
            color: AppTheme.accentLight,
            size: 8.w,
          ),
          SizedBox(height: 1.h),
          Text(
            'Position prescription within the frame',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 0.5.h),
          Text(
            'Ensure good lighting and clear text visibility',
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Custom painter for prescription frame cutout
class _PrescriptionFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.transparent
      ..blendMode = BlendMode.clear;

    final frameRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.4),
      width: size.width * 0.84,
      height: size.height * 0.4,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(frameRect, const Radius.circular(12)),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
