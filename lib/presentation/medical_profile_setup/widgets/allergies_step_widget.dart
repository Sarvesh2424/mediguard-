import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AllergiesStepWidget extends StatefulWidget {
  final Map<String, dynamic> data;
  final Function(Map<String, dynamic>) onDataChanged;

  const AllergiesStepWidget({
    super.key,
    required this.data,
    required this.onDataChanged,
  });

  @override
  State<AllergiesStepWidget> createState() => _AllergiesStepWidgetState();
}

class _AllergiesStepWidgetState extends State<AllergiesStepWidget> {
  late TextEditingController _searchController;
  List<String> _selectedAllergies = [];
  List<String> _selectedConditions = [];
  String _searchQuery = '';

  final List<Map<String, dynamic>> _commonAllergies = [
    {'name': 'Penicillin', 'category': 'Antibiotic', 'severity': 'high'},
    {'name': 'Aspirin', 'category': 'Pain Reliever', 'severity': 'medium'},
    {'name': 'Ibuprofen', 'category': 'NSAID', 'severity': 'medium'},
    {'name': 'Sulfa drugs', 'category': 'Antibiotic', 'severity': 'high'},
    {'name': 'Codeine', 'category': 'Opioid', 'severity': 'high'},
    {'name': 'Latex', 'category': 'Material', 'severity': 'medium'},
    {'name': 'Shellfish', 'category': 'Food', 'severity': 'high'},
    {'name': 'Nuts', 'category': 'Food', 'severity': 'high'},
    {'name': 'Eggs', 'category': 'Food', 'severity': 'low'},
    {'name': 'Milk', 'category': 'Food', 'severity': 'low'},
  ];

  final List<Map<String, dynamic>> _chronicConditions = [
    {'name': 'Diabetes', 'icon': 'bloodtype', 'color': Color(0xFFE53E3E)},
    {'name': 'Hypertension', 'icon': 'favorite', 'color': Color(0xFFD53F8C)},
    {'name': 'Asthma', 'icon': 'air', 'color': Color(0xFF3182CE)},
    {
      'name': 'Heart Disease',
      'icon': 'favorite_border',
      'color': Color(0xFFE53E3E)
    },
    {
      'name': 'Kidney Disease',
      'icon': 'water_drop',
      'color': Color(0xFF38A169)
    },
    {
      'name': 'Liver Disease',
      'icon': 'local_hospital',
      'color': Color(0xFFD69E2E)
    },
    {'name': 'Arthritis', 'icon': 'accessibility', 'color': Color(0xFF805AD5)},
    {'name': 'Depression', 'icon': 'psychology', 'color': Color(0xFF4299E1)},
    {
      'name': 'Anxiety',
      'icon': 'sentiment_very_dissatisfied',
      'color': Color(0xFF9F7AEA)
    },
    {'name': 'Thyroid Disorder', 'icon': 'circle', 'color': Color(0xFF48BB78)},
  ];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _selectedAllergies = List<String>.from(widget.data['allergies'] ?? []);
    _selectedConditions =
        List<String>.from(widget.data['chronicConditions'] ?? []);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateData() {
    final updatedData = Map<String, dynamic>.from(widget.data);
    updatedData['allergies'] = _selectedAllergies;
    updatedData['chronicConditions'] = _selectedConditions;
    widget.onDataChanged(updatedData);
  }

  void _toggleAllergy(String allergy) {
    setState(() {
      if (_selectedAllergies.contains(allergy)) {
        _selectedAllergies.remove(allergy);
      } else {
        _selectedAllergies.add(allergy);
      }
    });
    _updateData();
  }

  void _toggleCondition(String condition) {
    setState(() {
      if (_selectedConditions.contains(condition)) {
        _selectedConditions.remove(condition);
      } else {
        _selectedConditions.add(condition);
      }
    });
    _updateData();
  }

  List<Map<String, dynamic>> get _filteredAllergies {
    if (_searchQuery.isEmpty) return _commonAllergies;
    return _commonAllergies.where((allergy) {
      return (allergy['name'] as String)
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          (allergy['category'] as String)
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Allergies & Conditions',
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Important for safe medication recommendations',
            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 4.h),

          // Search Bar
          Container(
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(2.w),
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
              ),
            ),
            child: TextField(
              controller: _searchController,
              style: AppTheme.lightTheme.textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: 'Search allergies...',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: CustomIconWidget(
                    iconName: 'search',
                    size: 5.w,
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          SizedBox(height: 4.h),

          // Drug Allergies Section
          _buildSectionHeader(
            title: 'Drug Allergies',
            subtitle: 'Critical for medication safety',
            icon: 'warning',
            color: AppTheme.lightTheme.colorScheme.error,
          ),

          SizedBox(height: 2.h),

          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _filteredAllergies.length,
            itemBuilder: (context, index) {
              final allergy = _filteredAllergies[index];
              return _buildAllergyItem(allergy);
            },
          ),

          SizedBox(height: 4.h),

          // Chronic Conditions Section
          _buildSectionHeader(
            title: 'Chronic Conditions',
            subtitle: 'Affects medication selection',
            icon: 'medical_services',
            color: AppTheme.lightTheme.colorScheme.primary,
          ),

          SizedBox(height: 2.h),

          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 2.w,
              mainAxisSpacing: 2.h,
              childAspectRatio: 2.5,
            ),
            itemCount: _chronicConditions.length,
            itemBuilder: (context, index) {
              final condition = _chronicConditions[index];
              return _buildConditionCard(condition);
            },
          ),

          SizedBox(height: 4.h),

          // Selected Items Summary
          if (_selectedAllergies.isNotEmpty ||
              _selectedConditions.isNotEmpty) ...[
            _buildSectionHeader(
              title: 'Selected Items',
              subtitle:
                  '${_selectedAllergies.length + _selectedConditions.length} items selected',
              icon: 'check_circle',
              color: AppTheme.lightTheme.colorScheme.tertiary,
            ),
            SizedBox(height: 2.h),
            if (_selectedAllergies.isNotEmpty) ...[
              Text(
                'Allergies:',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.h),
              Wrap(
                spacing: 2.w,
                runSpacing: 1.h,
                children: _selectedAllergies.map((allergy) {
                  return Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.error
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(5.w),
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.error,
                      ),
                    ),
                    child: Text(
                      allergy,
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 2.h),
            ],
            if (_selectedConditions.isNotEmpty) ...[
              Text(
                'Conditions:',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.h),
              Wrap(
                spacing: 2.w,
                runSpacing: 1.h,
                children: _selectedConditions.map((condition) {
                  return Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primary
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(5.w),
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                    child: Text(
                      condition,
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required String icon,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(2.w),
          ),
          child: CustomIconWidget(
            iconName: icon,
            size: 5.w,
            color: color,
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAllergyItem(Map<String, dynamic> allergy) {
    final isSelected = _selectedAllergies.contains(allergy['name']);
    final severityColor = allergy['severity'] == 'high'
        ? AppTheme.lightTheme.colorScheme.error
        : allergy['severity'] == 'medium'
            ? AppTheme.lightTheme.colorScheme.tertiary
            : AppTheme.lightTheme.colorScheme.secondary;

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: GestureDetector(
        onTap: () => _toggleAllergy(allergy['name']),
        child: Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: isSelected
                ? severityColor.withValues(alpha: 0.1)
                : AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(2.w),
            border: Border.all(
              color: isSelected
                  ? severityColor
                  : AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.3),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 6.w,
                height: 6.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? severityColor
                        : AppTheme.lightTheme.colorScheme.outline,
                    width: 2,
                  ),
                  color: isSelected ? severityColor : Colors.transparent,
                ),
                child: isSelected
                    ? Center(
                        child: CustomIconWidget(
                          iconName: 'check',
                          size: 3.w,
                          color: AppTheme.lightTheme.colorScheme.onPrimary,
                        ),
                      )
                    : null,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      allergy['name'],
                      style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      allergy['category'],
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: severityColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(1.w),
                ),
                child: Text(
                  allergy['severity'].toUpperCase(),
                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                    color: severityColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConditionCard(Map<String, dynamic> condition) {
    final isSelected = _selectedConditions.contains(condition['name']);

    return GestureDetector(
      onTap: () => _toggleCondition(condition['name']),
      child: Container(
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: isSelected
              ? (condition['color'] as Color).withValues(alpha: 0.1)
              : AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(2.w),
          border: Border.all(
            color: isSelected
                ? condition['color']
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: condition['icon'],
              size: 5.w,
              color: isSelected
                  ? condition['color']
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: Text(
                condition['name'],
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: isSelected
                      ? condition['color']
                      : AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
