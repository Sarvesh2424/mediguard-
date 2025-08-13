import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/camera_overlay_widget.dart';
import './widgets/capture_button_widget.dart';
import './widgets/ocr_detection_widget.dart';
import './widgets/prescription_review_widget.dart';

/// Prescription Scanner screen with intelligent OCR processing and drug interaction analysis
class PrescriptionScanner extends StatefulWidget {
  const PrescriptionScanner({super.key});

  @override
  State<PrescriptionScanner> createState() => _PrescriptionScannerState();
}

class _PrescriptionScannerState extends State<PrescriptionScanner>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  // Camera controllers and state
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _isFlashOn = false;
  bool _isProcessing = false;
  bool _isAutoCapture = false;

  // OCR and image processing
  XFile? _capturedImage;
  List<Map<String, dynamic>> _detectedTexts = [];
  List<Map<String, dynamic>> _extractedMedications = [];
  bool _showOcrOverlay = false;
  String _ocrStatus = '';
  double _ocrProgress = 0.0;

  // UI state
  bool _showReviewSheet = false;
  late AnimationController _successAnimationController;
  late Animation<double> _successScaleAnimation;

  // Mock extracted medications data
  final List<Map<String, dynamic>> _mockExtractedMedications = [
    {
      "id": 1,
      "name": "Metformin",
      "dosage": "500mg",
      "frequency": "Twice daily",
      "duration": "30 days",
      "instructions": "Take with meals",
      "confidence": 0.95,
      "hasInteraction": false,
      "allergyWarning": false,
      "verificationStatus": "verified",
    },
    {
      "id": 2,
      "name": "Lisinopril",
      "dosage": "10mg",
      "frequency": "Once daily",
      "duration": "30 days",
      "instructions": "Take in morning",
      "confidence": 0.88,
      "hasInteraction": true,
      "allergyWarning": false,
      "verificationStatus": "needs_review",
    },
    {
      "id": 3,
      "name": "Aspirin",
      "dosage": "81mg",
      "frequency": "Once daily",
      "duration": "Ongoing",
      "instructions": "Take with food",
      "confidence": 0.92,
      "hasInteraction": false,
      "allergyWarning": true,
      "verificationStatus": "verified",
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeAnimations();
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _successAnimationController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _cameraController;
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  void _initializeAnimations() {
    _successAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _successScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _successAnimationController,
      curve: Curves.elasticOut,
    ));
  }

  Future<void> _initializeCamera() async {
    try {
      // Request camera permission
      if (!await _requestCameraPermission()) {
        _showPermissionDeniedDialog();
        return;
      }

      // Get available cameras
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        _showNoCameraDialog();
        return;
      }

      // Select appropriate camera
      final camera = kIsWeb
          ? _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras.first,
            )
          : _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.back,
              orElse: () => _cameras.first,
            );

      // Initialize camera controller
      _cameraController = CameraController(
        camera,
        kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      // Apply camera settings
      await _applyCameraSettings();

      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Camera initialization error: $e');
      if (mounted) {
        _showCameraErrorDialog();
      }
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true; // Browser handles permissions

    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<void> _applyCameraSettings() async {
    if (_cameraController == null) return;

    try {
      await _cameraController!.setFocusMode(FocusMode.auto);
      if (!kIsWeb) {
        await _cameraController!.setFlashMode(FlashMode.auto);
      }
    } catch (e) {
      debugPrint('Camera settings error: $e');
    }
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null || kIsWeb) return;

    try {
      final newFlashMode = _isFlashOn ? FlashMode.off : FlashMode.torch;
      await _cameraController!.setFlashMode(newFlashMode);
      setState(() {
        _isFlashOn = !_isFlashOn;
      });
    } catch (e) {
      debugPrint('Flash toggle error: $e');
    }
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null || _isProcessing) return;

    setState(() {
      _isProcessing = true;
      _ocrStatus = 'Capturing image...';
      _ocrProgress = 0.1;
    });

    try {
      final XFile photo = await _cameraController!.takePicture();
      setState(() {
        _capturedImage = photo;
        _ocrStatus = 'Processing image...';
        _ocrProgress = 0.3;
      });

      // Process the captured image
      await _processImage(photo);

      // Show success animation
      _successAnimationController.forward();

      // Play success haptic feedback
      HapticFeedback.heavyImpact();
    } catch (e) {
      debugPrint('Photo capture error: $e');
      _showCaptureErrorDialog();
    } finally {
      setState(() {
        _isProcessing = false;
        _ocrProgress = 0.0;
      });
    }
  }

  Future<void> _selectFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _capturedImage = image;
          _isProcessing = true;
          _ocrStatus = 'Processing selected image...';
          _ocrProgress = 0.2;
        });

        await _processImage(image);
        _successAnimationController.forward();
        HapticFeedback.mediumImpact();
      }
    } catch (e) {
      debugPrint('Gallery selection error: $e');
    } finally {
      setState(() {
        _isProcessing = false;
        _ocrProgress = 0.0;
      });
    }
  }

  Future<void> _processImage(XFile image) async {
    try {
      setState(() {
        _ocrStatus = 'Extracting text...';
        _ocrProgress = 0.5;
      });

      // Simulate OCR processing
      await Future.delayed(const Duration(seconds: 2));

      // Mock OCR results
      _detectedTexts = [
        {
          "text": "Metformin 500mg",
          "confidence": 0.95,
          "bounds": {"left": 0.1, "top": 0.2, "width": 0.3, "height": 0.05},
        },
        {
          "text": "Twice daily",
          "confidence": 0.88,
          "bounds": {"left": 0.1, "top": 0.3, "width": 0.2, "height": 0.04},
        },
        {
          "text": "Lisinopril 10mg",
          "confidence": 0.92,
          "bounds": {"left": 0.1, "top": 0.4, "width": 0.28, "height": 0.05},
        },
      ];

      setState(() {
        _ocrStatus = 'Analyzing medications...';
        _ocrProgress = 0.8;
        _showOcrOverlay = true;
      });

      await Future.delayed(const Duration(seconds: 1));

      // Extract medications from OCR results
      _extractedMedications = List.from(_mockExtractedMedications);

      setState(() {
        _ocrStatus = 'Analysis complete';
        _ocrProgress = 1.0;
        _showReviewSheet = true;
      });

      await Future.delayed(const Duration(milliseconds: 500));

      setState(() {
        _showOcrOverlay = false;
      });
    } catch (e) {
      debugPrint('Image processing error: $e');
      _showProcessingErrorDialog();
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'camera_alt',
              color: AppTheme.errorLight,
              size: 6.w,
            ),
            SizedBox(width: 2.w),
            Text('Camera Permission Required'),
          ],
        ),
        content: Text(
          'MediGuard needs camera access to scan prescriptions. Please enable camera permission in your device settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showNoCameraDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('No Camera Available'),
        content: Text('No camera was detected on this device.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showCameraErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Camera Error'),
        content: Text('Unable to initialize camera. Please try again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _initializeCamera();
            },
            child: Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showCaptureErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Capture Failed'),
        content: Text('Failed to capture image. Please try again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showProcessingErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Processing Failed'),
        content: Text(
            'Failed to process the image. Please try again with better lighting.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _retakePhoto() {
    setState(() {
      _capturedImage = null;
      _extractedMedications.clear();
      _detectedTexts.clear();
      _showReviewSheet = false;
      _showOcrOverlay = false;
    });
    _successAnimationController.reset();
  }

  void _savePrescription() {
    // Implement save functionality
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Prescription saved successfully'),
        backgroundColor: AppTheme.successLight,
      ),
    );
  }

  void _addToMedicationList() {
    // Navigate to medication list with extracted medications
    Navigator.pushNamed(context, '/medication-list');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            '${_extractedMedications.length} medications added to your list'),
        backgroundColor: AppTheme.successLight,
      ),
    );
  }

  void _onMedicationsUpdated(List<Map<String, dynamic>> updatedMedications) {
    setState(() {
      _extractedMedications = updatedMedications;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: CustomAppBar.prescriptionScanner(),
      body: Stack(
        children: [
          // Camera preview
          if (_isCameraInitialized && _cameraController != null)
            Positioned.fill(
              child: CameraPreview(_cameraController!),
            )
          else
            Positioned.fill(
              child: Container(
                color: Colors.black,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 12.w,
                        height: 12.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppTheme.accentLight,
                          ),
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        'Initializing Camera...',
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Camera overlay with frame and controls
          if (_isCameraInitialized && !_showReviewSheet)
            CameraOverlayWidget(
              isFlashOn: _isFlashOn,
              onFlashToggle: _toggleFlash,
              onGalleryTap: _selectFromGallery,
              onCloseTap: () => Navigator.pop(context),
              showGuides: !_isProcessing,
            ),

          // OCR detection overlay
          if (_showOcrOverlay && _capturedImage != null)
            Positioned.fill(
              child: OcrDetectionWidget(
                detectedTexts: _detectedTexts,
                showBoundingBoxes: true,
                imageWidth: MediaQuery.of(context).size.width,
                imageHeight: MediaQuery.of(context).size.height * 0.6,
              ),
            ),

          // OCR processing status
          if (_isProcessing)
            Positioned(
              top: 15.h,
              left: 4.w,
              right: 4.w,
              child: OcrProcessingStatusWidget(
                isProcessing: _isProcessing,
                statusMessage: _ocrStatus,
                progress: _ocrProgress,
              ),
            ),

          // Capture button
          if (_isCameraInitialized && !_showReviewSheet)
            Positioned(
              bottom: 8.h,
              left: 0,
              right: 0,
              child: CaptureButtonWidget(
                onCapture: _capturePhoto,
                isProcessing: _isProcessing,
                isAutoCapture: _isAutoCapture,
              ),
            ),

          // Success animation overlay
          if (_successAnimationController.isAnimating)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _successScaleAnimation,
                builder: (context, child) {
                  return Container(
                    color: Colors.black.withValues(alpha: 0.5),
                    child: Center(
                      child: Transform.scale(
                        scale: _successScaleAnimation.value,
                        child: Container(
                          width: 20.w,
                          height: 20.w,
                          decoration: BoxDecoration(
                            color: AppTheme.successLight,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: CustomIconWidget(
                              iconName: 'check',
                              color: Colors.white,
                              size: 10.w,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

          // Prescription review bottom sheet
          if (_showReviewSheet)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: PrescriptionReviewWidget(
                extractedMedications: _extractedMedications,
                onSave: _savePrescription,
                onRetake: _retakePhoto,
                onAddToMedicationList: _addToMedicationList,
                onMedicationsUpdated: _onMedicationsUpdated,
              ),
            ),
        ],
      ),
      bottomNavigationBar:
          _showReviewSheet ? null : CustomBottomBar.prescriptionScanner(),
    );
  }
}
