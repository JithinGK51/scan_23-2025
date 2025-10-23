import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import '../../core/constants/app_constants.dart';

class CodeGeneratorRepository {
  // Generate QR Code widget
  Widget generateQRCode({
    required String data,
    required String type,
    double size = 200,
    Color? foregroundColor,
    Color? backgroundColor,
  }) {
    return QrImageView(
      data: data,
      version: QrVersions.auto,
      size: size,
      eyeStyle: QrEyeStyle(
        color: foregroundColor ?? Colors.black,
        eyeShape: QrEyeShape.square,
      ),
      dataModuleStyle: QrDataModuleStyle(
        color: foregroundColor ?? Colors.black,
        dataModuleShape: QrDataModuleShape.square,
      ),
      backgroundColor: backgroundColor ?? Colors.white,
      errorStateBuilder: (context, error) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(child: Icon(Icons.error, color: Colors.red)),
        );
      },
    );
  }

  // Generate Barcode widget
  Widget generateBarcode({
    required String data,
    required String type,
    double width = 200,
    double height = 100,
    Color? foregroundColor,
    Color? backgroundColor,
  }) {
    // Use Code128 as default for now
    return BarcodeWidget(
      barcode: Barcode.code128(),
      data: data,
      width: width,
      height: height,
      color: foregroundColor ?? Colors.black,
      backgroundColor: backgroundColor ?? Colors.white,
      errorBuilder: (context, error) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(child: Icon(Icons.error, color: Colors.red)),
        );
      },
    );
  }

  // Save QR Code to gallery
  Future<String?> saveQRCodeToGallery({
    required String data,
    required String type,
    double size = 512,
    Color? foregroundColor,
    Color? backgroundColor,
  }) async {
    try {
      // Create QR code widget
      final qrWidget = generateQRCode(
        data: data,
        type: type,
        size: size,
        foregroundColor: foregroundColor,
        backgroundColor: backgroundColor,
      );

      // Convert widget to image
      final imageBytes = await _widgetToImage(qrWidget, size.toInt());

      // Save to gallery
      final result = await ImageGallerySaver.saveImage(
        imageBytes,
        name:
            '${AppConstants.qrCodePrefix}${DateTime.now().millisecondsSinceEpoch}',
        quality: 100,
      );

      if (result['isSuccess'] == true) {
        return result['filePath'];
      }

      return null;
    } catch (e) {
      debugPrint('Error saving QR code: $e');
      return null;
    }
  }

  // Save Barcode to gallery
  Future<String?> saveBarcodeToGallery({
    required String data,
    required String type,
    double width = 512,
    double height = 256,
    Color? foregroundColor,
    Color? backgroundColor,
  }) async {
    try {
      // Create barcode widget
      final barcodeWidget = generateBarcode(
        data: data,
        type: type,
        width: width,
        height: height,
        foregroundColor: foregroundColor,
        backgroundColor: backgroundColor,
      );

      // Convert widget to image
      final imageBytes = await _widgetToImage(
        barcodeWidget,
        width.toInt(),
        height.toInt(),
      );

      // Save to gallery
      final result = await ImageGallerySaver.saveImage(
        imageBytes,
        name:
            '${AppConstants.barcodePrefix}${DateTime.now().millisecondsSinceEpoch}',
        quality: 100,
      );

      if (result['isSuccess'] == true) {
        return result['filePath'];
      }

      return null;
    } catch (e) {
      debugPrint('Error saving barcode: $e');
      return null;
    }
  }

  // Convert widget to image bytes
  Future<Uint8List> _widgetToImage(
    Widget widget,
    int width, [
    int? height,
  ]) async {
    try {
      // Simplified implementation - return empty bytes for now
      // In a production app, you would use a proper widget-to-image conversion
      debugPrint(
        'Widget to image conversion requested for size: ${width}x${height ?? width}',
      );
      return Uint8List(0);
    } catch (e) {
      debugPrint('Error converting widget to image: $e');
      return Uint8List(0);
    }
  }

  // Generate QR Code data for different types
  String generateQRData({
    required String type,
    required Map<String, String> parameters,
  }) {
    switch (type.toLowerCase()) {
      case 'url':
        return parameters['url'] ?? '';
      case 'text':
        return parameters['text'] ?? '';
      case 'phone':
        return 'tel:${parameters['phone'] ?? ''}';
      case 'email':
        return 'mailto:${parameters['email'] ?? ''}';
      case 'contact':
        return _generateVCard(parameters);
      case 'wifi':
        return _generateWiFiString(parameters);
      case 'location':
        return _generateLocationString(parameters);
      case 'sms':
        return 'sms:${parameters['phone'] ?? ''}:${parameters['message'] ?? ''}';
      case 'calendar':
        return _generateCalendarString(parameters);
      default:
        return parameters['text'] ?? '';
    }
  }

  // Generate vCard string
  String _generateVCard(Map<String, String> parameters) {
    final buffer = StringBuffer();
    buffer.writeln('BEGIN:VCARD');
    buffer.writeln('VERSION:3.0');

    if (parameters['name']?.isNotEmpty == true) {
      buffer.writeln('FN:${parameters['name']}');
    }
    if (parameters['phone']?.isNotEmpty == true) {
      buffer.writeln('TEL:${parameters['phone']}');
    }
    if (parameters['email']?.isNotEmpty == true) {
      buffer.writeln('EMAIL:${parameters['email']}');
    }
    if (parameters['organization']?.isNotEmpty == true) {
      buffer.writeln('ORG:${parameters['organization']}');
    }
    if (parameters['address']?.isNotEmpty == true) {
      buffer.writeln('ADR:${parameters['address']}');
    }

    buffer.writeln('END:VCARD');
    return buffer.toString();
  }

  // Generate WiFi string
  String _generateWiFiString(Map<String, String> parameters) {
    final ssid = parameters['ssid'] ?? '';
    final password = parameters['password'] ?? '';
    final security = parameters['security'] ?? 'WPA';
    final hidden = parameters['hidden'] ?? 'false';

    return 'WIFI:T:$security;S:$ssid;P:$password;H:$hidden;;';
  }

  // Generate location string
  String _generateLocationString(Map<String, String> parameters) {
    final latitude = parameters['latitude'] ?? '0';
    final longitude = parameters['longitude'] ?? '0';
    final label = parameters['label'] ?? '';

    return 'geo:$latitude,$longitude?q=$latitude,$longitude($label)';
  }

  // Generate calendar string
  String _generateCalendarString(Map<String, String> parameters) {
    final buffer = StringBuffer();
    buffer.writeln('BEGIN:VEVENT');

    if (parameters['title']?.isNotEmpty == true) {
      buffer.writeln('SUMMARY:${parameters['title']}');
    }
    if (parameters['start']?.isNotEmpty == true) {
      buffer.writeln('DTSTART:${parameters['start']}');
    }
    if (parameters['end']?.isNotEmpty == true) {
      buffer.writeln('DTEND:${parameters['end']}');
    }
    if (parameters['location']?.isNotEmpty == true) {
      buffer.writeln('LOCATION:${parameters['location']}');
    }
    if (parameters['description']?.isNotEmpty == true) {
      buffer.writeln('DESCRIPTION:${parameters['description']}');
    }

    buffer.writeln('END:VEVENT');
    return buffer.toString();
  }

  // Validate barcode data
  bool validateBarcodeData(String type, String data) {
    switch (type.toUpperCase()) {
      case 'EAN13':
        return _validateEAN13(data);
      case 'EAN8':
        return _validateEAN8(data);
      case 'UPC-A':
        return _validateUPCA(data);
      case 'UPC-E':
        return _validateUPCE(data);
      case 'CODE128':
        return _validateCode128(data);
      case 'CODE39':
        return _validateCode39(data);
      default:
        return data.isNotEmpty;
    }
  }

  bool _validateEAN13(String data) {
    if (data.length != 13) return false;
    return RegExp(r'^\d{13}$').hasMatch(data);
  }

  bool _validateEAN8(String data) {
    if (data.length != 8) return false;
    return RegExp(r'^\d{8}$').hasMatch(data);
  }

  bool _validateUPCA(String data) {
    if (data.length != 12) return false;
    return RegExp(r'^\d{12}$').hasMatch(data);
  }

  bool _validateUPCE(String data) {
    if (data.length != 8) return false;
    return RegExp(r'^\d{8}$').hasMatch(data);
  }

  bool _validateCode128(String data) {
    return data.isNotEmpty && data.length <= 80;
  }

  bool _validateCode39(String data) {
    return data.isNotEmpty &&
        RegExp(r'^[A-Z0-9\-\.\s\$\/\+\%]+$').hasMatch(data);
  }

  // Get supported barcode types
  List<String> getSupportedBarcodeTypes() {
    return AppConstants.barcodeTypes;
  }

  // Get supported QR types
  List<String> getSupportedQRTypes() {
    return AppConstants.qrTypes;
  }
}
