import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/themes/colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/code_parser.dart';
import '../providers/scanner_state_provider.dart';
import '../providers/scan_history_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/scan_overlay.dart';
import '../widgets/scan_result_card.dart';
import '../widgets/neumorphic_button.dart' as custom;

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen>
    with TickerProviderStateMixin {
  late AnimationController _laserController;
  late AnimationController _pulseController;
  bool _showResult = false;
  ParsedCode? _currentResult;

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _laserController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scannerState = ref.watch(scannerStateProvider);
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Camera view
            if (scannerState.isInitialized && !scannerState.isPaused)
              _buildCameraView(),

            // Scanner overlay
            if (settings.showScanFrame && !scannerState.isPaused)
              _buildScannerOverlay(),

            // Top controls
            _buildTopControls(scannerState),

            // Result card
            if (_showResult && _currentResult != null) _buildResultCard(),

            // Quick Open in Browser button for URLs
            if (_showResult &&
                _currentResult != null &&
                _currentResult!.type == CodeType.url)
              _buildQuickOpenButton(),

            // Error message
            if (scannerState.error != null)
              _buildErrorMessage(scannerState.error!),

            // Loading indicator
            if (!scannerState.isInitialized) _buildLoadingIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraView() {
    final scannerState = ref.watch(scannerStateProvider);

    return MobileScanner(
      controller: scannerState.scannerInfo['controller'],
      onDetect: (capture) async {
        if (!_showResult) {
          await _handleCodeDetected(capture);
        }
      },
    );
  }

  Widget _buildScannerOverlay() {
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return ScanOverlay(
      laserController: settings.showLaserAnimation ? _laserController : null,
      pulseController: _pulseController,
      frameSize: AppConstants.scanFrameSize,
      cornerRadius: AppConstants.scanFrameCornerRadius,
      theme: theme,
    );
  }

  Widget _buildTopControls(ScannerState scannerState) {
    return Positioned(
      top: 16,
      left: 16,
      right: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Flash toggle
          custom.NeumorphicButton(
            onPressed:
                scannerState.isInitialized
                    ? () =>
                        ref.read(scannerStateProvider.notifier).toggleFlash()
                    : null,
            child: Icon(
              scannerState.flashOn ? Icons.flash_on : Icons.flash_off,
              color:
                  scannerState.flashOn
                      ? AppColors.warning
                      : Theme.of(context).colorScheme.onSurface,
            ),
          ),

          // Scan count indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.surface.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Theme.of(
                  context,
                ).colorScheme.outline.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.qr_code_scanner,
                  size: 16,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  'Scan',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Camera switch
          custom.NeumorphicButton(
            onPressed:
                scannerState.isInitialized
                    ? () =>
                        ref.read(scannerStateProvider.notifier).switchCamera()
                    : null,
            child: Icon(
              Icons.cameraswitch,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    return Positioned(
      bottom: 100,
      left: 16,
      right: 16,
      child: ScanResultCard(
        parsedCode: _currentResult!,
        onAction: _handleAction,
        onClose: _closeResult,
        onResumeScan: _resumeScanning,
      ),
    );
  }

  Widget _buildQuickOpenButton() {
    return Positioned(
      bottom: 200,
      right: 20,
      child: FloatingActionButton.extended(
        onPressed: () => _openUrl(_currentResult!.content),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.open_in_browser, size: 20),
        label: const Text('Open', style: TextStyle(fontSize: 12)),
        elevation: 8,
        heroTag: 'quick_open_browser',
      ),
    );
  }

  Widget _buildErrorMessage(String error) {
    return Positioned(
      top: 100,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(error, style: const TextStyle(color: Colors.white)),
            ),
            IconButton(
              onPressed:
                  () => ref.read(scannerStateProvider.notifier).clearError(),
              icon: const Icon(Icons.close, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Initializing Scanner...'),
        ],
      ),
    );
  }

  Future<void> _handleCodeDetected(BarcodeCapture capture) async {
    try {
      // Process the detected code
      await ref
          .read(scannerStateProvider.notifier)
          .processDetectedCode(capture);

      final scannerState = ref.read(scannerStateProvider);
      if (scannerState.lastScannedCode != null) {
        setState(() {
          _currentResult = scannerState.lastScannedCode;
          _showResult = true;
        });

        // Pause scanning
        await ref.read(scannerStateProvider.notifier).pauseScanning();

        // Auto-save to history if enabled
        final settings = ref.read(settingsProvider);
        if (settings.autoSaveToHistory) {
          await ref
              .read(scanHistoryProvider.notifier)
              .addScannedCode(
                content: _currentResult!.content,
                codeType: _currentResult!.type,
                metadata: _currentResult!.metadata,
              );
        }
      }
    } catch (e) {
      debugPrint('Error handling detected code: $e');
    }
  }

  void _handleAction(String action, ParsedCode parsedCode) async {
    switch (action) {
      case 'Open in Browser':
        await _openUrl(parsedCode.content);
        break;
      case 'Copy':
        await _copyToClipboard(parsedCode.content);
        break;
      case 'Share':
        await _shareContent(parsedCode.content);
        break;
      case 'Send Email':
        await _openEmail(parsedCode.content);
        break;
      case 'Call':
        await _makeCall(parsedCode.content);
        break;
      case 'Connect to WiFi':
        await _showWiFiInfo(parsedCode);
        break;
      case 'Add Contact':
        await _addContact(parsedCode);
        break;
      case 'Send SMS':
        await _sendSMS(parsedCode);
        break;
      case 'Add to Calendar':
        await _addToCalendar(parsedCode);
        break;
      case 'Search':
        await _searchContent(parsedCode.content);
        break;
    }
  }

  void _closeResult() {
    setState(() {
      _showResult = false;
      _currentResult = null;
    });
    ref.read(scannerStateProvider.notifier).clearLastScannedCode();
  }

  void _resumeScanning() {
    _closeResult();
    ref.read(scannerStateProvider.notifier).resumeScanning();
  }

  Future<void> _openUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      }
    } catch (e) {
      _showSnackBar('Failed to open URL: $e');
    }
  }

  Future<void> _copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    _showSnackBar('Copied to clipboard');
  }

  Future<void> _shareContent(String content) async {
    try {
      await Share.share(content);
    } catch (e) {
      _showSnackBar('Failed to share: $e');
    }
  }

  Future<void> _openEmail(String email) async {
    try {
      final uri = Uri.parse('mailto:$email');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      }
    } catch (e) {
      _showSnackBar('Failed to open email: $e');
    }
  }

  Future<void> _makeCall(String phone) async {
    try {
      final uri = Uri.parse('tel:$phone');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      }
    } catch (e) {
      _showSnackBar('Failed to make call: $e');
    }
  }

  Future<void> _showWiFiInfo(ParsedCode parsedCode) async {
    // Show WiFi connection dialog
    _showSnackBar('WiFi: ${parsedCode.metadata?['ssid'] ?? 'Unknown'}');
  }

  Future<void> _addContact(ParsedCode parsedCode) async {
    // Show contact addition dialog
    _showSnackBar('Contact: ${parsedCode.metadata?['name'] ?? 'Unknown'}');
  }

  Future<void> _sendSMS(ParsedCode parsedCode) async {
    try {
      final phone = parsedCode.metadata?['phone'] ?? '';
      final message = parsedCode.metadata?['message'] ?? '';
      final uri = Uri.parse('sms:$phone?body=$message');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      }
    } catch (e) {
      _showSnackBar('Failed to send SMS: $e');
    }
  }

  Future<void> _addToCalendar(ParsedCode parsedCode) async {
    // Show calendar addition dialog
    _showSnackBar('Calendar: ${parsedCode.metadata?['title'] ?? 'Unknown'}');
  }

  Future<void> _searchContent(String content) async {
    try {
      final uri = Uri.parse(
        'https://www.google.com/search?q=${Uri.encodeComponent(content)}',
      );
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      }
    } catch (e) {
      _showSnackBar('Failed to search: $e');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}
