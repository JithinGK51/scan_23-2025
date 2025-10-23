import 'package:hive/hive.dart';

part 'generated_code_model.g.dart';

@HiveType(typeId: 1)
class GeneratedCodeModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String content;

  @HiveField(2)
  final String type;

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final String? imagePath;

  @HiveField(5)
  final Map<String, dynamic>? parameters;

  @HiveField(6)
  final bool isQRCode;

  GeneratedCodeModel({
    required this.id,
    required this.content,
    required this.type,
    required this.timestamp,
    this.imagePath,
    this.parameters,
    required this.isQRCode,
  });

  factory GeneratedCodeModel.fromQRCode({
    required String content,
    required String type,
    Map<String, dynamic>? parameters,
    String? imagePath,
  }) {
    return GeneratedCodeModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      type: type,
      timestamp: DateTime.now(),
      imagePath: imagePath,
      parameters: parameters,
      isQRCode: true,
    );
  }

  factory GeneratedCodeModel.fromBarcode({
    required String content,
    required String type,
    Map<String, dynamic>? parameters,
    String? imagePath,
  }) {
    return GeneratedCodeModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      type: type,
      timestamp: DateTime.now(),
      imagePath: imagePath,
      parameters: parameters,
      isQRCode: false,
    );
  }

  GeneratedCodeModel copyWith({
    String? id,
    String? content,
    String? type,
    DateTime? timestamp,
    String? imagePath,
    Map<String, dynamic>? parameters,
    bool? isQRCode,
  }) {
    return GeneratedCodeModel(
      id: id ?? this.id,
      content: content ?? this.content,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      imagePath: imagePath ?? this.imagePath,
      parameters: parameters ?? this.parameters,
      isQRCode: isQRCode ?? this.isQRCode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'type': type,
      'timestamp': timestamp.toIso8601String(),
      'imagePath': imagePath,
      'parameters': parameters,
      'isQRCode': isQRCode,
    };
  }

  factory GeneratedCodeModel.fromJson(Map<String, dynamic> json) {
    return GeneratedCodeModel(
      id: json['id'],
      content: json['content'],
      type: json['type'],
      timestamp: DateTime.parse(json['timestamp']),
      imagePath: json['imagePath'],
      parameters:
          json['parameters'] != null
              ? Map<String, dynamic>.from(json['parameters'])
              : null,
      isQRCode: json['isQRCode'] ?? false,
    );
  }

  @override
  String toString() {
    return 'GeneratedCodeModel(id: $id, content: $content, type: $type, timestamp: $timestamp, isQRCode: $isQRCode)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GeneratedCodeModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
