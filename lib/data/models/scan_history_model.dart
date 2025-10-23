import 'package:hive/hive.dart';
import '../../core/utils/code_parser.dart';

part 'scan_history_model.g.dart';

@HiveType(typeId: 0)
class ScanHistoryModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String content;

  @HiveField(2)
  final String type;

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final String category;

  @HiveField(5)
  final Map<String, String>? metadata;

  @HiveField(6)
  final bool isGenerated;

  @HiveField(7)
  final String? imagePath;

  ScanHistoryModel({
    required this.id,
    required this.content,
    required this.type,
    required this.timestamp,
    required this.category,
    this.metadata,
    this.isGenerated = false,
    this.imagePath,
  });

  factory ScanHistoryModel.fromScannedCode({
    required String content,
    required CodeType codeType,
    Map<String, String>? metadata,
  }) {
    return ScanHistoryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      type: codeType.name,
      timestamp: DateTime.now(),
      category: 'Scanned',
      metadata: metadata,
      isGenerated: false,
    );
  }

  factory ScanHistoryModel.fromGeneratedCode({
    required String content,
    required String type,
    String? imagePath,
  }) {
    return ScanHistoryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      type: type,
      timestamp: DateTime.now(),
      category: 'Generated',
      isGenerated: true,
      imagePath: imagePath,
    );
  }

  ScanHistoryModel copyWith({
    String? id,
    String? content,
    String? type,
    DateTime? timestamp,
    String? category,
    Map<String, String>? metadata,
    bool? isGenerated,
    String? imagePath,
  }) {
    return ScanHistoryModel(
      id: id ?? this.id,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      category: category ?? this.category,
      metadata: metadata ?? this.metadata,
      isGenerated: isGenerated ?? this.isGenerated,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'type': type,
      'timestamp': timestamp.toIso8601String(),
      'category': category,
      'metadata': metadata,
      'isGenerated': isGenerated,
      'imagePath': imagePath,
    };
  }

  factory ScanHistoryModel.fromJson(Map<String, dynamic> json) {
    return ScanHistoryModel(
      id: json['id'],
      content: json['content'],
      type: json['type'],
      timestamp: DateTime.parse(json['timestamp']),
      category: json['category'],
      metadata:
          json['metadata'] != null
              ? Map<String, String>.from(json['metadata'])
              : null,
      isGenerated: json['isGenerated'] ?? false,
      imagePath: json['imagePath'],
    );
  }

  @override
  String toString() {
    return 'ScanHistoryModel(id: $id, content: $content, type: $type, timestamp: $timestamp, category: $category, isGenerated: $isGenerated)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScanHistoryModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
