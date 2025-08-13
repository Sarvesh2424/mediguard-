import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class AddMedicationModalWidget extends StatefulWidget {
  final Function(Map<String, dynamic>)? onMedicationAdded;

  const AddMedicationModalWidget({
    super.key,
    this.onMedicationAdded,
  });

  @override
  State<AddMedicationModalWidget> createState() =>
      _AddMedicationModalWidgetState();
}

class _AddMedicationModalWidgetState extends State<AddMedicationModalWidget> {
  int _selectedOptionIndex = 0;
  bool _isProcessing = false;

  final List<Map<String, dynamic>> _addOptions = [
    {
      'title': 'Manual Entry',
      'subtitle': 'Type medication details',
      'icon': 'edit',
      'color': const Color(0xFF6C5CE7),
    },
    {
      'title': 'Voice Input',
      'subtitle': 'Speak medication name',
      'icon': 'mic',
      'color': const Color(0xFF00B894),
    },
    {
      'title': 'Camera Scan',
      'subtitle': 'Scan pill or bottle',
      'icon': 'camera_alt',
      'color': const Color(0xFFFDCB6E),
    },
    {
      'title': 'Import Prescription',
      'subtitle': 'From prescription image',
      'icon': 'description',
      'color': const Color(0xFFE17055),
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 10.w,
            height: 0.5.h,
            margin: EdgeInsets.only(top: 2.h),
            decoration: BoxDecoration(
              color: colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Add Medication',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: colorScheme.onSurfaceVariant,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),

          // Options
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Column(
              children: _addOptions.asMap().entries.map((entry) {
                final index = entry.key;
                final option = entry.value;
                return _buildOptionTile(context, option, index);
              }).toList(),
            ),
          ),

          // Action Buttons
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _handleContinue,
                    child: _isProcessing
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                colorScheme.onPrimary,
                              ),
                            ),
                          )
                        : const Text('Continue'),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
        ],
      ),
    );
  }

  Widget _buildOptionTile(
      BuildContext context, Map<String, dynamic> option, int index) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = _selectedOptionIndex == index;
    final optionColor = option['color'] as Color;

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() {
              _selectedOptionIndex = index;
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: isSelected
                  ? optionColor.withValues(alpha: 0.1)
                  : colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? optionColor
                    : colorScheme.outline.withValues(alpha: 0.2),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? optionColor
                        : optionColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: CustomIconWidget(
                      iconName: option['icon'],
                      color: isSelected ? Colors.white : optionColor,
                      size: 24,
                    ),
                  ),
                ),

                SizedBox(width: 4.w),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option['title'],
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        option['subtitle'],
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                // Selection Indicator
                if (isSelected)
                  CustomIconWidget(
                    iconName: 'check_circle',
                    color: optionColor,
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleContinue() {
    setState(() {
      _isProcessing = true;
    });

    final selectedOption = _addOptions[_selectedOptionIndex];

    // Simulate processing time
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });

        // Create mock medication based on selected option
        final mockMedication = _createMockMedication(selectedOption['title']);

        Navigator.pop(context);
        widget.onMedicationAdded?.call(mockMedication);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Medication added via ${selectedOption['title']}'),
            backgroundColor: selectedOption['color'] as Color,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  Map<String, dynamic> _createMockMedication(String method) {
    final mockMedications = [
      {
        'id': DateTime.now().millisecondsSinceEpoch,
        'name': 'Paracetamol',
        'dosage': '500mg',
        'frequency': 'Twice daily',
        'remainingQuantity': 30,
        'status': 'adequate',
        'nextDose': '2:00 PM',
        'prescribedBy': 'Dr. Sharma',
        'startDate': '2025-08-10',
        'hasAllergy': false,
        'imageUrl':
            'https://images.pexels.com/photos/3683074/pexels-photo-3683074.jpeg',
      },
      {
        'id': DateTime.now().millisecondsSinceEpoch + 1,
        'name': 'Vitamin D3',
        'dosage': '1000 IU',
        'frequency': 'Once daily',
        'remainingQuantity': 15,
        'status': 'running_low',
        'nextDose': '8:00 AM',
        'prescribedBy': 'Dr. Patel',
        'startDate': '2025-08-05',
        'hasAllergy': false,
        'imageUrl':
            'https://images.pexels.com/photos/3683074/pexels-photo-3683074.jpeg',
      },
      {
        'id': DateTime.now().millisecondsSinceEpoch + 2,
        'name': 'Metformin',
        'dosage': '850mg',
        'frequency': 'Three times daily',
        'remainingQuantity': 45,
        'status': 'adequate',
        'nextDose': '6:00 PM',
        'prescribedBy': 'Dr. Kumar',
        'startDate': '2025-08-01',
        'hasAllergy': false,
        'imageUrl':
            'https://images.pexels.com/photos/3683074/pexels-photo-3683074.jpeg',
      },
    ];

    return (mockMedications..shuffle()).first;
  }
}
