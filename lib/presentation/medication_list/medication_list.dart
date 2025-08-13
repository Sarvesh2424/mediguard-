import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/add_medication_modal_widget.dart';
import './widgets/medication_card_widget.dart';
import './widgets/medication_search_bar_widget.dart';
import './widgets/sort_filter_bottom_sheet_widget.dart';

class MedicationList extends StatefulWidget {
  const MedicationList({super.key});

  @override
  State<MedicationList> createState() => _MedicationListState();
}

class _MedicationListState extends State<MedicationList> {
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _selectedMedications = [];

  String _searchQuery = '';
  String _sortBy = 'name';
  bool _isAscending = true;
  List<String> _selectedFilters = [];
  bool _isMultiSelectMode = false;
  bool _isRefreshing = false;

  // Mock medication data
  List<Map<String, dynamic>> _medications = [
    {
      'id': 1,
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
      'dateAdded': DateTime.now().subtract(const Duration(days: 5)),
      'expiryDate': DateTime.now().add(const Duration(days: 365)),
      'type': 'prescription_required',
    },
    {
      'id': 2,
      'name': 'Vitamin D3',
      'dosage': '1000 IU',
      'frequency': 'Once daily',
      'remainingQuantity': 8,
      'status': 'running_low',
      'nextDose': '8:00 AM',
      'prescribedBy': 'Dr. Patel',
      'startDate': '2025-08-05',
      'hasAllergy': false,
      'imageUrl':
          'https://images.pexels.com/photos/3683074/pexels-photo-3683074.jpeg',
      'dateAdded': DateTime.now().subtract(const Duration(days: 10)),
      'expiryDate': DateTime.now().add(const Duration(days: 300)),
      'type': 'over_counter',
    },
    {
      'id': 3,
      'name': 'Aspirin',
      'dosage': '75mg',
      'frequency': 'Once daily',
      'remainingQuantity': 0,
      'status': 'depleted',
      'nextDose': 'Refill needed',
      'prescribedBy': 'Dr. Kumar',
      'startDate': '2025-07-20',
      'hasAllergy': true,
      'imageUrl':
          'https://images.pexels.com/photos/3683074/pexels-photo-3683074.jpeg',
      'dateAdded': DateTime.now().subtract(const Duration(days: 25)),
      'expiryDate': DateTime.now().subtract(const Duration(days: 30)),
      'type': 'prescription_required',
    },
    {
      'id': 4,
      'name': 'Metformin',
      'dosage': '850mg',
      'frequency': 'Three times daily',
      'remainingQuantity': 45,
      'status': 'adequate',
      'nextDose': '6:00 PM',
      'prescribedBy': 'Dr. Reddy',
      'startDate': '2025-08-01',
      'hasAllergy': false,
      'imageUrl':
          'https://images.pexels.com/photos/3683074/pexels-photo-3683074.jpeg',
      'dateAdded': DateTime.now().subtract(const Duration(days: 12)),
      'expiryDate': DateTime.now().add(const Duration(days: 400)),
      'type': 'prescription_required',
    },
    {
      'id': 5,
      'name': 'Omega-3',
      'dosage': '1000mg',
      'frequency': 'Twice daily',
      'remainingQuantity': 20,
      'status': 'adequate',
      'nextDose': '10:00 AM',
      'prescribedBy': 'Dr. Singh',
      'startDate': '2025-07-28',
      'hasAllergy': false,
      'imageUrl':
          'https://images.pexels.com/photos/3683074/pexels-photo-3683074.jpeg',
      'dateAdded': DateTime.now().subtract(const Duration(days: 16)),
      'expiryDate': DateTime.now().add(const Duration(days: 200)),
      'type': 'over_counter',
    },
    {
      'id': 6,
      'name': 'Lisinopril',
      'dosage': '10mg',
      'frequency': 'Once daily',
      'remainingQuantity': 5,
      'status': 'running_low',
      'nextDose': '7:00 AM',
      'prescribedBy': 'Dr. Gupta',
      'startDate': '2025-07-15',
      'hasAllergy': false,
      'imageUrl':
          'https://images.pexels.com/photos/3683074/pexels-photo-3683074.jpeg',
      'dateAdded': DateTime.now().subtract(const Duration(days: 29)),
      'expiryDate': DateTime.now().add(const Duration(days: 180)),
      'type': 'prescription_required',
    },
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filteredMedications = _getFilteredAndSortedMedications();

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: CustomAppBar.medicationList(
        actions: [
          if (_isMultiSelectMode) ...[
            IconButton(
              onPressed: _selectAllMedications,
              icon: CustomIconWidget(
                iconName: 'select_all',
                color: colorScheme.onSurface,
                size: 24,
              ),
              tooltip: 'Select All',
            ),
            IconButton(
              onPressed: _exitMultiSelectMode,
              icon: CustomIconWidget(
                iconName: 'close',
                color: colorScheme.onSurface,
                size: 24,
              ),
              tooltip: 'Exit Selection',
            ),
          ] else ...[
            IconButton(
              onPressed: _showSortFilterBottomSheet,
              icon: CustomIconWidget(
                iconName: 'tune',
                color: colorScheme.onSurface,
                size: 24,
              ),
              tooltip: 'Sort & Filter',
            ),
          ],
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: colorScheme.primary,
        child: Column(
          children: [
            // Search Bar
            MedicationSearchBarWidget(
              onChanged: (query) {
                setState(() {
                  _searchQuery = query;
                });
              },
              onVoiceSearch: () {
                // Voice search handled in widget
              },
              onClear: () {
                setState(() {
                  _searchQuery = '';
                });
              },
            ),

            // Multi-select Actions Bar
            if (_isMultiSelectMode && _selectedMedications.isNotEmpty)
              _buildMultiSelectActionsBar(context),

            // Medication Count & Status
            _buildMedicationSummary(context, filteredMedications),

            // Medication List
            Expanded(
              child: filteredMedications.isEmpty
                  ? _buildEmptyState(context)
                  : ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: filteredMedications.length,
                      itemBuilder: (context, index) {
                        final medication = filteredMedications[index];
                        final isSelected = _selectedMedications.any(
                            (selected) => selected['id'] == medication['id']);

                        return MedicationCardWidget(
                          medication: medication,
                          isSelected: isSelected,
                          onTap: () => _handleMedicationTap(medication),
                          onLongPress: () =>
                              _handleMedicationLongPress(medication),
                          onEdit: () => _editMedication(medication),
                          onSetReminder: () => _setReminder(medication),
                          onCheckInteractions: () =>
                              _checkInteractions(medication),
                          onDelete: () => _deleteMedication(medication),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddMedicationModal,
        icon: CustomIconWidget(
          iconName: 'add',
          color: Colors.white,
          size: 24,
        ),
        label: const Text('Add Medication'),
        tooltip: 'Add New Medication',
      ),
      bottomNavigationBar: CustomBottomBar.medicationList(
        onTap: (route) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            route,
            (Route<dynamic> route) => false,
          );
        },
      ),
    );
  }

  Widget _buildMultiSelectActionsBar(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Text(
            '${_selectedMedications.length} selected',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.primary,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: _batchCheckInteractions,
            icon: CustomIconWidget(
              iconName: 'warning_amber',
              color: colorScheme.primary,
              size: 20,
            ),
            tooltip: 'Check Interactions',
          ),
          IconButton(
            onPressed: _batchSetReminders,
            icon: CustomIconWidget(
              iconName: 'alarm',
              color: colorScheme.primary,
              size: 20,
            ),
            tooltip: 'Set Reminders',
          ),
          IconButton(
            onPressed: _batchDelete,
            icon: CustomIconWidget(
              iconName: 'delete',
              color: colorScheme.error,
              size: 20,
            ),
            tooltip: 'Delete Selected',
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationSummary(
      BuildContext context, List<Map<String, dynamic>> medications) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final adequateCount =
        medications.where((m) => m['status'] == 'adequate').length;
    final runningLowCount =
        medications.where((m) => m['status'] == 'running_low').length;
    final expiredCount = medications
        .where((m) => m['status'] == 'expired' || m['status'] == 'depleted')
        .length;
    final allergyCount =
        medications.where((m) => m['hasAllergy'] == true).length;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${medications.length} Medications',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              if (_searchQuery.isNotEmpty || _selectedFilters.isNotEmpty)
                TextButton(
                  onPressed: _clearFilters,
                  child: Text(
                    'Clear Filters',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _buildStatusSummary(
                  context,
                  'Good',
                  adequateCount,
                  colorScheme.secondary,
                  'check_circle',
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildStatusSummary(
                  context,
                  'Low',
                  runningLowCount,
                  const Color(0xFFFDCB6E),
                  'warning',
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildStatusSummary(
                  context,
                  'Issues',
                  expiredCount + allergyCount,
                  colorScheme.error,
                  'error',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSummary(
    BuildContext context,
    String label,
    int count,
    Color color,
    String iconName,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: color,
            size: 20,
          ),
          SizedBox(height: 1.h),
          Text(
            count.toString(),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 30.w,
              height: 30.w,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: 'medication',
                  color: colorScheme.primary,
                  size: 60,
                ),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              _searchQuery.isNotEmpty || _selectedFilters.isNotEmpty
                  ? 'No medications found'
                  : 'No medications added yet',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              _searchQuery.isNotEmpty || _selectedFilters.isNotEmpty
                  ? 'Try adjusting your search or filters'
                  : 'Add your first medication to get started with tracking',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            if (_searchQuery.isEmpty && _selectedFilters.isEmpty)
              ElevatedButton.icon(
                onPressed: _showAddMedicationModal,
                icon: CustomIconWidget(
                  iconName: 'add',
                  color: Colors.white,
                  size: 20,
                ),
                label: const Text('Add Medication'),
              ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredAndSortedMedications() {
    List<Map<String, dynamic>> filtered = List.from(_medications);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((medication) {
        final name = (medication['name'] ?? '').toString().toLowerCase();
        final dosage = (medication['dosage'] ?? '').toString().toLowerCase();
        final prescribedBy =
            (medication['prescribedBy'] ?? '').toString().toLowerCase();
        final query = _searchQuery.toLowerCase();

        return name.contains(query) ||
            dosage.contains(query) ||
            prescribedBy.contains(query);
      }).toList();
    }

    // Apply status filters
    if (_selectedFilters.isNotEmpty) {
      filtered = filtered.where((medication) {
        return _selectedFilters.any((filter) {
          switch (filter) {
            case 'adequate':
              return medication['status'] == 'adequate';
            case 'running_low':
              return medication['status'] == 'running_low';
            case 'expired':
              return medication['status'] == 'expired' ||
                  medication['status'] == 'depleted';
            case 'has_allergy':
              return medication['hasAllergy'] == true;
            case 'prescription_required':
              return medication['type'] == 'prescription_required';
            case 'over_counter':
              return medication['type'] == 'over_counter';
            default:
              return false;
          }
        });
      }).toList();
    }

    // Apply sorting
    filtered.sort((a, b) {
      dynamic aValue, bValue;

      switch (_sortBy) {
        case 'name':
          aValue = (a['name'] ?? '').toString().toLowerCase();
          bValue = (b['name'] ?? '').toString().toLowerCase();
          break;
        case 'dateAdded':
          aValue = a['dateAdded'] ?? DateTime.now();
          bValue = b['dateAdded'] ?? DateTime.now();
          break;
        case 'frequency':
          aValue = (a['frequency'] ?? '').toString().toLowerCase();
          bValue = (b['frequency'] ?? '').toString().toLowerCase();
          break;
        case 'expiryDate':
          aValue = a['expiryDate'] ?? DateTime.now();
          bValue = b['expiryDate'] ?? DateTime.now();
          break;
        case 'remainingQuantity':
          aValue = a['remainingQuantity'] ?? 0;
          bValue = b['remainingQuantity'] ?? 0;
          break;
        default:
          aValue = (a['name'] ?? '').toString().toLowerCase();
          bValue = (b['name'] ?? '').toString().toLowerCase();
      }

      int comparison = 0;
      if (aValue is String && bValue is String) {
        comparison = aValue.compareTo(bValue);
      } else if (aValue is DateTime && bValue is DateTime) {
        comparison = aValue.compareTo(bValue);
      } else if (aValue is num && bValue is num) {
        comparison = aValue.compareTo(bValue);
      }

      return _isAscending ? comparison : -comparison;
    });

    return filtered;
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _isRefreshing = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isRefreshing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Medications synced successfully'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleMedicationTap(Map<String, dynamic> medication) {
    if (_isMultiSelectMode) {
      _toggleMedicationSelection(medication);
    } else {
      _showMedicationDetails(medication);
    }
  }

  void _handleMedicationLongPress(Map<String, dynamic> medication) {
    if (!_isMultiSelectMode) {
      setState(() {
        _isMultiSelectMode = true;
      });
    }
    _toggleMedicationSelection(medication);
  }

  void _toggleMedicationSelection(Map<String, dynamic> medication) {
    setState(() {
      final isSelected = _selectedMedications
          .any((selected) => selected['id'] == medication['id']);

      if (isSelected) {
        _selectedMedications
            .removeWhere((selected) => selected['id'] == medication['id']);
      } else {
        _selectedMedications.add(medication);
      }

      if (_selectedMedications.isEmpty) {
        _isMultiSelectMode = false;
      }
    });
  }

  void _selectAllMedications() {
    setState(() {
      final filteredMedications = _getFilteredAndSortedMedications();
      _selectedMedications.clear();
      _selectedMedications.addAll(filteredMedications);
    });
  }

  void _exitMultiSelectMode() {
    setState(() {
      _isMultiSelectMode = false;
      _selectedMedications.clear();
    });
  }

  void _showMedicationDetails(Map<String, dynamic> medication) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 10.w,
                    height: 0.5.h,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: 3.h),

                // Medication Details
                Text(
                  medication['name'] ?? 'Unknown Medication',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                SizedBox(height: 2.h),

                _buildDetailRow('Dosage', medication['dosage'] ?? 'N/A'),
                _buildDetailRow('Frequency', medication['frequency'] ?? 'N/A'),
                _buildDetailRow('Remaining',
                    '${medication['remainingQuantity'] ?? 0} pills'),
                _buildDetailRow(
                    'Next Dose', medication['nextDose'] ?? 'Not set'),
                _buildDetailRow(
                    'Prescribed By', medication['prescribedBy'] ?? 'N/A'),
                _buildDetailRow('Start Date', medication['startDate'] ?? 'N/A'),

                if (medication['hasAllergy'] == true) ...[
                  SizedBox(height: 2.h),
                  Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .error
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'warning',
                          color: Theme.of(context).colorScheme.error,
                          size: 20,
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            'Allergy Alert - Consult with doctor before taking',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                SizedBox(height: 4.h),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _editMedication(medication);
                        },
                        icon: CustomIconWidget(
                          iconName: 'edit',
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        ),
                        label: const Text('Edit'),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(
                              context, '/drug-interaction-checker');
                        },
                        icon: CustomIconWidget(
                          iconName: 'warning_amber',
                          color: Colors.white,
                          size: 20,
                        ),
                        label: const Text('Check Interactions'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30.w,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddMedicationModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AddMedicationModalWidget(
          onMedicationAdded: (medication) {
            setState(() {
              _medications.add(medication);
            });
          },
        ),
      ),
    );
  }

  void _showSortFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SortFilterBottomSheetWidget(
        currentSortBy: _sortBy,
        isAscending: _isAscending,
        selectedFilters: _selectedFilters,
        onApply: (sortBy, isAscending, filters) {
          setState(() {
            _sortBy = sortBy;
            _isAscending = isAscending;
            _selectedFilters = filters;
          });
        },
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _selectedFilters.clear();
      _sortBy = 'name';
      _isAscending = true;
    });
  }

  void _editMedication(Map<String, dynamic> medication) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Edit ${medication['name']}'),
        action: SnackBarAction(
          label: 'Open',
          onPressed: () {
            // Navigate to edit screen
          },
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _setReminder(Map<String, dynamic> medication) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reminder set for ${medication['name']}'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _checkInteractions(Map<String, dynamic> medication) {
    Navigator.pushNamed(context, '/drug-interaction-checker');
  }

  void _deleteMedication(Map<String, dynamic> medication) {
    setState(() {
      _medications.removeWhere((m) => m['id'] == medication['id']);
      _selectedMedications.removeWhere((m) => m['id'] == medication['id']);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${medication['name']} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              _medications.add(medication);
            });
          },
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _batchCheckInteractions() {
    Navigator.pushNamed(context, '/drug-interaction-checker');
    _exitMultiSelectMode();
  }

  void _batchSetReminders() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Reminders set for ${_selectedMedications.length} medications'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    _exitMultiSelectMode();
  }

  void _batchDelete() {
    final count = _selectedMedications.length;
    final deletedMedications =
        List<Map<String, dynamic>>.from(_selectedMedications);

    setState(() {
      for (final selected in _selectedMedications) {
        _medications.removeWhere((m) => m['id'] == selected['id']);
      }
      _selectedMedications.clear();
      _isMultiSelectMode = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$count medications deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              _medications.addAll(deletedMedications);
            });
          },
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
