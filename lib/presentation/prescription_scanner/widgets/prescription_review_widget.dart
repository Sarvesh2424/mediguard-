import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Post-capture review screen for extracted medications
class PrescriptionReviewWidget extends StatefulWidget {
  final List<Map<String, dynamic>> extractedMedications;
  final VoidCallback onSave;
  final VoidCallback onRetake;
  final VoidCallback onAddToMedicationList;
  final Function(List<Map<String, dynamic>>) onMedicationsUpdated;

  const PrescriptionReviewWidget({
    super.key,
    required this.extractedMedications,
    required this.onSave,
    required this.onRetake,
    required this.onAddToMedicationList,
    required this.onMedicationsUpdated,
  });

  @override
  State<PrescriptionReviewWidget> createState() =>
      _PrescriptionReviewWidgetState();
}

class _PrescriptionReviewWidgetState extends State<PrescriptionReviewWidget> {
  late List<Map<String, dynamic>> _medications;
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _medications = List.from(widget.extractedMedications);
    _analyzeInteractions();
  }

  Future<void> _analyzeInteractions() async {
    setState(() => _isAnalyzing = true);

    // Simulate drug interaction analysis
    await Future.delayed(const Duration(seconds: 2));

    // Mock interaction analysis results
    for (int i = 0; i < _medications.length; i++) {
      _medications[i]['hasInteraction'] = i % 3 == 0; // Mock some interactions
      _medications[i]['allergyWarning'] =
          i % 4 == 0; // Mock some allergy warnings
      _medications[i]['verificationStatus'] =
          i % 2 == 0 ? 'verified' : 'needs_review';
    }

    setState(() => _isAnalyzing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child:
                _isAnalyzing ? _buildAnalyzingView() : _buildMedicationsList(),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 12.w,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 2.h),

          // Title and count
          Row(
            children: [
              CustomIconWidget(
                iconName: 'medication',
                color: AppTheme.accentLight,
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Extracted Medications',
                      style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${_medications.length} medications detected',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              // Retake button
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    widget.onRetake();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: EdgeInsets.all(2.w),
                    child: CustomIconWidget(
                      iconName: 'camera_alt',
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 5.w,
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

  Widget _buildAnalyzingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 20.w,
            height: 20.w,
            decoration: BoxDecoration(
              color: AppTheme.accentLight.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SizedBox(
                width: 10.w,
                height: 10.w,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.accentLight,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            'Analyzing Drug Interactions',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Checking against your medical profile and known allergies',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationsList() {
    return ListView.separated(
      padding: EdgeInsets.all(4.w),
      itemCount: _medications.length,
      separatorBuilder: (context, index) => SizedBox(height: 2.h),
      itemBuilder: (context, index) {
        return _buildMedicationCard(_medications[index], index);
      },
    );
  }

  Widget _buildMedicationCard(Map<String, dynamic> medication, int index) {
    final String name = medication['name'] as String? ?? 'Unknown Medication';
    final String dosage = medication['dosage'] as String? ?? '';
    final String frequency = medication['frequency'] as String? ?? '';
    final bool hasInteraction = medication['hasInteraction'] as bool? ?? false;
    final bool allergyWarning = medication['allergyWarning'] as bool? ?? false;
    final String verificationStatus =
        medication['verificationStatus'] as String? ?? 'needs_review';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: hasInteraction || allergyWarning
              ? AppTheme.errorLight.withValues(alpha: 0.3)
              : AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with medication name and status
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style:
                            AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (dosage.isNotEmpty || frequency.isNotEmpty)
                        Text(
                          [dosage, frequency]
                              .where((s) => s.isNotEmpty)
                              .join(' • '),
                          style: AppTheme.lightTheme.textTheme.bodyMedium
                              ?.copyWith(
                            color: AppTheme
                                .lightTheme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),

                // Verification status
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color: verificationStatus == 'verified'
                        ? AppTheme.successLight.withValues(alpha: 0.1)
                        : AppTheme.warningLight.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomIconWidget(
                        iconName: verificationStatus == 'verified'
                            ? 'verified'
                            : 'pending',
                        color: verificationStatus == 'verified'
                            ? AppTheme.successLight
                            : AppTheme.warningLight,
                        size: 3.w,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        verificationStatus == 'verified'
                            ? 'Verified'
                            : 'Review',
                        style:
                            AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                          color: verificationStatus == 'verified'
                              ? AppTheme.successLight
                              : AppTheme.warningLight,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Warnings
            if (hasInteraction || allergyWarning) ...[
              SizedBox(height: 2.h),
              if (allergyWarning)
                _buildWarningChip(
                  'Allergy Warning',
                  'May cause allergic reaction',
                  AppTheme.errorLight,
                  'warning',
                ),
              if (hasInteraction)
                _buildWarningChip(
                  'Drug Interaction',
                  'May interact with existing medications',
                  AppTheme.warningLight,
                  'error_outline',
                ),
            ],

            // Edit controls
            SizedBox(height: 2.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      _editMedication(index);
                    },
                    icon: CustomIconWidget(
                      iconName: 'edit',
                      color: AppTheme.accentLight,
                      size: 4.w,
                    ),
                    label: Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 1.h),
                    ),
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      _removeMedication(index);
                    },
                    icon: CustomIconWidget(
                      iconName: 'delete_outline',
                      color: AppTheme.errorLight,
                      size: 4.w,
                    ),
                    label: Text('Remove'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.errorLight,
                      side: BorderSide(color: AppTheme.errorLight),
                      padding: EdgeInsets.symmetric(vertical: 1.h),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningChip(
      String title, String description, Color color, String iconName) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: color,
            size: 4.w,
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  description,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Primary actions
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      widget.onAddToMedicationList();
                    },
                    icon: CustomIconWidget(
                      iconName: 'add',
                      color: Colors.white,
                      size: 4.w,
                    ),
                    label: Text('Add to My Medications'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 2.h),

            // Secondary actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      widget.onSave();
                    },
                    icon: CustomIconWidget(
                      iconName: 'save',
                      color: AppTheme.accentLight,
                      size: 4.w,
                    ),
                    label: Text('Save Prescription'),
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      _shareWithProvider();
                    },
                    icon: CustomIconWidget(
                      iconName: 'share',
                      color: AppTheme.accentLight,
                      size: 4.w,
                    ),
                    label: Text('Share'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _editMedication(int index) {
    // Show edit dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Medication'),
        content: Text('Edit functionality would be implemented here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  void _removeMedication(int index) {
    setState(() {
      _medications.removeAt(index);
    });
    widget.onMedicationsUpdated(_medications);
  }

  void _shareWithProvider() {
    // Implement sharing functionality
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Share Prescription',
              style: AppTheme.lightTheme.textTheme.titleMedium,
            ),
            SizedBox(height: 2.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'email',
                color: AppTheme.accentLight,
                size: 6.w,
              ),
              title: Text('Email to Doctor'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'message',
                color: AppTheme.accentLight,
                size: 6.w,
              ),
              title: Text('Send via Message'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
