import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/alternatives_bottom_sheet.dart';
import './widgets/camera_scanner_widget.dart';
import './widgets/interaction_results_widget.dart';
import './widgets/medication_chips_widget.dart';
import './widgets/medication_search_widget.dart';
import './widgets/voice_recording_widget.dart';
import 'widgets/alternatives_bottom_sheet.dart';
import 'widgets/camera_scanner_widget.dart';
import 'widgets/interaction_results_widget.dart';
import 'widgets/medication_chips_widget.dart';
import 'widgets/medication_search_widget.dart';
import 'widgets/voice_recording_widget.dart';

class DrugInteractionChecker extends StatefulWidget {
  const DrugInteractionChecker({super.key});

  @override
  State<DrugInteractionChecker> createState() => _DrugInteractionCheckerState();
}

class _DrugInteractionCheckerState extends State<DrugInteractionChecker> {
  final List<String> _selectedMedications = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _addMedication(String medication) {
    if (!_selectedMedications.contains(medication)) {
      setState(() {
        _selectedMedications.add(medication);
      });
      HapticFeedback.heavyImpact();

      // Auto-scroll to results if we have enough medications
      if (_selectedMedications.length >= 2) {
        Future.delayed(const Duration(milliseconds: 300), () {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$medication is already added'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _removeMedication(String medication) {
    setState(() {
      _selectedMedications.remove(medication);
    });
    HapticFeedback.lightImpact();
  }

  void _showVoiceSearch() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => VoiceRecordingWidget(
        onVoiceResult: _addMedication,
      ),
    );
  }

  void _showCameraScanner() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => CameraScannerWidget(
        onScanResult: _addMedication,
      ),
    );
  }

  void _showAlternatives(List<String> problematicMedications) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => AlternativesBottomSheet(
        problematicMedications: problematicMedications,
        onReplaceWithAlternative: _replaceWithAlternative,
      ),
    );
  }

  void _replaceWithAlternative(String originalMedication, String alternative) {
    setState(() {
      final index = _selectedMedications.indexOf(originalMedication);
      if (index != -1) {
        _selectedMedications[index] = alternative;
      }
    });

    HapticFeedback.heavyImpact();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Replaced $originalMedication with $alternative'),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              final index = _selectedMedications.indexOf(alternative);
              if (index != -1) {
                _selectedMedications[index] = originalMedication;
              }
            });
          },
        ),
      ),
    );
  }

  void _speakResults() {
    // In a real app, this would use text-to-speech
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reading interaction results aloud...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _clearAllMedications() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Clear All Medications',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to remove all medications?',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _selectedMedications.clear();
              });
              Navigator.pop(context);
              HapticFeedback.lightImpact();
            },
            child: Text(
              'Clear All',
              style: TextStyle(color: AppTheme.lightTheme.colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: CustomAppBar.drugChecker(
        actions: [
          if (_selectedMedications.isNotEmpty)
            IconButton(
              onPressed: _clearAllMedications,
              icon: CustomIconWidget(
                iconName: 'clear_all',
                color: AppTheme.lightTheme.colorScheme.error,
                size: 24,
              ),
              tooltip: 'Clear all medications',
            ),
          IconButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pushNamed(context, '/voice-assistant');
            },
            icon: CustomIconWidget(
              iconName: 'mic_outlined',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
            tooltip: 'Voice Assistant',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 2.h),

                    // Header section
                    Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.lightTheme.colorScheme.primaryContainer,
                            AppTheme.lightTheme.colorScheme.primaryContainer
                                .withValues(alpha: 0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(3.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: CustomIconWidget(
                              iconName: 'warning_amber',
                              color: AppTheme.lightTheme.colorScheme.onPrimary,
                              size: 32,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Drug Interaction Checker',
                                  style: GoogleFonts.inter(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.lightTheme.colorScheme
                                        .onPrimaryContainer,
                                  ),
                                ),
                                SizedBox(height: 0.5.h),
                                Text(
                                  'Analyze medication combinations for safety',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    color: AppTheme.lightTheme.colorScheme
                                        .onPrimaryContainer
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 3.h),

                    // Search section
                    Text(
                      'Add Medications',
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.lightTheme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    MedicationSearchWidget(
                      onMedicationAdded: _addMedication,
                      onVoiceSearch: _showVoiceSearch,
                      onCameraScan: _showCameraScanner,
                    ),

                    SizedBox(height: 2.h),

                    // Added medications chips
                    MedicationChipsWidget(
                      medications: _selectedMedications,
                      onRemoveMedication: _removeMedication,
                    ),

                    SizedBox(height: 2.h),

                    // Interaction results
                    if (_selectedMedications.isNotEmpty) ...[
                      Text(
                        'Interaction Analysis',
                        style: GoogleFonts.inter(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lightTheme.colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.lightTheme.colorScheme.outline
                                .withValues(alpha: 0.2),
                          ),
                        ),
                        child: InteractionResultsWidget(
                          medications: _selectedMedications,
                          onShowAlternatives: _showAlternatives,
                          onSpeakResults: _speakResults,
                        ),
                      ),
                    ],

                    SizedBox(height: 4.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomBar.drugChecker(
        onTap: (route) {
          HapticFeedback.lightImpact();
          Navigator.pushNamedAndRemoveUntil(
            context,
            route,
            (Route<dynamic> route) => false,
          );
        },
      ),
    );
  }
}