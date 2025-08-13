import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_icon_widget.dart';

class AlternativesBottomSheet extends StatelessWidget {
  final List<String> problematicMedications;
  final Function(String, String) onReplaceWithAlternative;

  const AlternativesBottomSheet({
    super.key,
    required this.problematicMedications,
    required this.onReplaceWithAlternative,
  });

  // Mock alternatives database
  final Map<String, List<Map<String, dynamic>>> _alternativesDatabase = const {
    "Aspirin": [
      {
        "name": "Ibuprofen",
        "reason": "Similar pain relief with lower bleeding risk",
        "price": "₹45",
        "availability": "Widely available",
        "safety": "Safer for stomach"
      },
      {
        "name": "Paracetamol",
        "reason": "Pain relief without blood thinning effects",
        "price": "₹25",
        "availability": "Widely available",
        "safety": "Minimal interactions"
      },
    ],
    "Warfarin": [
      {
        "name": "Rivaroxaban",
        "reason": "Newer anticoagulant with fewer interactions",
        "price": "₹180",
        "availability": "Prescription required",
        "safety": "Less monitoring needed"
      },
      {
        "name": "Dabigatran",
        "reason": "Direct thrombin inhibitor with predictable effects",
        "price": "₹220",
        "availability": "Prescription required",
        "safety": "Reversible effects"
      },
    ],
    "Atorvastatin": [
      {
        "name": "Rosuvastatin",
        "reason": "Similar efficacy with fewer drug interactions",
        "price": "₹95",
        "availability": "Widely available",
        "safety": "Better interaction profile"
      },
      {
        "name": "Pravastatin",
        "reason": "Water-soluble statin with minimal interactions",
        "price": "₹85",
        "availability": "Widely available",
        "safety": "Lowest interaction risk"
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 2.h),
            width: 10.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'swap_horiz',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 24,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Text(
                    'Alternative Medications',
                    style: GoogleFonts.inter(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),

          // Warning message
          Container(
            margin: EdgeInsets.symmetric(horizontal: 4.w),
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'warning',
                  color: AppTheme.lightTheme.colorScheme.error,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    'Consult your doctor before switching medications',
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.lightTheme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 2.h),

          // Alternatives list
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              itemCount: problematicMedications.length,
              itemBuilder: (context, index) {
                final medication = problematicMedications[index];
                final alternatives = _alternativesDatabase[medication] ?? [];

                return _buildMedicationAlternatives(
                    context, medication, alternatives);
              },
            ),
          ),

          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildMedicationAlternatives(
    BuildContext context,
    String medication,
    List<Map<String, dynamic>> alternatives,
  ) {
    if (alternatives.isEmpty) {
      return Container(
        margin: EdgeInsets.only(bottom: 2.h),
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              medication,
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'No alternatives available in database',
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'medication',
                  color: AppTheme.lightTheme.colorScheme.error,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    'Alternatives for $medication',
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            itemCount: alternatives.length,
            separatorBuilder: (context, index) => Divider(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.2),
            ),
            itemBuilder: (context, index) {
              final alternative = alternatives[index];
              return _buildAlternativeCard(context, medication, alternative);
            },
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildAlternativeCard(
    BuildContext context,
    String originalMedication,
    Map<String, dynamic> alternative,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alternative["name"] as String,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTheme.colorScheme.primary,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  alternative["reason"] as String,
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 1.h),
                Row(
                  children: [
                    _buildInfoChip(
                      alternative["price"] as String,
                      Icons.currency_rupee,
                      AppTheme.lightTheme.colorScheme.secondary,
                    ),
                    SizedBox(width: 2.w),
                    _buildInfoChip(
                      alternative["safety"] as String,
                      Icons.security,
                      AppTheme.lightTheme.colorScheme.tertiary,
                    ),
                  ],
                ),
                SizedBox(height: 0.5.h),
                Text(
                  alternative["availability"] as String,
                  style: GoogleFonts.inter(
                    fontSize: 10.sp,
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 3.w),
          ElevatedButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              onReplaceWithAlternative(
                  originalMedication, alternative["name"] as String);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.primary,
              foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Replace',
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String text, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: color,
          ),
          SizedBox(width: 1.w),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 10.sp,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}