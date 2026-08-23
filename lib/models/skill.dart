class Skill {
  final String? id;
  final String name;
  final String description;
  final double progress; // 0.0 to 1.0
  final String iconPath; // or you could use IconData if using standard icons

  Skill({
    this.id,
    required this.name,
    required this.description,
    required this.progress,
    required this.iconPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'progress': progress,
      'iconPath': iconPath,
    };
  }

  factory Skill.fromMap(Map<String, dynamic> map, String id) {
    return Skill(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      progress: (map['progress'] ?? 0.0).toDouble(),
      iconPath: map['iconPath'] ?? '',
    );
  }
}
