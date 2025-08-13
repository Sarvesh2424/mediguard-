import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class MedicationSummaryWidget extends StatelessWidget {
  final List<Map<String, dynamic>> todayMedications;

  const MedicationSummaryWidget({
    super.key,
    required this.todayMedications,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomIconWidget(
                  iconName: 'medication',
                  color: theme.colorScheme.primary,
                  size: 5.w,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Medications',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${todayMedications.length} doses scheduled',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          todayMedications.isEmpty
              ? _buildEmptyState(context, theme)
              : _buildMedicationList(context, theme),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: 'check_circle_outline',
            color: theme.colorScheme.secondary,
            size: 12.w,
          ),
          SizedBox(height: 1.h),
          Text(
            'No medications scheduled for today',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationList(BuildContext context, ThemeData theme) {
    return Column(
      children: todayMedications.take(3).map((medication) {
        return Container(
          margin: EdgeInsets.only(bottom: 1.h),
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Container(
                width: 12.w,
                height: 12.w,
                decoration: BoxDecoration(
                  color: _getMedicationColor(
                      medication['type'] as String? ?? 'tablet'),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: _getMedicationIcon(
                        medication['type'] as String? ?? 'tablet'),
                    color: Colors.white,
                    size: 6.w,
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medication['name'] as String? ?? 'Unknown Medication',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      '${medication['dosage'] ?? 'Unknown dosage'} • ${medication['time'] ?? 'No time set'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.w),
                decoration: BoxDecoration(
                  color: _getStatusColor(
                      medication['status'] as String? ?? 'pending', theme),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getStatusText(medication['status'] as String? ?? 'pending'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Color _getMedicationColor(String type) {
    switch (type.toLowerCase()) {
      case 'tablet':
        return const Color(0xFF6C5CE7);
      case 'capsule':
        return const Color(0xFF00B894);
      case 'syrup':
        return const Color(0xFFFDCB6E);
      case 'injection':
        return const Color(0xFFE17055);
      default:
        return const Color(0xFF636E72);
    }
  }

  String _getMedicationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'tablet':
        return 'medication';
      case 'capsule':
        return 'medication';
      case 'syrup':
        return 'local_drink';
      case 'injection':
        return 'colorize';
      default:
        return 'medication';
    }
  }

  Color _getStatusColor(String status, ThemeData theme) {
    switch (status.toLowerCase()) {
      case 'taken':
        return theme.colorScheme.secondary;
      case 'pending':
        return theme.colorScheme.tertiary;
      case 'missed':
        return theme.colorScheme.error;
      default:
        return theme.colorScheme.outline;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'taken':
        return 'Taken';
      case 'pending':
        return 'Pending';
      case 'missed':
        return 'Missed';
      default:
        return 'Unknown';
    }
  }
}
