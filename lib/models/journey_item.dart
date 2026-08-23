class JourneyItem {
  final String id;
  final String year;
  final String title;
  final String description;

  JourneyItem({
    required this.id,
    required this.year,
    required this.title,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'year': year,
      'title': title,
      'description': description,
    };
  }

  factory JourneyItem.fromMap(Map<String, dynamic> map, String id) {
    return JourneyItem(
      id: id,
      year: map['year'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
    );
  }
}
