import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class SortFilterBottomSheetWidget extends StatefulWidget {
  final String currentSortBy;
  final bool isAscending;
  final List<String> selectedFilters;
  final Function(String sortBy, bool isAscending, List<String> filters)?
      onApply;

  const SortFilterBottomSheetWidget({
    super.key,
    required this.currentSortBy,
    required this.isAscending,
    required this.selectedFilters,
    this.onApply,
  });

  @override
  State<SortFilterBottomSheetWidget> createState() =>
      _SortFilterBottomSheetWidgetState();
}

class _SortFilterBottomSheetWidgetState
    extends State<SortFilterBottomSheetWidget> with TickerProviderStateMixin {
  late TabController _tabController;
  late String _selectedSortBy;
  late bool _isAscending;
  late List<String> _selectedFilters;

  final List<Map<String, dynamic>> _sortOptions = [
    {
      'value': 'name',
      'label': 'Alphabetical',
      'icon': 'sort_by_alpha',
    },
    {
      'value': 'dateAdded',
      'label': 'Date Added',
      'icon': 'calendar_today',
    },
    {
      'value': 'frequency',
      'label': 'Frequency',
      'icon': 'schedule',
    },
    {
      'value': 'expiryDate',
      'label': 'Expiry Date',
      'icon': 'event',
    },
    {
      'value': 'remainingQuantity',
      'label': 'Remaining Quantity',
      'icon': 'inventory',
    },
  ];

  final List<Map<String, dynamic>> _filterOptions = [
    {
      'value': 'adequate',
      'label': 'Adequate Supply',
      'icon': 'check_circle',
      'color': Color(0xFF00B894),
    },
    {
      'value': 'running_low',
      'label': 'Running Low',
      'icon': 'warning',
      'color': Color(0xFFFDCB6E),
    },
    {
      'value': 'expired',
      'label': 'Expired',
      'icon': 'error',
      'color': Color(0xFFE17055),
    },
    {
      'value': 'has_allergy',
      'label': 'Allergy Alert',
      'icon': 'local_hospital',
      'color': Color(0xFFE17055),
    },
    {
      'value': 'prescription_required',
      'label': 'Prescription Required',
      'icon': 'description',
      'color': Color(0xFF6C5CE7),
    },
    {
      'value': 'over_counter',
      'label': 'Over the Counter',
      'icon': 'store',
      'color': Color(0xFF00B894),
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _selectedSortBy = widget.currentSortBy;
    _isAscending = widget.isAscending;
    _selectedFilters = List.from(widget.selectedFilters);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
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
                    'Sort & Filter',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _resetFilters,
                  child: Text(
                    'Reset',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w500,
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

          // Tab Bar
          Container(
            margin: EdgeInsets.symmetric(horizontal: 4.w),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: colorScheme.onSurfaceVariant,
              labelStyle: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w400,
              ),
              tabs: const [
                Tab(text: 'Sort'),
                Tab(text: 'Filter'),
              ],
            ),
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSortTab(context),
                _buildFilterTab(context),
              ],
            ),
          ),

          // Action Buttons
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: colorScheme.outline.withValues(alpha: 0.2),
                ),
              ),
            ),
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
                    onPressed: _applyChanges,
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortTab(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sort by',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),

          // Sort Options
          ..._sortOptions.map((option) => _buildSortOption(context, option)),

          SizedBox(height: 3.h),

          // Sort Order
          Text(
            'Order',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),

          Row(
            children: [
              Expanded(
                child: _buildOrderOption(
                  context,
                  'Ascending',
                  'arrow_upward',
                  true,
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _buildOrderOption(
                  context,
                  'Descending',
                  'arrow_downward',
                  false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filter by Status',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),

          // Filter Options
          ..._filterOptions
              .map((option) => _buildFilterOption(context, option)),
        ],
      ),
    );
  }

  Widget _buildSortOption(BuildContext context, Map<String, dynamic> option) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = _selectedSortBy == option['value'];

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() {
              _selectedSortBy = option['value'];
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: isSelected
                  ? colorScheme.primary.withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: option['icon'],
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                  size: 24,
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Text(
                    option['label'],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.onSurface,
                    ),
                  ),
                ),
                if (isSelected)
                  CustomIconWidget(
                    iconName: 'check',
                    color: colorScheme.primary,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderOption(
    BuildContext context,
    String label,
    String iconName,
    bool isAscending,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = _isAscending == isAscending;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          setState(() {
            _isAscending = isAscending;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            children: [
              CustomIconWidget(
                iconName: iconName,
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
                size: 24,
              ),
              SizedBox(height: 1.h),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color:
                      isSelected ? colorScheme.primary : colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterOption(BuildContext context, Map<String, dynamic> option) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = _selectedFilters.contains(option['value']);
    final optionColor = option['color'] as Color;

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() {
              if (isSelected) {
                _selectedFilters.remove(option['value']);
              } else {
                _selectedFilters.add(option['value']);
              }
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: isSelected
                  ? optionColor.withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? optionColor
                    : colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: option['icon'],
                  color:
                      isSelected ? optionColor : colorScheme.onSurfaceVariant,
                  size: 24,
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Text(
                    option['label'],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? optionColor : colorScheme.onSurface,
                    ),
                  ),
                ),
                Checkbox(
                  value: isSelected,
                  onChanged: (value) {
                    HapticFeedback.lightImpact();
                    setState(() {
                      if (value == true) {
                        _selectedFilters.add(option['value']);
                      } else {
                        _selectedFilters.remove(option['value']);
                      }
                    });
                  },
                  activeColor: optionColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _resetFilters() {
    HapticFeedback.lightImpact();
    setState(() {
      _selectedSortBy = 'name';
      _isAscending = true;
      _selectedFilters.clear();
    });
  }

  void _applyChanges() {
    HapticFeedback.lightImpact();
    widget.onApply?.call(_selectedSortBy, _isAscending, _selectedFilters);
    Navigator.pop(context);
  }
}
