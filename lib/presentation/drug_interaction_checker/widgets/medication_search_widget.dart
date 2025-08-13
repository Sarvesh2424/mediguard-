import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_icon_widget.dart';

class MedicationSearchWidget extends StatefulWidget {
  final Function(String) onMedicationAdded;
  final VoidCallback onVoiceSearch;
  final VoidCallback onCameraScan;

  const MedicationSearchWidget({
    super.key,
    required this.onMedicationAdded,
    required this.onVoiceSearch,
    required this.onCameraScan,
  });

  @override
  State<MedicationSearchWidget> createState() => _MedicationSearchWidgetState();
}

class _MedicationSearchWidgetState extends State<MedicationSearchWidget> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSuggestions = false;
  String _searchQuery = '';

  // Mock medication database with multilingual support
  final List<Map<String, dynamic>> _medicationDatabase = [
    {
      "name": "Paracetamol",
      "alternatives": ["Acetaminophen", "Tylenol", "Crocin"],
      "category": "Pain Relief",
      "languages": {
        "tamil": "பாராசிட்டமால்",
        "telugu": "పారాసిటమాల్",
        "hindi": "पैरासिटामोल",
        "malayalam": "പാരാസെറ്റമോൾ"
      }
    },
    {
      "name": "Aspirin",
      "alternatives": ["Disprin", "Ecosprin"],
      "category": "Blood Thinner",
      "languages": {
        "tamil": "ஆஸ்பிரின்",
        "telugu": "ఆస్పిరిన్",
        "hindi": "एस्पिरिन",
        "malayalam": "ആസ്പിരിൻ"
      }
    },
    {
      "name": "Metformin",
      "alternatives": ["Glucophage", "Glycomet"],
      "category": "Diabetes",
      "languages": {
        "tamil": "மெட்ஃபார்மின்",
        "telugu": "మెట్ఫార్మిన్",
        "hindi": "मेटफॉर्मिन",
        "malayalam": "മെറ്റ്ഫോർമിൻ"
      }
    },
    {
      "name": "Amlodipine",
      "alternatives": ["Norvasc", "Amlong"],
      "category": "Blood Pressure",
      "languages": {
        "tamil": "அம்லோடிபைன்",
        "telugu": "అమ్లోడిపైన్",
        "hindi": "एम्लोडिपाइन",
        "malayalam": "അംലോഡിപൈൻ"
      }
    },
    {
      "name": "Omeprazole",
      "alternatives": ["Prilosec", "Omez"],
      "category": "Acid Reducer",
      "languages": {
        "tamil": "ஓமெப்ராசோல்",
        "telugu": "ఒమెప్రజోల్",
        "hindi": "ओमेप्राज़ोल",
        "malayalam": "ഒമെപ്രാസോൾ"
      }
    },
    {
      "name": "Atorvastatin",
      "alternatives": ["Lipitor", "Atorlip"],
      "category": "Cholesterol",
      "languages": {
        "tamil": "அடோர்வாஸ்டாடின்",
        "telugu": "అటోర్వాస్టాటిన్",
        "hindi": "एटोर्वास्टेटिन",
        "malayalam": "അറ്റോർവാസ്റ്റാറ്റിൻ"
      }
    },
    {
      "name": "Losartan",
      "alternatives": ["Cozaar", "Losar"],
      "category": "Blood Pressure",
      "languages": {
        "tamil": "லோசார்டன்",
        "telugu": "లోసార్టన్",
        "hindi": "लोसार्टन",
        "malayalam": "ലോസാർട്ടൻ"
      }
    },
    {
      "name": "Warfarin",
      "alternatives": ["Coumadin", "Warf"],
      "category": "Blood Thinner",
      "languages": {
        "tamil": "வார்ஃபரின்",
        "telugu": "వార్ఫరిన్",
        "hindi": "वार्फरिन",
        "malayalam": "വാർഫാരിൻ"
      }
    }
  ];

  List<Map<String, dynamic>> get _filteredMedications {
    if (_searchQuery.isEmpty) return [];

    return _medicationDatabase
        .where((med) {
          final name = (med["name"] as String).toLowerCase();
          final alternatives = (med["alternatives"] as List)
              .map((alt) => alt.toString().toLowerCase())
              .toList();
          final query = _searchQuery.toLowerCase();

          // Check main name and alternatives
          if (name.contains(query) ||
              alternatives.any((alt) => alt.contains(query))) {
            return true;
          }

          // Check regional language names
          final languages = med["languages"] as Map<String, dynamic>;
          return languages.values.any(
              (langName) => langName.toString().toLowerCase().contains(query));
        })
        .take(5)
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _addMedication(String medicationName) {
    if (medicationName.trim().isNotEmpty) {
      widget.onMedicationAdded(medicationName.trim());
      _searchController.clear();
      setState(() {
        _searchQuery = '';
        _showSuggestions = false;
      });
      _searchFocusNode.unfocus();
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search input row
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  decoration: InputDecoration(
                    hintText: 'Search medications...',
                    hintStyle: TextStyle(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontSize: 14.sp,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 1.h,
                    ),
                  ),
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                      _showSuggestions = value.isNotEmpty;
                    });
                  },
                  onSubmitted: _addMedication,
                ),
              ),
              SizedBox(width: 2.w),
              // Voice search button
              InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onVoiceSearch();
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: 'mic',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 20,
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              // Camera scan button
              InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onCameraScan();
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.secondary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: 'camera_alt',
                    color: AppTheme.lightTheme.colorScheme.secondary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),

          // Suggestions dropdown
          if (_showSuggestions && _filteredMedications.isNotEmpty) ...[
            SizedBox(height: 1.h),
            Container(
              constraints: BoxConstraints(maxHeight: 25.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.2),
                ),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _filteredMedications.length,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.1),
                ),
                itemBuilder: (context, index) {
                  final medication = _filteredMedications[index];
                  return ListTile(
                    dense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                    title: Text(
                      medication["name"] as String,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.lightTheme.colorScheme.onSurface,
                      ),
                    ),
                    subtitle: Text(
                      medication["category"] as String,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: CustomIconWidget(
                      iconName: 'add_circle_outline',
                      color: AppTheme.lightTheme.colorScheme.primary,
                      size: 20,
                    ),
                    onTap: () => _addMedication(medication["name"] as String),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}