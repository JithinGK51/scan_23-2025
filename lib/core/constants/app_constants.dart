class AppConstants {
  // App Information
  static const String appName = 'ProScanner';
  static const String appVersion = '1.0.0';
  static const String appDescription =
      'Professional QR & Barcode Scanner + Generator';

  // Storage Keys
  static const String hiveBoxName = 'proscanner_box';
  static const String settingsBoxName = 'settings_box';
  static const String historyBoxName = 'history_box';

  // QR Code Types
  static const List<String> qrTypes = [
    'URL',
    'Text',
    'Phone',
    'Email',
    'Contact',
    'WiFi',
    'Location',
    'SMS',
    'Calendar',
  ];

  // Barcode Types
  static const List<String> barcodeTypes = [
    'EAN13',
    'EAN8',
    'Code128',
    'Code39',
    'UPC-A',
    'UPC-E',
    'ITF',
    'Codabar',
    'PDF417',
    'Aztec',
    'DataMatrix',
  ];

  // Scan Categories
  static const List<String> scanCategories = [
    'All',
    'Scanned',
    'Generated',
    'Shared',
  ];

  // Theme Modes
  static const List<String> themeModes = ['Light', 'Dark', 'System', 'Hacker'];

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Scanner Settings
  static const double scanFrameSize = 320.0;
  static const double scanFrameCornerRadius = 16.0;
  static const double laserAnimationDuration = 1500.0; // milliseconds
  static const double quickActionButtonSize = 56.0;
  static const double scanSuccessFeedbackDuration = 300.0;

  // File Paths
  static const String downloadsFolder = 'ProScanner';
  static const String qrCodePrefix = 'QR_';
  static const String barcodePrefix = 'Barcode_';

  // URL Patterns
  static const String urlPattern = r'^https?://';
  static const String emailPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String phonePattern = r'^\+?[1-9]\d{1,14}$';

  // WiFi Pattern
  static const String wifiPattern =
      r'^WIFI:T:([^;]+);S:([^;]+);P:([^;]+);H:([^;]*);$';

  // Contact Pattern (vCard)
  static const String vcardPattern = r'^BEGIN:VCARD';

  // SMS Pattern
  static const String smsPattern = r'^sms:';

  // Calendar Pattern
  static const String calendarPattern = r'^BEGIN:VEVENT';

  // Default Settings
  static const bool defaultAutoSave = true;
  static const bool defaultAutoFlash = false;
  static const bool defaultBatchMode = false;
  static const bool defaultVibration = true;
  static const bool defaultSound = true;
  static const String defaultTheme = 'System';

  // Export Settings
  static const String csvHeader = 'Type,Content,Timestamp,Category';
  static const String csvDelimiter = ',';
  static const String csvDateFormat = 'yyyy-MM-dd HH:mm:ss';

  // Error Messages
  static const String cameraPermissionDenied =
      'Camera permission is required to scan codes';
  static const String storagePermissionDenied =
      'Storage permission is required to save codes';
  static const String cameraNotAvailable = 'Camera is not available';
  static const String invalidBarcodeFormat = 'Invalid barcode format';
  static const String invalidQRFormat = 'Invalid QR code format';
  static const String networkError = 'Network error occurred';
  static const String unknownError = 'An unknown error occurred';

  // Success Messages
  static const String codeScanned = 'Code scanned successfully';
  static const String codeGenerated = 'Code generated successfully';
  static const String codeSaved = 'Code saved to gallery';
  static const String codeShared = 'Code shared successfully';
  static const String historyExported = 'History exported successfully';
  static const String settingsSaved = 'Settings saved successfully';
}
