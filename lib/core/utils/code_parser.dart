import 'dart:math';
import '../constants/app_constants.dart';

enum CodeType { url, email, phone, wifi, contact, sms, calendar, text, unknown }

class ParsedCode {
  final String content;
  final CodeType type;
  final Map<String, String>? metadata;
  final List<String> actions;

  ParsedCode({
    required this.content,
    required this.type,
    this.metadata,
    required this.actions,
  });
}

class CodeParser {
  static ParsedCode parseCode(String rawContent) {
    final content = rawContent.trim();

    // Check for URL
    if (_isUrl(content)) {
      return ParsedCode(
        content: content,
        type: CodeType.url,
        actions: ['Open in Browser', 'Copy', 'Share'],
      );
    }

    // Check for Email
    if (_isEmail(content)) {
      return ParsedCode(
        content: content,
        type: CodeType.email,
        actions: ['Send Email', 'Copy', 'Share'],
      );
    }

    // Check for Phone
    if (_isPhone(content)) {
      return ParsedCode(
        content: content,
        type: CodeType.phone,
        actions: ['Call', 'Copy', 'Share'],
      );
    }

    // Check for WiFi
    if (_isWifi(content)) {
      final wifiData = _parseWifiData(content);
      return ParsedCode(
        content: content,
        type: CodeType.wifi,
        metadata: wifiData,
        actions: ['Connect to WiFi', 'Copy Password', 'Share'],
      );
    }

    // Check for Contact (vCard)
    if (_isContact(content)) {
      final contactData = _parseContactData(content);
      return ParsedCode(
        content: content,
        type: CodeType.contact,
        metadata: contactData,
        actions: ['Add Contact', 'Copy Info', 'Share'],
      );
    }

    // Check for SMS
    if (_isSms(content)) {
      final smsData = _parseSmsData(content);
      return ParsedCode(
        content: content,
        type: CodeType.sms,
        metadata: smsData,
        actions: ['Send SMS', 'Copy', 'Share'],
      );
    }

    // Check for Calendar
    if (_isCalendar(content)) {
      final calendarData = _parseCalendarData(content);
      return ParsedCode(
        content: content,
        type: CodeType.calendar,
        metadata: calendarData,
        actions: ['Add to Calendar', 'Copy', 'Share'],
      );
    }

    // Default to text
    return ParsedCode(
      content: content,
      type: CodeType.text,
      actions: ['Copy', 'Search', 'Share'],
    );
  }

  static bool _isUrl(String content) {
    final urlRegex = RegExp(AppConstants.urlPattern);
    return urlRegex.hasMatch(content);
  }

  static bool _isEmail(String content) {
    final emailRegex = RegExp(AppConstants.emailPattern);
    return emailRegex.hasMatch(content);
  }

  static bool _isPhone(String content) {
    final phoneRegex = RegExp(AppConstants.phonePattern);
    return phoneRegex.hasMatch(content);
  }

  static bool _isWifi(String content) {
    final wifiRegex = RegExp(AppConstants.wifiPattern);
    return wifiRegex.hasMatch(content);
  }

  static bool _isContact(String content) {
    return content.toUpperCase().startsWith('BEGIN:VCARD');
  }

  static bool _isSms(String content) {
    return content.toLowerCase().startsWith('sms:');
  }

  static bool _isCalendar(String content) {
    return content.toUpperCase().startsWith('BEGIN:VEVENT');
  }

  static Map<String, String> _parseWifiData(String content) {
    final wifiRegex = RegExp(AppConstants.wifiPattern);
    final match = wifiRegex.firstMatch(content);

    if (match != null) {
      return {
        'type': match.group(1) ?? 'WPA',
        'ssid': match.group(2) ?? '',
        'password': match.group(3) ?? '',
        'hidden': match.group(4) ?? 'false',
      };
    }

    return {};
  }

  static Map<String, String> _parseContactData(String content) {
    final lines = content.split('\n');
    final contactData = <String, String>{};

    for (final line in lines) {
      if (line.startsWith('FN:')) {
        contactData['name'] = line.substring(3);
      } else if (line.startsWith('TEL:')) {
        contactData['phone'] = line.substring(4);
      } else if (line.startsWith('EMAIL:')) {
        contactData['email'] = line.substring(6);
      } else if (line.startsWith('ORG:')) {
        contactData['organization'] = line.substring(4);
      }
    }

    return contactData;
  }

  static Map<String, String> _parseSmsData(String content) {
    final smsRegex = RegExp(r'^sms:(\+?[0-9]+):(.*)$');
    final match = smsRegex.firstMatch(content);

    if (match != null) {
      return {'phone': match.group(1) ?? '', 'message': match.group(2) ?? ''};
    }

    return {};
  }

  static Map<String, String> _parseCalendarData(String content) {
    final lines = content.split('\n');
    final calendarData = <String, String>{};

    for (final line in lines) {
      if (line.startsWith('SUMMARY:')) {
        calendarData['title'] = line.substring(8);
      } else if (line.startsWith('DTSTART:')) {
        calendarData['start'] = line.substring(8);
      } else if (line.startsWith('DTEND:')) {
        calendarData['end'] = line.substring(6);
      } else if (line.startsWith('LOCATION:')) {
        calendarData['location'] = line.substring(9);
      } else if (line.startsWith('DESCRIPTION:')) {
        calendarData['description'] = line.substring(12);
      }
    }

    return calendarData;
  }

  static String getCodeTypeDisplayName(CodeType type) {
    switch (type) {
      case CodeType.url:
        return 'Website';
      case CodeType.email:
        return 'Email';
      case CodeType.phone:
        return 'Phone';
      case CodeType.wifi:
        return 'WiFi';
      case CodeType.contact:
        return 'Contact';
      case CodeType.sms:
        return 'SMS';
      case CodeType.calendar:
        return 'Calendar';
      case CodeType.text:
        return 'Text';
      case CodeType.unknown:
        return 'Unknown';
    }
  }

  static String getCodeTypeIcon(CodeType type) {
    switch (type) {
      case CodeType.url:
        return '🌐';
      case CodeType.email:
        return '📧';
      case CodeType.phone:
        return '📞';
      case CodeType.wifi:
        return '📶';
      case CodeType.contact:
        return '👤';
      case CodeType.sms:
        return '💬';
      case CodeType.calendar:
        return '📅';
      case CodeType.text:
        return '📝';
      case CodeType.unknown:
        return '❓';
    }
  }
}
