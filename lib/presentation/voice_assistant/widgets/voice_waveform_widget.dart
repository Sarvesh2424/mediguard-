import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class VoiceWaveformWidget extends StatefulWidget {
  final bool isListening;
  final bool isProcessing;
  final double audioLevel;

  const VoiceWaveformWidget({
    super.key,
    required this.isListening,
    required this.isProcessing,
    this.audioLevel = 0.0,
  });

  @override
  State<VoiceWaveformWidget> createState() => _VoiceWaveformWidgetState();
}

class _VoiceWaveformWidgetState extends State<VoiceWaveformWidget>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _pulseController;
  late Animation<double> _waveAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _waveController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(
      parent: _waveController,
      curve: Curves.linear,
    ));

    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    if (widget.isListening) {
      _startAnimations();
    }
  }

  @override
  void didUpdateWidget(VoiceWaveformWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isListening && !oldWidget.isListening) {
      _startAnimations();
    } else if (!widget.isListening && oldWidget.isListening) {
      _stopAnimations();
    }
  }

  void _startAnimations() {
    _waveController.repeat();
    _pulseController.repeat(reverse: true);
  }

  void _stopAnimations() {
    _waveController.stop();
    _pulseController.stop();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80.w,
      height: 25.h,
      child: AnimatedBuilder(
        animation: Listenable.merge([_waveAnimation, _pulseAnimation]),
        builder: (context, child) {
          return CustomPaint(
            painter: WaveformPainter(
              wavePhase: _waveAnimation.value,
              pulseScale: _pulseAnimation.value,
              audioLevel: widget.audioLevel,
              isListening: widget.isListening,
              isProcessing: widget.isProcessing,
              primaryColor: AppTheme.lightTheme.colorScheme.primary,
              surfaceColor: AppTheme.lightTheme.colorScheme.surface,
            ),
            size: Size(80.w, 25.h),
          );
        },
      ),
    );
  }
}

class WaveformPainter extends CustomPainter {
  final double wavePhase;
  final double pulseScale;
  final double audioLevel;
  final bool isListening;
  final bool isProcessing;
  final Color primaryColor;
  final Color surfaceColor;

  WaveformPainter({
    required this.wavePhase,
    required this.pulseScale,
    required this.audioLevel,
    required this.isListening,
    required this.isProcessing,
    required this.primaryColor,
    required this.surfaceColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width * 0.15;

    // Draw background circle
    final backgroundPaint = Paint()
      ..color = surfaceColor.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, baseRadius * 1.5, backgroundPaint);

    if (isListening || isProcessing) {
      // Draw animated waveform bars
      _drawWaveformBars(canvas, center, size);

      // Draw pulsing center circle
      _drawPulsingCenter(canvas, center, baseRadius);
    } else {
      // Draw static microphone icon area
      _drawStaticCenter(canvas, center, baseRadius);
    }
  }

  void _drawWaveformBars(Canvas canvas, Offset center, Size size) {
    final paint = Paint()
      ..color = primaryColor.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final barCount = 24;
    final radius = size.width * 0.25;

    for (int i = 0; i < barCount; i++) {
      final angle = (i / barCount) * 2 * math.pi;
      final waveOffset = math.sin(wavePhase + angle * 3) * 0.5 + 0.5;
      final audioOffset = audioLevel * 0.3;
      final barHeight = (waveOffset + audioOffset) * 20 + 10;

      final startX = center.dx + math.cos(angle) * radius;
      final startY = center.dy + math.sin(angle) * radius;
      final endX = center.dx + math.cos(angle) * (radius + barHeight);
      final endY = center.dy + math.sin(angle) * (radius + barHeight);

      paint.strokeWidth = 3.0;
      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        paint,
      );
    }
  }

  void _drawPulsingCenter(Canvas canvas, Offset center, double baseRadius) {
    final centerPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;

    final pulseRadius = baseRadius * pulseScale;
    canvas.drawCircle(center, pulseRadius, centerPaint);

    // Draw inner circle
    final innerPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, pulseRadius * 0.6, innerPaint);
  }

  void _drawStaticCenter(Canvas canvas, Offset center, double baseRadius) {
    final centerPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, baseRadius, centerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
