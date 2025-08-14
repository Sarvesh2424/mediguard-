import 'dart:io';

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
import '../../services/api_service.dart';

class DrugInteractionChecker extends StatefulWidget {
  const DrugInteractionChecker({super.key});

  @override
  State<DrugInteractionChecker> createState() => _DrugInteractionCheckerState();
}

class _DrugInteractionCheckerState extends State<DrugInteractionChecker> {
  final List<String> _selectedMedications = [];
  final ScrollController _scrollController = ScrollController();
  List<InteractionResult>? _interactionResults;
  bool _isLoading = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchInteractionsFromBackend() async {
    print('Fetching interactions for medications: $_selectedMedications');
    setState(() => _isLoading = true);
    try {
      final drugsPayload = _selectedMedications
          .map((med) => {
                'name': med,
                'dosage_mg': null,
                'frequency': null,
              })
          .toList();

      final profile = {
        'age': 30,
        'weight': 70,
        'pregnancy_status': false,
        'medical_knowledge_level': 'beginner',
      };

      final resp = await ApiService.checkInteractions(
        drugs: drugsPayload,
        patientProfile: profile,
      );

      final List<InteractionResult> apiResults = (resp['results'] as List)
          .map((r) => InteractionResult(
                drug1: r['drug1'],
                drug2: r['drug2'],
                severity: _mapSeverity(r['severity']),
                description: r['description'],
                recommendation: r['recommendation'],
                symptoms: List<String>.from(r['symptoms']),
              ))
          .toList();

      setState(() {
        _interactionResults = apiResults;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch interactions: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  InteractionSeverity _mapSeverity(String s) {
    switch (s.toLowerCase()) {
      case 'dangerous':
        return InteractionSeverity.dangerous;
      case 'caution':
        return InteractionSeverity.caution;
      default:
        return InteractionSeverity.safe;
    }
  }

  Future<void> _handleImageUpload(File imageFile) async {
    try {
      final meds = await ApiService.processImage(imageFile);
      print('Extracted medications from image: $meds');
      for (var med in meds) {
        _addMedication(med['name']);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image processing failed: $e')),
      );
    }
  }

  Future<void> _handleAudioUpload(File audioFile) async {
    try {
      final meds = await ApiService.processAudio(audioFile);
      for (var med in meds) {
        _addMedication(med['name']);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Audio processing failed: $e')),
      );
    }
  }

  void _addMedication(String medication) {
    if (!_selectedMedications.contains(medication)) {
      setState(() => _selectedMedications.add(medication));
      HapticFeedback.heavyImpact();
    } else {
      _showSnack('$medication is already added');
    }
  }

  void _removeMedication(String medication) {
    setState(() => _selectedMedications.remove(medication));
    HapticFeedback.lightImpact();
  }
   void _showVoiceSearch() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => VoiceRecordingWidget(
        onVoiceResult: (File audioFile) => _handleAudioUpload(audioFile),
      ),
    );
  }

  void _showCameraScanner() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => CameraScannerWidget(
        onScanResult: (File imageFile) => _handleImageUpload(imageFile),
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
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
                          results: _interactionResults, // from backend
                          onShowAlternatives: _showAlternatives,
                          onSpeakResults: _speakResults,
                        ),
                      ),
                    ],

                    if (_selectedMedications.length >= 2)
                      ElevatedButton(
                        onPressed:
                            _isLoading ? null : _fetchInteractionsFromBackend,
                        child: _isLoading
                            ? CircularProgressIndicator(color: Colors.white)
                            : Text('Check Drug Interactions'),
                      ),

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
