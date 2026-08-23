class Project {
  final String? id;
  final String title;
  final String description;
  final String imagePath;
  final List<String> technologies;
  final String? projectUrl;
  final String? githubUrl;

  Project({
    this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.technologies,
    this.projectUrl,
    this.githubUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'imagePath': imagePath,
      'technologies': technologies,
      'projectUrl': projectUrl,
      'githubUrl': githubUrl,
    };
  }

  factory Project.fromMap(Map<String, dynamic> map, String id) {
    return Project(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imagePath: map['imagePath'] ?? '',
      technologies: List<String>.from(map['technologies'] ?? []),
      projectUrl: map['projectUrl'],
      githubUrl: map['githubUrl'],
    );
  }
}
