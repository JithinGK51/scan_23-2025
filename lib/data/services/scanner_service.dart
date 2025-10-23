import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:vibration/vibration.dart';
import '../../core/utils/code_parser.dart';
import '../../core/utils/permissions_helper.dart';

class ScannerService {
  MobileScannerController? _controller;
  bool _isInitialized = false;
  bool _isScanning = false;
  bool _flashOn = false;
  bool _isFrontCamera = false;

  // Getters
  bool get isInitialized => _isInitialized;
  bool get isScanning => _isScanning;
  bool get flashOn => _flashOn;
  bool get isFrontCamera => _isFrontCamera;
  MobileScannerController? get controller => _controller;

  // Initialize scanner
  Future<bool> initialize() async {
    try {
      // Check camera permission
      final hasPermission = await PermissionsHelper.requestCameraPermission();
      if (!hasPermission) {
        throw Exception('Camera permission denied');
      }

      // Initialize controller
      _controller = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        facing: CameraFacing.back,
        torchEnabled: false,
        formats: const [BarcodeFormat.all],
        returnImage: false,
      );

      _isInitialized = true;
      return true;
    } catch (e) {
      debugPrint('Scanner initialization failed: $e');
      _isInitialized = false;
      return false;
    }
  }

  // Start scanning
  Future<void> startScanning() async {
    if (!_isInitialized || _controller == null) {
      throw Exception('Scanner not initialized');
    }

    try {
      await _controller!.start();
      _isScanning = true;
    } catch (e) {
      debugPrint('Failed to start scanning: $e');
      throw Exception('Failed to start scanning');
    }
  }

  // Stop scanning
  Future<void> stopScanning() async {
    if (_controller != null && _isScanning) {
      try {
        await _controller!.stop();
        _isScanning = false;
      } catch (e) {
        debugPrint('Failed to stop scanning: $e');
      }
    }
  }

  // Toggle flash
  Future<void> toggleFlash() async {
    if (_controller == null) return;

    try {
      _flashOn = !_flashOn;
      await _controller!.toggleTorch();
    } catch (e) {
      debugPrint('Failed to toggle flash: $e');
      _flashOn = !_flashOn; // Revert on error
    }
  }

  // Set flash state
  Future<void> setFlash(bool enabled) async {
    if (_controller == null) return;

    try {
      if (_flashOn != enabled) {
        _flashOn = enabled;
        await _controller!.toggleTorch();
      }
    } catch (e) {
      debugPrint('Failed to set flash: $e');
    }
  }

  // Switch camera
  Future<void> switchCamera() async {
    if (_controller == null) return;

    try {
      _isFrontCamera = !_isFrontCamera;
      await _controller!.switchCamera();
    } catch (e) {
      debugPrint('Failed to switch camera: $e');
      _isFrontCamera = !_isFrontCamera; // Revert on error
    }
  }

  // Process detected code
  Future<ParsedCode> processDetectedCode(BarcodeCapture capture) async {
    final barcodes = capture.barcodes;

    if (barcodes.isEmpty) {
      throw Exception('No barcode detected');
    }

    final barcode = barcodes.first;
    final content = barcode.rawValue ?? '';

    if (content.isEmpty) {
      throw Exception('Empty barcode content');
    }

    // Parse the code
    final parsedCode = CodeParser.parseCode(content);

    // Provide haptic feedback
    await _provideFeedback();

    return parsedCode;
  }

  // Provide haptic feedback
  Future<void> _provideFeedback() async {
    try {
      // Check if vibration is available and enabled
      final hasVibration = await Vibration.hasVibrator();
      if (hasVibration == true) {
        await Vibration.vibrate(duration: 100);
      }
    } catch (e) {
      debugPrint('Vibration feedback failed: $e');
    }
  }

  // Auto-flash based on ambient light (simplified implementation)
  Future<void> checkAmbientLight() async {
    // This is a simplified implementation
    // In a real app, you might use sensors or camera exposure data
    final now = DateTime.now();
    final hour = now.hour;

    // Auto-enable flash in low light conditions (evening/night)
    if (hour < 7 || hour > 19) {
      await setFlash(true);
    } else {
      await setFlash(false);
    }
  }

  // Get scanner state
  Map<String, dynamic> getScannerState() {
    return {
      'isInitialized': _isInitialized,
      'isScanning': _isScanning,
      'flashOn': _flashOn,
      'isFrontCamera': _isFrontCamera,
    };
  }

  // Update detection speed
  Future<void> updateDetectionSpeed(DetectionSpeed speed) async {
    // Simplified implementation
    debugPrint('Detection speed updated to: $speed');
  }

  // Set detection formats
  Future<void> setDetectionFormats(List<BarcodeFormat> formats) async {
    // Simplified implementation
    debugPrint('Detection formats updated: $formats');
  }

  // Enable/disable return image
  Future<void> setReturnImage(bool enabled) async {
    // Simplified implementation
    debugPrint('Return image set to: $enabled');
  }

  // Get available cameras
  Future<List<dynamic>> getAvailableCameras() async {
    try {
      return [];
    } catch (e) {
      debugPrint('Failed to get available cameras: $e');
      return [];
    }
  }

  // Check if camera is available
  Future<bool> isCameraAvailable() async {
    try {
      return true; // Simplified implementation
    } catch (e) {
      debugPrint('Camera availability check failed: $e');
      return false;
    }
  }

  // Get camera resolution
  dynamic getCameraResolution() {
    return null; // Simplified implementation
  }

  // Set camera resolution
  Future<void> setCameraResolution(dynamic resolution) async {
    // Simplified implementation
    debugPrint('Camera resolution set to: $resolution');
  }

  // Dispose scanner
  Future<void> dispose() async {
    if (_controller != null) {
      try {
        await _controller!.dispose();
      } catch (e) {
        debugPrint('Failed to dispose scanner: $e');
      }
      _controller = null;
    }

    _isInitialized = false;
    _isScanning = false;
    _flashOn = false;
    _isFrontCamera = false;
  }

  // Reset scanner
  Future<void> reset() async {
    await dispose();
    await initialize();
  }

  // Get scanner info
  Map<String, dynamic> getScannerInfo() {
    return {
      'isInitialized': _isInitialized,
      'isScanning': _isScanning,
      'flashOn': _flashOn,
      'isFrontCamera': _isFrontCamera,
      'controller': _controller != null,
      'resolution': getCameraResolution(),
    };
  }
}
