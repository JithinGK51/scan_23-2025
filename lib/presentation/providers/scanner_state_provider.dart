import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../data/services/scanner_service.dart';
import '../../core/utils/code_parser.dart';

final scannerServiceProvider = Provider<ScannerService>((ref) {
  return ScannerService();
});

final scannerStateProvider =
    StateNotifierProvider<ScannerStateNotifier, ScannerState>((ref) {
      final service = ref.read(scannerServiceProvider);
      return ScannerStateNotifier(service);
    });

class ScannerState {
  final bool isInitialized;
  final bool isScanning;
  final bool flashOn;
  final bool isFrontCamera;
  final bool isPaused;
  final ParsedCode? lastScannedCode;
  final String? error;
  final Map<String, dynamic> scannerInfo;

  ScannerState({
    this.isInitialized = false,
    this.isScanning = false,
    this.flashOn = false,
    this.isFrontCamera = false,
    this.isPaused = false,
    this.lastScannedCode,
    this.error,
    this.scannerInfo = const {},
  });

  ScannerState copyWith({
    bool? isInitialized,
    bool? isScanning,
    bool? flashOn,
    bool? isFrontCamera,
    bool? isPaused,
    ParsedCode? lastScannedCode,
    String? error,
    Map<String, dynamic>? scannerInfo,
  }) {
    return ScannerState(
      isInitialized: isInitialized ?? this.isInitialized,
      isScanning: isScanning ?? this.isScanning,
      flashOn: flashOn ?? this.flashOn,
      isFrontCamera: isFrontCamera ?? this.isFrontCamera,
      isPaused: isPaused ?? this.isPaused,
      lastScannedCode: lastScannedCode ?? this.lastScannedCode,
      error: error ?? this.error,
      scannerInfo: scannerInfo ?? this.scannerInfo,
    );
  }
}

class ScannerStateNotifier extends StateNotifier<ScannerState> {
  final ScannerService _service;

  ScannerStateNotifier(this._service) : super(ScannerState()) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final success = await _service.initialize();
      if (success) {
        state = state.copyWith(isInitialized: true, error: null);
      } else {
        state = state.copyWith(error: 'Failed to initialize scanner');
      }
    } catch (e) {
      state = state.copyWith(error: 'Scanner initialization error: $e');
    }
  }

  // Start scanning
  Future<void> startScanning() async {
    if (!state.isInitialized) {
      state = state.copyWith(error: 'Scanner not initialized');
      return;
    }

    try {
      await _service.startScanning();
      state = state.copyWith(isScanning: true, isPaused: false, error: null);
    } catch (e) {
      state = state.copyWith(error: 'Failed to start scanning: $e');
    }
  }

  // Stop scanning
  Future<void> stopScanning() async {
    try {
      await _service.stopScanning();
      state = state.copyWith(isScanning: false, isPaused: false, error: null);
    } catch (e) {
      state = state.copyWith(error: 'Failed to stop scanning: $e');
    }
  }

  // Pause scanning
  Future<void> pauseScanning() async {
    try {
      await _service.stopScanning();
      state = state.copyWith(isPaused: true, isScanning: false, error: null);
    } catch (e) {
      state = state.copyWith(error: 'Failed to pause scanning: $e');
    }
  }

  // Resume scanning
  Future<void> resumeScanning() async {
    await startScanning();
  }

  // Toggle flash
  Future<void> toggleFlash() async {
    try {
      await _service.toggleFlash();
      state = state.copyWith(flashOn: _service.flashOn, error: null);
    } catch (e) {
      state = state.copyWith(error: 'Failed to toggle flash: $e');
    }
  }

  // Set flash
  Future<void> setFlash(bool enabled) async {
    try {
      await _service.setFlash(enabled);
      state = state.copyWith(flashOn: enabled, error: null);
    } catch (e) {
      state = state.copyWith(error: 'Failed to set flash: $e');
    }
  }

  // Switch camera
  Future<void> switchCamera() async {
    try {
      await _service.switchCamera();
      state = state.copyWith(
        isFrontCamera: _service.isFrontCamera,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(error: 'Failed to switch camera: $e');
    }
  }

  // Process detected code
  Future<void> processDetectedCode(dynamic capture) async {
    try {
      final parsedCode = await _service.processDetectedCode(capture);
      state = state.copyWith(lastScannedCode: parsedCode, error: null);
    } catch (e) {
      state = state.copyWith(error: 'Failed to process detected code: $e');
    }
  }

  // Clear last scanned code
  void clearLastScannedCode() {
    state = state.copyWith(lastScannedCode: null);
  }

  // Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }

  // Check ambient light
  Future<void> checkAmbientLight() async {
    try {
      await _service.checkAmbientLight();
      state = state.copyWith(flashOn: _service.flashOn, error: null);
    } catch (e) {
      state = state.copyWith(error: 'Failed to check ambient light: $e');
    }
  }

  // Update scanner info
  void updateScannerInfo() {
    final info = _service.getScannerInfo();
    state = state.copyWith(scannerInfo: info);
  }

  // Reset scanner
  Future<void> resetScanner() async {
    try {
      await _service.reset();
      state = state.copyWith(
        isInitialized: _service.isInitialized,
        isScanning: false,
        flashOn: false,
        isPaused: false,
        lastScannedCode: null,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(error: 'Failed to reset scanner: $e');
    }
  }

  // Get scanner state
  Map<String, dynamic> getScannerState() {
    return _service.getScannerState();
  }

  // Check if camera is available
  Future<bool> isCameraAvailable() async {
    return await _service.isCameraAvailable();
  }

  // Get available cameras
  Future<List<dynamic>> getAvailableCameras() async {
    return await _service.getAvailableCameras();
  }

  // Get camera resolution
  dynamic getCameraResolution() {
    return _service.getCameraResolution();
  }

  // Set camera resolution
  Future<void> setCameraResolution(dynamic resolution) async {
    try {
      await _service.setCameraResolution(resolution);
      updateScannerInfo();
    } catch (e) {
      state = state.copyWith(error: 'Failed to set camera resolution: $e');
    }
  }

  // Update detection speed
  Future<void> updateDetectionSpeed(dynamic speed) async {
    try {
      await _service.updateDetectionSpeed(speed);
      updateScannerInfo();
    } catch (e) {
      state = state.copyWith(error: 'Failed to update detection speed: $e');
    }
  }

  // Set detection formats
  Future<void> setDetectionFormats(List<BarcodeFormat> formats) async {
    try {
      await _service.setDetectionFormats(formats);
      updateScannerInfo();
    } catch (e) {
      state = state.copyWith(error: 'Failed to set detection formats: $e');
    }
  }

  // Enable/disable return image
  Future<void> setReturnImage(bool enabled) async {
    try {
      await _service.setReturnImage(enabled);
      updateScannerInfo();
    } catch (e) {
      state = state.copyWith(error: 'Failed to set return image: $e');
    }
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
