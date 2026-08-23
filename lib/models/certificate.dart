class Certificate {
  final String id;
  final String name;
  final String organization;
  final String date;
  final String imagePath;
  final String? certificateUrl;

  Certificate({
    required this.id,
    required this.name,
    required this.organization,
    required this.date,
    required this.imagePath,
    this.certificateUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'organization': organization,
      'date': date,
      'imagePath': imagePath,
      'certificateUrl': certificateUrl ?? '',
    };
  }

  factory Certificate.fromMap(Map<String, dynamic> map, String id) {
    return Certificate(
      id: id,
      name: map['name'] ?? '',
      organization: map['organization'] ?? '',
      date: map['date'] ?? '',
      imagePath: map['imagePath'] ?? '',
      certificateUrl: map['certificateUrl'] == '' ? null : map['certificateUrl'],
    );
  }
}
