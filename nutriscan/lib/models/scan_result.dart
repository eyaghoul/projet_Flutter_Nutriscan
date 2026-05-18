class ScanResult {
  final String riskLevel;
  final int score;
  final List<Allergen> allergens;
  final List<Additive> additives;

  ScanResult({
    required this.riskLevel,
    required this.score,
    required this.allergens,
    required this.additives,
  });

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    return ScanResult(
      riskLevel: json['risk_level'] ?? 'low',
      score: json['score'] ?? 0,
      allergens: (json['allergens'] as List? ?? [])
          .map((e) => Allergen.fromJson(e))
          .toList(),
      additives: (json['additives'] as List? ?? [])
          .map((e) => Additive.fromJson(e))
          .toList(),
    );
  }
}

class Allergen {
  final String id;
  final String label;
  final String level;

  Allergen({required this.id, required this.label, required this.level});

  factory Allergen.fromJson(Map<String, dynamic> json) {
    return Allergen(
      id: json['id'] ?? '',
      label: json['label'] ?? '',
      level: json['level'] ?? 'low',
    );
  }
}

class Additive {
  final String id;
  final String name;
  final String level;
  final String note;

  Additive({
    required this.id,
    required this.name,
    required this.level,
    required this.note,
  });

  factory Additive.fromJson(Map<String, dynamic> json) {
    return Additive(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      level: json['level'] ?? 'low',
      note: json['note'] ?? '',
    );
  }
}
