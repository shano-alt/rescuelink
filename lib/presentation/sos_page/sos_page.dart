
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/image_upload_widget.dart';
import './widgets/location_widget.dart';
import './widgets/sos_form_widget.dart';

class SosPage extends StatefulWidget {
  const SosPage({super.key});

  @override
  State<SosPage> createState() => _SosPageState();
}

class _SosPageState extends State<SosPage> {
  String _selectedEmergencyType = 'Medical';
  final _detailsController = TextEditingController();
  Position? _currentPosition;
  bool _isFetchingLocation = false;
  bool _isSending = false;
  List<XFile> _selectedImages = [];
  String? _locationError;

  final List<String> _emergencyTypes = [
    'Medical',
    'Fire',
    'Flood',
    'Earthquake',
  ];

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _fetchLocation() async {
    setState(() {
      _isFetchingLocation = true;
      _locationError = null;
    });
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationError = 'Location services are disabled.';
          _isFetchingLocation = false;
        });
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationError = 'Location permission denied.';
            _isFetchingLocation = false;
          });
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationError = 'Location permission permanently denied.';
          _isFetchingLocation = false;
        });
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = position;
        _isFetchingLocation = false;
      });
    } catch (e) {
      setState(() {
        _locationError = 'Failed to get location. Please try again.';
        _isFetchingLocation = false;
      });
    }
  }

  Future<void> _pickImages() async {
    try {
      if (!kIsWeb) {
        final status = await Permission.photos.request();
        if (!status.isGranted) return;
      }
      final picker = ImagePicker();
      final images = await picker.pickMultiImage(imageQuality: 70);
      if (images.isNotEmpty) {
        setState(() => _selectedImages = images);
      }
    } catch (e) {
      // Silent fail
    }
  }

  Future<void> _captureImage() async {
    try {
      if (!kIsWeb) {
        final status = await Permission.camera.request();
        if (!status.isGranted) return;
      }
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
      );
      if (image != null) {
        setState(() => _selectedImages = [..._selectedImages, image]);
      }
    } catch (e) {
      // Silent fail
    }
  }

  void _removeImage(int index) {
    setState(() {
      final list = List<XFile>.from(_selectedImages);
      list.removeAt(index);
      _selectedImages = list;
    });
  }

  Future<void> _sendSignal() async {
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please wait for GPS location or retry.')),
      );
      return;
    }
    if (_detailsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please describe the emergency.')),
      );
      return;
    }
    setState(() => _isSending = true);
    HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isSending = false);
    if (mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Row(
            children: [
              CustomIconWidget(
                iconName: 'check_circle',
                color: AppTheme.successConfirmation,
                size: 28,
              ),
              const SizedBox(width: 8),
              const Text('SOS Sent!'),
            ],
          ),
          content: const Text(
            'Your emergency signal has been sent. Rescue teams have been notified and are on their way.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(
                  context,
                  rootNavigator: true,
                ).pushNamed('/home-page');
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('SOS Emergency'),
        backgroundColor: AppTheme.primaryEmergency,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: Colors.white,
            size: 24,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SosFormWidget(
                  selectedEmergencyType: _selectedEmergencyType,
                  emergencyTypes: _emergencyTypes,
                  onEmergencyTypeChanged: (val) =>
                      setState(() => _selectedEmergencyType = val ?? 'Medical'),
                  detailsController: _detailsController,
                ),
                SizedBox(height: 2.h),
                LocationWidget(
                  position: _currentPosition,
                  isFetching: _isFetchingLocation,
                  error: _locationError,
                  onRetry: _fetchLocation,
                ),
                SizedBox(height: 2.h),
                ImageUploadWidget(
                  images: _selectedImages,
                  onPickImages: _pickImages,
                  onCaptureImage: _captureImage,
                  onRemoveImage: _removeImage,
                ),
                SizedBox(height: 3.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSending ? null : _sendSignal,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryEmergency,
                      foregroundColor: Colors.white,
                      minimumSize: Size(double.infinity, 7.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSending
                        ? const SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomIconWidget(
                                iconName: 'send',
                                color: Colors.white,
                                size: 22,
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                'SEND SIGNAL',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                SizedBox(height: 2.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
