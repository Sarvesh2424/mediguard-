import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/allergies_step_widget.dart';
import './widgets/basic_info_step_widget.dart';
import './widgets/knowledge_level_step_widget.dart';
import './widgets/medications_step_widget.dart';
import './widgets/navigation_buttons_widget.dart';
import './widgets/step_indicator_widget.dart';

class MedicalProfileSetup extends StatefulWidget {
  const MedicalProfileSetup({super.key});

  @override
  State<MedicalProfileSetup> createState() => _MedicalProfileSetupState();
}

class _MedicalProfileSetupState extends State<MedicalProfileSetup>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  int _currentStep = 1;
  final int _totalSteps = 4;

  Map<String, dynamic> _profileData = {
    'age': null,
    'weight': null,
    'gender': '',
    'knowledgeLevel': '',
    'medications': <String>[],
    'allergies': <String>[],
    'chronicConditions': <String>[],
    'setupDate': DateTime.now().toIso8601String(),
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _updateProfileData(Map<String, dynamic> newData) {
    setState(() {
      _profileData.addAll(newData);
    });
  }

  void _nextStep() {
    if (_currentStep < _totalSteps) {
      HapticFeedback.lightImpact();
      setState(() {
        _currentStep++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 1) {
      HapticFeedback.lightImpact();
      setState(() {
        _currentStep--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skipStep() {
    if (_currentStep < _totalSteps && _currentStep != 4) {
      // Can't skip allergies step
      HapticFeedback.lightImpact();
      _nextStep();
    }
  }

  bool _canProceedFromCurrentStep() {
    switch (_currentStep) {
      case 1: // Basic Info
        return _profileData['age'] != null &&
            _profileData['age'] > 0 &&
            _profileData['weight'] != null &&
            _profileData['weight'] > 0 &&
            _profileData['gender']?.isNotEmpty == true;
      case 2: // Knowledge Level
        return _profileData['knowledgeLevel']?.isNotEmpty == true;
      case 3: // Medications
        return true; // Optional step
      case 4: // Allergies
        return true; // Optional but important
      default:
        return false;
    }
  }

  void _completeSetup() async {
    HapticFeedback.mediumImpact();

    // Show completion animation
    await _showCompletionAnimation();

    // Save profile data (in real app, this would be encrypted and stored securely)
    await _saveProfileData();

    // Navigate to dashboard
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/dashboard',
        (Route<dynamic> route) => false,
      );
    }
  }

  Future<void> _showCompletionAnimation() async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        content: Container(
          padding: EdgeInsets.all(6.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(4.w),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 800),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Container(
                      width: 20.w,
                      height: 20.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.lightTheme.colorScheme.primary
                            .withValues(alpha: 0.1),
                      ),
                      child: Center(
                        child: CustomIconWidget(
                          iconName: 'check_circle',
                          size: 12.w,
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 3.h),
              Text(
                'Profile Setup Complete!',
                style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 1.h),
              Text(
                'Your medical profile has been created securely. You can now access personalized medication guidance.',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfileData() async {
    // Simulate secure data storage
    await Future.delayed(const Duration(milliseconds: 1500));

    // In a real app, this would:
    // 1. Encrypt sensitive medical data
    // 2. Store locally with secure storage
    // 3. Optionally sync with secure cloud storage
    // 4. Follow medical data privacy standards (HIPAA, etc.)

    print('Profile data saved securely: $_profileData');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        elevation: 0,
        leading: _currentStep > 1
            ? IconButton(
                onPressed: _previousStep,
                icon: CustomIconWidget(
                  iconName: 'arrow_back_ios',
                  size: 6.w,
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                ),
              )
            : null,
        title: Text(
          'MediGuard Setup',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            // Step Indicator
            StepIndicatorWidget(
              currentStep: _currentStep,
              totalSteps: _totalSteps,
            ),

            // Page Content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  // Step 1: Basic Information
                  BasicInfoStepWidget(
                    data: _profileData,
                    onDataChanged: _updateProfileData,
                  ),

                  // Step 2: Knowledge Level
                  KnowledgeLevelStepWidget(
                    data: _profileData,
                    onDataChanged: _updateProfileData,
                  ),

                  // Step 3: Current Medications
                  MedicationsStepWidget(
                    data: _profileData,
                    onDataChanged: _updateProfileData,
                  ),

                  // Step 4: Allergies & Conditions
                  AllergiesStepWidget(
                    data: _profileData,
                    onDataChanged: _updateProfileData,
                  ),
                ],
              ),
            ),

            // Navigation Buttons
            NavigationButtonsWidget(
              currentStep: _currentStep,
              totalSteps: _totalSteps,
              canProceed: _canProceedFromCurrentStep(),
              onPrevious: _currentStep > 1 ? _previousStep : null,
              onNext: _currentStep < _totalSteps ? _nextStep : null,
              onSkip: _currentStep < _totalSteps && _currentStep != 4
                  ? _skipStep
                  : null,
              onComplete: _currentStep == _totalSteps ? _completeSetup : null,
            ),
          ],
        ),
      ),
    );
  }
}
