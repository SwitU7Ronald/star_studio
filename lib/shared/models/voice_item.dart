class VoiceItem {
  final int id;
  final String name;
  final String shortName;
  final String category;

  const VoiceItem({
    required this.id,
    required this.name,
    required this.shortName,
    required this.category,
  });

  factory VoiceItem.fromJson(Map<String, dynamic> json) {
    return VoiceItem(
      id: json['id'] as int? ?? 1,
      name: json['name'] as String? ?? 'Voice',
      shortName: json['shortName'] as String? ?? 'Vce',
      category: json['category'] as String? ?? 'Percussion',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'shortName': shortName,
      'category': category,
    };
  }

  @override
  String toString() => "[$id] $name ($shortName)";
}

