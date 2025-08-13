import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class KnowledgeLevelStepWidget extends StatefulWidget {
  final Map<String, dynamic> data;
  final Function(Map<String, dynamic>) onDataChanged;

  const KnowledgeLevelStepWidget({
    super.key,
    required this.data,
    required this.onDataChanged,
  });

  @override
  State<KnowledgeLevelStepWidget> createState() =>
      _KnowledgeLevelStepWidgetState();
}

class _KnowledgeLevelStepWidgetState extends State<KnowledgeLevelStepWidget> {
  String _selectedLevel = '';

  final List<Map<String, dynamic>> _knowledgeLevels = [
    {
      'level': 'beginner',
      'title': 'Beginner',
      'description':
          'I prefer simple explanations about medications and their effects',
      'icon': 'school',
      'color': Color(0xFF4CAF50),
    },
    {
      'level': 'intermediate',
      'title': 'Intermediate',
      'description':
          'I have some medical knowledge and understand basic terminology',
      'icon': 'psychology',
      'color': Color(0xFF2196F3),
    },
    {
      'level': 'advanced',
      'title': 'Advanced',
      'description': 'I have extensive medical knowledge or work in healthcare',
      'icon': 'medical_services',
      'color': Color(0xFF9C27B0),
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedLevel = widget.data['knowledgeLevel'] ?? '';
  }

  void _updateData() {
    final updatedData = Map<String, dynamic>.from(widget.data);
    updatedData['knowledgeLevel'] = _selectedLevel;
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
            'Medical Knowledge Level',
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'This helps us provide information at the right level for you',
            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 4.h),
          Column(
            children: _knowledgeLevels.map((levelData) {
              return Container(
                margin: EdgeInsets.only(bottom: 3.h),
                child: _buildKnowledgeLevelCard(levelData),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildKnowledgeLevelCard(Map<String, dynamic> levelData) {
    final isSelected = _selectedLevel == levelData['level'];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLevel = levelData['level'];
        });
        _updateData();
      },
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1)
              : AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(3.w),
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 15.w,
              height: 15.w,
              decoration: BoxDecoration(
                color: (levelData['color'] as Color).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(2.w),
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: levelData['icon'],
                  size: 8.w,
                  color: levelData['color'],
                ),
              ),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    levelData['title'],
                    style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                      color: isSelected
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    levelData['description'],
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                width: 6.w,
                height: 6.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: 'check',
                    size: 4.w,
                    color: AppTheme.lightTheme.colorScheme.onPrimary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
