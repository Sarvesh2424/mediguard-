import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mediguard/widgets/custom_bottom_bar.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/emergency_banner_widget.dart';
import './widgets/floating_voice_button_widget.dart';
import './widgets/greeting_header_widget.dart';
import './widgets/medication_summary_widget.dart';
import './widgets/quick_action_card_widget.dart';
import './widgets/recent_activity_widget.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isListening = false;
  bool _showEmergencyAlert = true;
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();
  static const String _pharmacyApiUrl =
      'http://your-backend.com/api/nearest-pharmacies';

  // Mock data for dashboard
  final List<Map<String, dynamic>> _todayMedications = [
    {
      "id": 1,
      "name": "Metformin 500mg",
      "dosage": "1 tablet",
      "time": "8:00 AM",
      "type": "tablet",
      "status": "taken",
    },
    {
      "id": 2,
      "name": "Lisinopril 10mg",
      "dosage": "1 tablet",
      "time": "12:00 PM",
      "type": "tablet",
      "status": "pending",
    },
    {
      "id": 3,
      "name": "Vitamin D3",
      "dosage": "1 capsule",
      "time": "6:00 PM",
      "type": "capsule",
      "status": "pending",
    },
  ];

  final List<Map<String, dynamic>> _recentActivities = [
    {
      "id": 1,
      "type": "medication",
      "title": "Medication Taken",
      "description": "Metformin 500mg taken at 8:00 AM",
      "timestamp": "2 hours ago",
    },
    {
      "id": 2,
      "type": "interaction",
      "title": "Drug Interaction Check",
      "description": "Checked interaction between Aspirin and Warfarin",
      "timestamp": "4 hours ago",
    },
    {
      "id": 3,
      "type": "prescription",
      "title": "Prescription Scanned",
      "description": "New prescription from Dr. Rajesh Kumar added",
      "timestamp": "1 day ago",
    },
    {
      "id": 4,
      "type": "reminder",
      "title": "Reminder Set",
      "description": "Daily reminder for Lisinopril at 12:00 PM",
      "timestamp": "2 days ago",
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<Position?> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Open location settings or show alert
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  Future<List<Map<String, dynamic>>> fetchNearbyPharmacies(
    double latitude, double longitude) async {
  final radius = 10000; // in meters (10km)
  final types = 'pharmacy';

  final url =
      'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=$latitude,$longitude&radius=$radius&type=$types&key=';

  final response = await http.get(Uri.parse(url));
  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    final results = data['results'] as List<dynamic>;

    // Map results to simpler structure
    return results.map((place) {
      return {
        'name': place['name'],
        'vicinity': place['vicinity'],
        'location': place['geometry']['location'],
        'rating': place['rating'] ?? 0,
        'user_ratings_total': place['user_ratings_total'] ?? 0,
      };
    }).toList();
  } else {
    throw Exception('Failed to fetch pharmacies');
  }
}

  Future<void> _onRefresh() async {
    HapticFeedback.lightImpact();
    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        // Refresh data here
      });
    }
  }

  void _handleVoiceAssistant() {
    setState(() {
      _isListening = !_isListening;
    });

    if (_isListening) {
      // Start voice recognition
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _isListening = false;
          });
          Navigator.pushNamed(context, '/voice-assistant');
        }
      });
    }
  }

  void _dismissEmergencyAlert() {
    setState(() {
      _showEmergencyAlert = false;
    });
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    final hour =
        now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'MediGuard',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pushNamed(context, '/medical-profile-setup');
            },
            icon: CustomIconWidget(
              iconName: 'person_outline',
              color: theme.colorScheme.onSurface,
              size: 6.w,
            ),
            tooltip: 'Profile',
          ),
          IconButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              _showNotificationSettings(context);
            },
            icon: CustomIconWidget(
              iconName: 'notifications_outlined',
              color: theme.colorScheme.onSurface,
              size: 6.w,
            ),
            tooltip: 'Notifications',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor:
              theme.colorScheme.onSurface.withValues(alpha: 0.6),
          indicatorColor: theme.colorScheme.primary,
          labelStyle: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w400,
          ),
          tabs: const [
            Tab(text: 'Dashboard'),
            Tab(text: 'Medications'),
            Tab(text: 'Scanner'),
            Tab(text: 'Reminders'),
            Tab(text: 'Profile'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDashboardTab(),
          _buildMedicationsTab(),
          _buildScannerTab(),
          _buildRemindersTab(),
          _buildProfileTab(),
        ],
      ),
      floatingActionButton: FloatingVoiceButtonWidget(
        onPressed: _handleVoiceAssistant,
        isListening: _isListening,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: CustomBottomBar.dashboard(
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

  Widget _buildDashboardTab() {
    return RefreshIndicator(
      key: _refreshIndicatorKey,
      onRefresh: _onRefresh,
      color: Theme.of(context).colorScheme.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emergency Alert Banner
            if (_showEmergencyAlert)
              EmergencyBannerWidget(
                alertMessage:
                    'Potential interaction detected between Aspirin and Warfarin. Please consult your doctor immediately.',
                onViewDetails: () {
                  Navigator.pushNamed(context, '/drug-interaction-checker');
                },
                onDismiss: _dismissEmergencyAlert,
              ),

            // Greeting Header
            GreetingHeaderWidget(
              userName: 'Deva',
              currentDate: _getCurrentDate(),
              currentTime: _getCurrentTime(),
            ),

            SizedBox(height: 3.h),

            // Medication Summary
            MedicationSummaryWidget(
              todayMedications: _todayMedications,
            ),

            SizedBox(height: 3.h),

            // Quick Actions Grid
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),

            SizedBox(height: 2.h),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 3.w,
              mainAxisSpacing: 2.h,
              childAspectRatio: 1.0,
              children: [
                QuickActionCardWidget(
                  title: 'Check Drug Interactions',
                  iconName: 'warning_amber',
                  backgroundColor: const Color(0xFF6C5CE7),
                  iconColor: Colors.white,
                  onTap: () =>
                      Navigator.pushNamed(context, '/drug-interaction-checker'),
                ),
                QuickActionCardWidget(
                  title: 'Scan Prescription',
                  iconName: 'camera_alt',
                  backgroundColor: const Color(0xFF00B894),
                  iconColor: Colors.white,
                  onTap: () =>
                      Navigator.pushNamed(context, '/prescription-scanner'),
                ),
                QuickActionCardWidget(
                  title: 'Find Pharmacy',
                  iconName: 'location_on',
                  backgroundColor: const Color(0xFFFDCB6E),
                  iconColor: Colors.white,
                  onTap: () => _showPharmacyFinder(context),
                ),
                QuickActionCardWidget(
                  title: 'Voice Assistant',
                  iconName: 'mic',
                  backgroundColor: const Color(0xFFE17055),
                  iconColor: Colors.white,
                  onTap: () => Navigator.pushNamed(context, '/voice-assistant'),
                ),
              ],
            ),

            SizedBox(height: 3.h),

            // Recent Activity
            RecentActivityWidget(
              activities: _recentActivities,
            ),

            SizedBox(height: 10.h), // Space for floating action button
          ],
        ),
      ),
    );
  }

  Widget _buildMedicationsTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'medication',
            color: Theme.of(context).colorScheme.primary,
            size: 20.w,
          ),
          SizedBox(height: 2.h),
          Text(
            'Medications',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: 1.h),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/medication-list'),
            child: const Text('View All Medications'),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'camera_alt',
            color: Theme.of(context).colorScheme.primary,
            size: 20.w,
          ),
          SizedBox(height: 2.h),
          Text(
            'Prescription Scanner',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: 1.h),
          ElevatedButton(
            onPressed: () =>
                Navigator.pushNamed(context, '/prescription-scanner'),
            child: const Text('Open Scanner'),
          ),
        ],
      ),
    );
  }

  Widget _buildRemindersTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'notifications',
            color: Theme.of(context).colorScheme.primary,
            size: 20.w,
          ),
          SizedBox(height: 2.h),
          Text(
            'Medication Reminders',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Set up reminders for your medications',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'person',
            color: Theme.of(context).colorScheme.primary,
            size: 20.w,
          ),
          SizedBox(height: 2.h),
          Text(
            'Medical Profile',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: 1.h),
          ElevatedButton(
            onPressed: () =>
                Navigator.pushNamed(context, '/medical-profile-setup'),
            child: const Text('Setup Profile'),
          ),
        ],
      ),
    );
  }

  void _showNotificationSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Notification Settings',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 2.h),
            SwitchListTile(
              title: const Text('Medication Reminders'),
              subtitle:
                  const Text('Get notified when it\'s time to take medication'),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              title: const Text('Drug Interaction Alerts'),
              subtitle:
                  const Text('Receive alerts for potential drug interactions'),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              title: const Text('Prescription Refill Reminders'),
              subtitle:
                  const Text('Get reminded when prescriptions need refilling'),
              value: false,
              onChanged: (value) {},
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _showPharmacyFinder(BuildContext context) async {
    final Position? pos = await _determinePosition();
    if (pos == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Could not get location. Please enable location services.')),
      );
      return;
    }

    List<Map<String, dynamic>> pharmacies = [];
    try {
      pharmacies = await fetchNearbyPharmacies(pos.latitude, pos.longitude);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching pharmacies: $e')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 70.h,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        padding: EdgeInsets.all(4.w),
        child: Column(
          children: [
            Container(
              width: 40.w,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Nearby Pharmacies',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 12),
            Expanded(
              child: pharmacies.isEmpty
                  ? Center(child: Text('No pharmacies found nearby'))
                  : ListView.builder(
                      itemCount: pharmacies.length,
                      itemBuilder: (context, index) {
                        final pharmacy = pharmacies[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 1.h),
                          child: ListTile(
                            leading: Container(
                              padding: EdgeInsets.all(2.w),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: CustomIconWidget(
                                iconName: 'local_pharmacy',
                                color: Theme.of(context).colorScheme.primary,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              pharmacy['name'] ?? 'Unknown',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            subtitle: Row(
                              children: [
                                CustomIconWidget(
                                  iconName: 'location_on',
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.6),
                                  size: 16,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  '${pharmacy['distance'] ?? '-'}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                            trailing: Icon(Icons.directions,
                                color: Theme.of(context).colorScheme.primary),
                            onTap: () {
                              HapticFeedback.lightImpact();
                              // Implement navigation or open maps here with pharmacy info
                              Navigator.pop(context);
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
