import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Custom AppBar widget for medical applications implementing Clinical Minimalism design.
/// Provides consistent navigation and branding across all medical screens.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// The title to display in the app bar
  final String title;

  /// Whether to show the back button (defaults to true when there's a previous route)
  final bool showBackButton;

  /// Custom leading widget (overrides back button if provided)
  final Widget? leading;

  /// List of action widgets to display on the right side
  final List<Widget>? actions;

  /// Whether to show elevation shadow
  final bool showElevation;

  /// Custom background color (defaults to theme primary color)
  final Color? backgroundColor;

  /// Custom foreground color for text and icons
  final Color? foregroundColor;

  /// Whether to center the title
  final bool centerTitle;

  /// Custom bottom widget (typically used for tabs)
  final PreferredSizeWidget? bottom;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.leading,
    this.actions,
    this.showElevation = true,
    this.backgroundColor,
    this.foregroundColor,
    this.centerTitle = true,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Determine if we should show back button
    final bool canPop = Navigator.of(context).canPop();
    final bool shouldShowBack = showBackButton && canPop && leading == null;

    return AppBar(
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: foregroundColor ?? colorScheme.onSurface,
        ),
      ),
      centerTitle: centerTitle,
      backgroundColor: backgroundColor ?? colorScheme.surface,
      foregroundColor: foregroundColor ?? colorScheme.onSurface,
      elevation: showElevation ? 2.0 : 0.0,
      shadowColor: colorScheme.shadow,
      surfaceTintColor: Colors.transparent,
      leading: leading ?? (shouldShowBack ? _buildBackButton(context) : null),
      actions: actions,
      bottom: bottom,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: theme.brightness == Brightness.light
            ? Brightness.dark
            : Brightness.light,
        statusBarBrightness: theme.brightness,
      ),
    );
  }

  /// Builds the back button with medical app styling
  Widget _buildBackButton(BuildContext context) {
    return IconButton(
      onPressed: () {
        // Provide haptic feedback for medical precision
        HapticFeedback.lightImpact();
        Navigator.of(context).pop();
      },
      icon: const Icon(Icons.arrow_back_ios_new),
      tooltip: 'Back',
      splashRadius: 24,
    );
  }

  @override
  Size get preferredSize {
    double height = kToolbarHeight;
    if (bottom != null) {
      height += bottom!.preferredSize.height;
    }
    return Size.fromHeight(height);
  }

  /// Factory constructor for medical profile setup screen
  factory CustomAppBar.medicalProfile({
    List<Widget>? actions,
  }) {
    return CustomAppBar(
      title: 'Medical Profile',
      actions: actions ??
          [
            Builder(
              builder: (context) => IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.pushNamed(context, '/dashboard');
                },
                icon: const Icon(Icons.home_outlined),
                tooltip: 'Home',
              ),
            ),
          ],
    );
  }

  /// Factory constructor for dashboard screen
  factory CustomAppBar.dashboard({
    List<Widget>? actions,
  }) {
    return CustomAppBar(
      title: 'MedAssist Dashboard',
      showBackButton: false,
      actions: actions ??
          [
            Builder(
              builder: (context) => IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.pushNamed(context, '/medical-profile-setup');
                },
                icon: const Icon(Icons.person_outline),
                tooltip: 'Profile',
              ),
            ),
            Builder(
              builder: (context) => IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  // Show emergency contacts or quick actions
                  _showEmergencyActions(context);
                },
                icon: const Icon(Icons.emergency),
                tooltip: 'Emergency',
              ),
            ),
          ],
    );
  }

  /// Factory constructor for drug interaction checker
  factory CustomAppBar.drugChecker({
    List<Widget>? actions,
  }) {
    return CustomAppBar(
      title: 'Drug Interactions',
      actions: actions ??
          [
            Builder(
              builder: (context) => IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.pushNamed(context, '/voice-assistant');
                },
                icon: const Icon(Icons.mic_outlined),
                tooltip: 'Voice Search',
              ),
            ),
          ],
    );
  }

  /// Factory constructor for prescription scanner
  factory CustomAppBar.prescriptionScanner({
    List<Widget>? actions,
  }) {
    return CustomAppBar(
      title: 'Scan Prescription',
      actions: actions ??
          [
            Builder(
              builder: (context) => IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.pushNamed(context, '/medication-list');
                },
                icon: const Icon(Icons.list_alt_outlined),
                tooltip: 'Medication List',
              ),
            ),
          ],
    );
  }

  /// Factory constructor for medication list
  factory CustomAppBar.medicationList({
    List<Widget>? actions,
  }) {
    return CustomAppBar(
      title: 'My Medications',
      actions: actions ??
          [
            Builder(
              builder: (context) => IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.pushNamed(context, '/prescription-scanner');
                },
                icon: const Icon(Icons.add_a_photo_outlined),
                tooltip: 'Add Medication',
              ),
            ),
            Builder(
              builder: (context) => IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.pushNamed(context, '/drug-interaction-checker');
                },
                icon: const Icon(Icons.warning_amber_outlined),
                tooltip: 'Check Interactions',
              ),
            ),
          ],
    );
  }

  /// Factory constructor for voice assistant
  factory CustomAppBar.voiceAssistant({
    List<Widget>? actions,
  }) {
    return CustomAppBar(
      title: 'Voice Assistant',
      actions: actions ??
          [
            Builder(
              builder: (context) => IconButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.pushNamed(context, '/dashboard');
                },
                icon: const Icon(Icons.dashboard_outlined),
                tooltip: 'Dashboard',
              ),
            ),
          ],
    );
  }

  /// Shows emergency actions bottom sheet
  static void _showEmergencyActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Emergency Actions',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: Icon(
                Icons.local_hospital,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                'Emergency Contacts',
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                'Call emergency services or contacts',
                style: GoogleFonts.inter(fontSize: 12),
              ),
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.pop(context);
                // Handle emergency contacts
              },
            ),
            ListTile(
              leading: Icon(
                Icons.medication,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                'Critical Medications',
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                'View emergency medication info',
                style: GoogleFonts.inter(fontSize: 12),
              ),
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.pop(context);
                Navigator.pushNamed(context, '/medication-list');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
