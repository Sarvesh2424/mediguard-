import 'package:flutter/material.dart';
import '../presentation/medication_list/medication_list.dart';
import '../presentation/voice_assistant/voice_assistant.dart';
import '../presentation/drug_interaction_checker/drug_interaction_checker.dart';
import '../presentation/medical_profile_setup/medical_profile_setup.dart';
import '../presentation/dashboard/dashboard.dart';
import '../presentation/prescription_scanner/prescription_scanner.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String medicationList = '/medication-list';
  static const String voiceAssistant = '/voice-assistant';
  static const String drugInteractionChecker = '/drug-interaction-checker';
  static const String medicalProfileSetup = '/medical-profile-setup';
  static const String dashboard = '/dashboard';
  static const String prescriptionScanner = '/prescription-scanner';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const MedicationList(),
    medicationList: (context) => const MedicationList(),
    voiceAssistant: (context) => const VoiceAssistant(),
    drugInteractionChecker: (context) => const DrugInteractionChecker(),
    medicalProfileSetup: (context) => const MedicalProfileSetup(),
    dashboard: (context) => const Dashboard(),
    prescriptionScanner: (context) => const PrescriptionScanner(),
    // TODO: Add your other routes here
  };
}
