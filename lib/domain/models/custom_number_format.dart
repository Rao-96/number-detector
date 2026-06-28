class CustomNumberFormat {
  const CustomNumberFormat({
    required this.id,
    required this.example,
    required this.pattern,
    this.enabled = true,
  });

  final String id;
  final String example;
  final String pattern;
  final bool enabled;

  CustomNumberFormat copyWith({
    String? id,
    String? example,
    String? pattern,
    bool? enabled,
  }) {
    return CustomNumberFormat(
      id: id ?? this.id,
      example: example ?? this.example,
      pattern: pattern ?? this.pattern,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'example': example,
        'pattern': pattern,
        'enabled': enabled,
      };

  factory CustomNumberFormat.fromJson(Map<String, dynamic> json) {
    return CustomNumberFormat(
      id: json['id'] as String,
      example: json['example'] as String,
      pattern: json['pattern'] as String,
      enabled: json['enabled'] as bool? ?? true,
    );
  }
}
