import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_icon_widget.dart';

enum InteractionSeverity { safe, caution, dangerous }

class InteractionResult {
  final String drug1;
  final String drug2;
  final InteractionSeverity severity;
  final String description;
  final String recommendation;
  final List<String> symptoms;

  InteractionResult({
    required this.drug1,
    required this.drug2,
    required this.severity,
    required this.description,
    required this.recommendation,
    required this.symptoms,
  });
}

class InteractionResultsWidget extends StatelessWidget {
  final List<String> medications;
  final Function(List<String>) onShowAlternatives;
  final VoidCallback onSpeakResults;

  const InteractionResultsWidget({
    super.key,
    required this.medications,
    required this.onShowAlternatives,
    required this.onSpeakResults,
  });

  List<InteractionResult> get _interactionResults {
    List<InteractionResult> results = [];

    // Mock interaction analysis
    final Map<String, Map<String, InteractionResult>> interactions = {
      "Aspirin": {
        "Warfarin": InteractionResult(
          drug1: "Aspirin",
          drug2: "Warfarin",
          severity: InteractionSeverity.dangerous,
          description:
              "Increased risk of bleeding due to combined anticoagulant effects",
          recommendation:
              "Avoid combination. Consult doctor immediately if both are prescribed.",
          symptoms: [
            "Unusual bleeding",
            "Easy bruising",
            "Blood in urine/stool"
          ],
        ),
        "Metformin": InteractionResult(
          drug1: "Aspirin",
          drug2: "Metformin",
          severity: InteractionSeverity.caution,
          description: "May enhance hypoglycemic effect of metformin",
          recommendation: "Monitor blood sugar levels closely",
          symptoms: ["Dizziness", "Sweating", "Confusion"],
        ),
      },
      "Warfarin": {
        "Aspirin": InteractionResult(
          drug1: "Warfarin",
          drug2: "Aspirin",
          severity: InteractionSeverity.dangerous,
          description:
              "Increased risk of bleeding due to combined anticoagulant effects",
          recommendation:
              "Avoid combination. Consult doctor immediately if both are prescribed.",
          symptoms: [
            "Unusual bleeding",
            "Easy bruising",
            "Blood in urine/stool"
          ],
        ),
        "Omeprazole": InteractionResult(
          drug1: "Warfarin",
          drug2: "Omeprazole",
          severity: InteractionSeverity.caution,
          description: "May increase warfarin levels and bleeding risk",
          recommendation: "Monitor INR levels more frequently",
          symptoms: ["Prolonged bleeding", "Nosebleeds"],
        ),
      },
      "Amlodipine": {
        "Atorvastatin": InteractionResult(
          drug1: "Amlodipine",
          drug2: "Atorvastatin",
          severity: InteractionSeverity.caution,
          description:
              "May increase atorvastatin levels leading to muscle problems",
          recommendation: "Use lower statin dose and monitor for muscle pain",
          symptoms: ["Muscle pain", "Weakness", "Dark urine"],
        ),
      },
    };

    for (int i = 0; i < medications.length; i++) {
      for (int j = i + 1; j < medications.length; j++) {
        final med1 = medications[i];
        final med2 = medications[j];

        if (interactions[med1]?.containsKey(med2) == true) {
          results.add(interactions[med1]![med2]!);
        } else if (interactions[med2]?.containsKey(med1) == true) {
          results.add(interactions[med2]![med1]!);
        } else {
          // Default safe interaction
          results.add(InteractionResult(
            drug1: med1,
            drug2: med2,
            severity: InteractionSeverity.safe,
            description: "No known significant interactions",
            recommendation: "Safe to use together as prescribed",
            symptoms: [],
          ));
        }
      }
    }

    return results;
  }

  Color _getSeverityColor(InteractionSeverity severity) {
    switch (severity) {
      case InteractionSeverity.safe:
        return AppTheme.lightTheme.colorScheme.secondary;
      case InteractionSeverity.caution:
        return AppTheme.lightTheme.colorScheme.tertiary;
      case InteractionSeverity.dangerous:
        return AppTheme.lightTheme.colorScheme.error;
    }
  }

  IconData _getSeverityIcon(InteractionSeverity severity) {
    switch (severity) {
      case InteractionSeverity.safe:
        return Icons.check_circle;
      case InteractionSeverity.caution:
        return Icons.warning;
      case InteractionSeverity.dangerous:
        return Icons.dangerous;
    }
  }

  String _getSeverityText(InteractionSeverity severity) {
    switch (severity) {
      case InteractionSeverity.safe:
        return "Safe";
      case InteractionSeverity.caution:
        return "Caution";
      case InteractionSeverity.dangerous:
        return "Dangerous";
    }
  }

  @override
  Widget build(BuildContext context) {
    if (medications.length < 2) {
      return Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          children: [
            CustomIconWidget(
              iconName: 'info_outline',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 48,
            ),
            SizedBox(height: 2.h),
            Text(
              'Add at least 2 medications',
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Drug interaction analysis requires multiple medications',
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final results = _interactionResults;
    final dangerousInteractions = results
        .where((r) => r.severity == InteractionSeverity.dangerous)
        .toList();

    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with action buttons
          Row(
            children: [
              Expanded(
                child: Text(
                  'Interaction Analysis',
                  style: GoogleFonts.inter(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onSpeakResults();
                },
                icon: CustomIconWidget(
                  iconName: 'volume_up',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 24,
                ),
                tooltip: 'Read results aloud',
              ),
              IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  _shareResults(context, results);
                },
                icon: CustomIconWidget(
                  iconName: 'share',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 24,
                ),
                tooltip: 'Share results',
              ),
            ],
          );

          SizedBox(height: 2.h);

          // Summary card
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: dangerousInteractions.isNotEmpty
                  ? AppTheme.lightTheme.colorScheme.errorContainer
                  : AppTheme.lightTheme.colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: dangerousInteractions.isNotEmpty
                      ? 'warning'
                      : 'check_circle',
                  color: dangerousInteractions.isNotEmpty
                      ? AppTheme.lightTheme.colorScheme.error
                      : AppTheme.lightTheme.colorScheme.secondary,
                  size: 32,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dangerousInteractions.isNotEmpty
                            ? 'Dangerous Interactions Found'
                            : 'No Dangerous Interactions',
                        style: GoogleFonts.inter(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: dangerousInteractions.isNotEmpty
                              ? AppTheme.lightTheme.colorScheme.error
                              : AppTheme.lightTheme.colorScheme.secondary,
                        ),
                      ),
                      Text(
                        '${results.length} interaction${results.length != 1 ? 's' : ''} analyzed',
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );

          SizedBox(height: 2.h);

          // Show alternatives button if dangerous interactions exist
          if (dangerousInteractions.isNotEmpty) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  final problematicMeds = dangerousInteractions
                      .expand((interaction) =>
                          [interaction.drug1, interaction.drug2])
                      .toSet()
                      .toList();
                  onShowAlternatives(problematicMeds);
                },
                icon: CustomIconWidget(
                  iconName: 'swap_horiz',
                  color: AppTheme.lightTheme.colorScheme.onPrimary,
                  size: 20,
                ),
                label: Text(
                  'View Alternative Medications',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                  foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                ),
              ),
            ),
            SizedBox(height: 2.h),
          ];

          // Results list
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: results.length,
            separatorBuilder: (context, index) => SizedBox(height: 1.h),
            itemBuilder: (context, index) =>
                _buildInteractionCard(results[index]),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractionCard(InteractionResult result) {
    final severityColor = _getSeverityColor(result.severity);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: severityColor.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: ExpansionTile(
        tilePadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        childrenPadding: EdgeInsets.all(4.w),
        leading: CustomIconWidget(
          iconName: _getSeverityIcon(result.severity).codePoint.toString(),
          color: severityColor,
          size: 24,
        ),
        title: Text(
          '${result.drug1} + ${result.drug2}',
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        subtitle: Container(
          margin: EdgeInsets.only(top: 0.5.h),
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
          decoration: BoxDecoration(
            color: severityColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _getSeverityText(result.severity),
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: severityColor,
            ),
          ),
        ),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Description',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                result.description,
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                'Recommendation',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                result.recommendation,
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (result.symptoms.isNotEmpty) ...[
                SizedBox(height: 1.h),
                Text(
                  'Watch for symptoms',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Wrap(
                  spacing: 1.w,
                  runSpacing: 0.5.h,
                  children: result.symptoms
                      .map((symptom) => Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 2.w, vertical: 0.5.h),
                            decoration: BoxDecoration(
                              color: AppTheme
                                  .lightTheme.colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              symptom,
                              style: GoogleFonts.inter(
                                fontSize: 10.sp,
                                color: AppTheme
                                    .lightTheme.colorScheme.onErrorContainer,
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _shareResults(BuildContext context, List<InteractionResult> results) {
    final StringBuffer report = StringBuffer();
    report.writeln('MediGuard Drug Interaction Report');
    report.writeln('Generated on: ${DateTime.now().toString().split('.')[0]}');
    report.writeln('');
    report.writeln('Medications analyzed: ${medications.join(', ')}');
    report.writeln('');

    for (final result in results) {
      report.writeln(
          '${result.drug1} + ${result.drug2}: ${_getSeverityText(result.severity)}');
      report.writeln('Description: ${result.description}');
      report.writeln('Recommendation: ${result.recommendation}');
      if (result.symptoms.isNotEmpty) {
        report.writeln('Symptoms to watch: ${result.symptoms.join(', ')}');
      }
      report.writeln('');
    }

    // In a real app, this would use the share plugin
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Report generated successfully'),
        action: SnackBarAction(
          label: 'Copy',
          onPressed: () {
            Clipboard.setData(ClipboardData(text: report.toString()));
          },
        ),
      ),
    );
  }
}