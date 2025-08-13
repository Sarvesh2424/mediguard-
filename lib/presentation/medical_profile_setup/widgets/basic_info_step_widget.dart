import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class BasicInfoStepWidget extends StatefulWidget {
  final Map<String, dynamic> data;
  final Function(Map<String, dynamic>) onDataChanged;

  const BasicInfoStepWidget({
    super.key,
    required this.data,
    required this.onDataChanged,
  });

  @override
  State<BasicInfoStepWidget> createState() => _BasicInfoStepWidgetState();
}

class _BasicInfoStepWidgetState extends State<BasicInfoStepWidget> {
  late TextEditingController _ageController;
  late TextEditingController _weightController;
  String _selectedGender = '';

  @override
  void initState() {
    super.initState();
    _ageController =
        TextEditingController(text: widget.data['age']?.toString() ?? '');
    _weightController =
        TextEditingController(text: widget.data['weight']?.toString() ?? '');
    _selectedGender = widget.data['gender'] ?? '';
  }

  @override
  void dispose() {
    _ageController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _updateData() {
    final updatedData = Map<String, dynamic>.from(widget.data);
    updatedData['age'] = int.tryParse(_ageController.text) ?? 0;
    updatedData['weight'] = double.tryParse(_weightController.text) ?? 0.0;
    updatedData['gender'] = _selectedGender;
    widget.onDataChanged(updatedData);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Basic Information',
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Help us provide personalized medication guidance',
            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 4.h),

          // Age Input
          _buildInputSection(
            title: 'Age',
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(2.w),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      style: AppTheme.lightTheme.textTheme.bodyLarge,
                      decoration: InputDecoration(
                        hintText: 'Enter your age',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 4.w, vertical: 2.h),
                      ),
                      onChanged: (value) => _updateData(),
                    ),
                  ),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            final currentAge =
                                int.tryParse(_ageController.text) ?? 0;
                            if (currentAge > 1) {
                              _ageController.text = (currentAge - 1).toString();
                              _updateData();
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.all(1.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(1.w),
                            ),
                            child: CustomIconWidget(
                              iconName: 'remove',
                              size: 4.w,
                              color: AppTheme.lightTheme.colorScheme.primary,
                            ),
                          ),
                        ),
                        SizedBox(width: 2.w),
                        GestureDetector(
                          onTap: () {
                            final currentAge =
                                int.tryParse(_ageController.text) ?? 0;
                            if (currentAge < 120) {
                              _ageController.text = (currentAge + 1).toString();
                              _updateData();
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.all(1.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(1.w),
                            ),
                            child: CustomIconWidget(
                              iconName: 'add',
                              size: 4.w,
                              color: AppTheme.lightTheme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 3.h),

          // Weight Input
          _buildInputSection(
            title: 'Weight (kg)',
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(2.w),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _weightController,
                      keyboardType:
                          TextInputType.numberWithOptions(decimal: true),
                      style: AppTheme.lightTheme.textTheme.bodyLarge,
                      decoration: InputDecoration(
                        hintText: 'Enter your weight',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 4.w, vertical: 2.h),
                      ),
                      onChanged: (value) => _updateData(),
                    ),
                  ),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            final currentWeight =
                                double.tryParse(_weightController.text) ?? 0.0;
                            if (currentWeight > 1.0) {
                              _weightController.text =
                                  (currentWeight - 0.5).toStringAsFixed(1);
                              _updateData();
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.all(1.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(1.w),
                            ),
                            child: CustomIconWidget(
                              iconName: 'remove',
                              size: 4.w,
                              color: AppTheme.lightTheme.colorScheme.primary,
                            ),
                          ),
                        ),
                        SizedBox(width: 2.w),
                        GestureDetector(
                          onTap: () {
                            final currentWeight =
                                double.tryParse(_weightController.text) ?? 0.0;
                            if (currentWeight < 300.0) {
                              _weightController.text =
                                  (currentWeight + 0.5).toStringAsFixed(1);
                              _updateData();
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.all(1.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(1.w),
                            ),
                            child: CustomIconWidget(
                              iconName: 'add',
                              size: 4.w,
                              color: AppTheme.lightTheme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 3.h),

          // Gender Selection
          _buildInputSection(
            title: 'Gender',
            child: Column(
              children: [
                _buildGenderOption('Male', 'male'),
                SizedBox(height: 2.h),
                _buildGenderOption('Female', 'female'),
                SizedBox(height: 2.h),
                _buildGenderOption('Other', 'other'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        child,
      ],
    );
  }

  Widget _buildGenderOption(String label, String value) {
    final isSelected = _selectedGender == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGender = value;
        });
        _updateData();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1)
              : AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(2.w),
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 5.w,
              height: 5.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.outline,
                  width: 2,
                ),
                color: isSelected
                    ? AppTheme.lightTheme.colorScheme.primary
                    : Colors.transparent,
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 2.w,
                        height: 2.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.lightTheme.colorScheme.onPrimary,
                        ),
                      ),
                    )
                  : null,
            ),
            SizedBox(width: 3.w),
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                color: isSelected
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
