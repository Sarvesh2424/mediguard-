import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class MedicationSearchBarWidget extends StatefulWidget {
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onVoiceSearch;
  final VoidCallback? onClear;
  final String hintText;
  final bool showVoiceButton;

  const MedicationSearchBarWidget({
    super.key,
    this.initialValue,
    this.onChanged,
    this.onVoiceSearch,
    this.onClear,
    this.hintText = 'Search medications...',
    this.showVoiceButton = true,
  });

  @override
  State<MedicationSearchBarWidget> createState() =>
      _MedicationSearchBarWidgetState();
}

class _MedicationSearchBarWidgetState extends State<MedicationSearchBarWidget> {
  late TextEditingController _controller;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colorScheme.outline.withValues(alpha: 0.3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _controller,
                onChanged: (value) {
                  widget.onChanged?.call(value);
                  setState(() {});
                },
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                ),
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(3.w),
                    child: CustomIconWidget(
                      iconName: 'search',
                      color: colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            _controller.clear();
                            widget.onChanged?.call('');
                            widget.onClear?.call();
                            setState(() {});
                          },
                          icon: CustomIconWidget(
                            iconName: 'clear',
                            color: colorScheme.onSurfaceVariant,
                            size: 20,
                          ),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 4.w,
                    vertical: 2.h,
                  ),
                ),
              ),
            ),
          ),

          // Voice Search Button
          if (widget.showVoiceButton) ...[
            SizedBox(width: 3.w),
            GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                _toggleVoiceSearch();
              },
              child: Container(
                width: 12.w,
                height: 12.w,
                decoration: BoxDecoration(
                  color:
                      _isListening ? colorScheme.primary : colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isListening
                        ? colorScheme.primary
                        : colorScheme.outline.withValues(alpha: 0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.shadow.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: _isListening
                      ? _buildListeningAnimation(context)
                      : CustomIconWidget(
                          iconName: 'mic',
                          color: colorScheme.primary,
                          size: 20,
                        ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildListeningAnimation(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.8, end: 1.2),
      duration: const Duration(milliseconds: 800),
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: CustomIconWidget(
            iconName: 'mic',
            color: Colors.white,
            size: 20,
          ),
        );
      },
      onEnd: () {
        if (_isListening) {
          setState(() {});
        }
      },
    );
  }

  void _toggleVoiceSearch() {
    setState(() {
      _isListening = !_isListening;
    });

    if (_isListening) {
      _startVoiceSearch();
    } else {
      _stopVoiceSearch();
    }
  }

  void _startVoiceSearch() {
    // Simulate voice search for 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _isListening) {
        setState(() {
          _isListening = false;
        });

        // Simulate voice search result
        const mockResults = [
          'Aspirin',
          'Metformin',
          'Lisinopril',
          'Atorvastatin',
          'Omeprazole',
        ];

        final randomResult = (mockResults..shuffle()).first;
        _controller.text = randomResult;
        widget.onChanged?.call(randomResult);

        // Show feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Voice search: "$randomResult"'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    widget.onVoiceSearch?.call();
  }

  void _stopVoiceSearch() {
    // Stop voice recognition
  }
}
