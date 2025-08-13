import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Navigation item data for the medical app bottom navigation
class NavigationItem {
  final String route;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String tooltip;

  const NavigationItem({
    required this.route,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.tooltip,
  });
}

/// Custom Bottom Navigation Bar for medical applications implementing Clinical Minimalism.
/// Provides thumb-accessible navigation for critical medical functions.
class CustomBottomBar extends StatelessWidget {
  /// Current active route to highlight the appropriate tab
  final String currentRoute;

  /// Callback when a navigation item is tapped
  final Function(String route)? onTap;

  /// Whether to show labels on navigation items
  final bool showLabels;

  /// Custom background color
  final Color? backgroundColor;

  /// Custom selected item color
  final Color? selectedItemColor;

  /// Custom unselected item color
  final Color? unselectedItemColor;

  const CustomBottomBar({
    super.key,
    required this.currentRoute,
    this.onTap,
    this.showLabels = true,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
  });

  /// Medical app navigation items optimized for healthcare workflows
  static const List<NavigationItem> _navigationItems = [
    NavigationItem(
      route: '/dashboard',
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard,
      label: 'Dashboard',
      tooltip: 'Medical Dashboard',
    ),
    NavigationItem(
      route: '/medication-list',
      icon: Icons.medication_outlined,
      activeIcon: Icons.medication,
      label: 'Medications',
      tooltip: 'My Medications',
    ),
    NavigationItem(
      route: '/drug-interaction-checker',
      icon: Icons.warning_amber_outlined,
      activeIcon: Icons.warning_amber,
      label: 'Interactions',
      tooltip: 'Drug Interaction Checker',
    ),
    NavigationItem(
      route: '/prescription-scanner',
      icon: Icons.camera_alt_outlined,
      activeIcon: Icons.camera_alt,
      label: 'Scanner',
      tooltip: 'Prescription Scanner',
    ),
    NavigationItem(
      route: '/voice-assistant',
      icon: Icons.mic_outlined,
      activeIcon: Icons.mic,
      label: 'Voice',
      tooltip: 'Voice Assistant',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Find current index based on route
    int currentIndex = _navigationItems.indexWhere(
      (item) => item.route == currentRoute,
    );

    // Default to dashboard if route not found
    if (currentIndex == -1) currentIndex = 0;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _navigationItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isSelected = index == currentIndex;

              return _buildNavigationItem(
                context,
                item,
                isSelected,
                () => _handleNavigation(context, item.route),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  /// Builds individual navigation item with medical app styling
  Widget _buildNavigationItem(
    BuildContext context,
    NavigationItem item,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final Color itemColor = isSelected
        ? (selectedItemColor ?? colorScheme.primary)
        : (unselectedItemColor ?? colorScheme.onSurface.withValues(alpha: 0.6));

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          splashColor: colorScheme.primary.withValues(alpha: 0.1),
          highlightColor: colorScheme.primary.withValues(alpha: 0.05),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon with selection indicator
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: isSelected
                      ? BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        )
                      : null,
                  child: Icon(
                    isSelected ? item.activeIcon : item.icon,
                    color: itemColor,
                    size: 24,
                  ),
                ),

                // Label (if enabled)
                if (showLabels) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: itemColor,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Handles navigation with haptic feedback and route management
  void _handleNavigation(BuildContext context, String route) {
    // Provide haptic feedback for medical precision
    HapticFeedback.lightImpact();

    // Don't navigate if already on the same route
    if (currentRoute == route) return;

    // Use custom callback if provided, otherwise use Navigator
    if (onTap != null) {
      onTap!(route);
    } else {
      // Navigate to the selected route
      Navigator.pushNamedAndRemoveUntil(
        context,
        route,
        (Route<dynamic> route) => false,
      );
    }
  }

  /// Factory constructor for dashboard screen
  factory CustomBottomBar.dashboard({
    Function(String route)? onTap,
    bool showLabels = true,
  }) {
    return CustomBottomBar(
      currentRoute: '/dashboard',
      onTap: onTap,
      showLabels: showLabels,
    );
  }

  /// Factory constructor for medication list screen
  factory CustomBottomBar.medicationList({
    Function(String route)? onTap,
    bool showLabels = true,
  }) {
    return CustomBottomBar(
      currentRoute: '/medication-list',
      onTap: onTap,
      showLabels: showLabels,
    );
  }

  /// Factory constructor for drug interaction checker screen
  factory CustomBottomBar.drugChecker({
    Function(String route)? onTap,
    bool showLabels = true,
  }) {
    return CustomBottomBar(
      currentRoute: '/drug-interaction-checker',
      onTap: onTap,
      showLabels: showLabels,
    );
  }

  /// Factory constructor for prescription scanner screen
  factory CustomBottomBar.prescriptionScanner({
    Function(String route)? onTap,
    bool showLabels = true,
  }) {
    return CustomBottomBar(
      currentRoute: '/prescription-scanner',
      onTap: onTap,
      showLabels: showLabels,
    );
  }

  /// Factory constructor for voice assistant screen
  factory CustomBottomBar.voiceAssistant({
    Function(String route)? onTap,
    bool showLabels = true,
  }) {
    return CustomBottomBar(
      currentRoute: '/voice-assistant',
      onTap: onTap,
      showLabels: showLabels,
    );
  }

  /// Factory constructor for medical profile setup screen
  factory CustomBottomBar.medicalProfile({
    Function(String route)? onTap,
    bool showLabels = true,
  }) {
    return CustomBottomBar(
      currentRoute: '/medical-profile-setup',
      onTap: onTap,
      showLabels: showLabels,
    );
  }
}
