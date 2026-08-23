class VaultFile {
  final String id;
  final String name;
  final String url;
  final DateTime uploadDate;
  final int size; // in bytes
  final String type; // 'image', 'pdf', 'document', etc.

  VaultFile({
    required this.id,
    required this.name,
    required this.url,
    required this.uploadDate,
    required this.size,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'url': url,
      'uploadDate': uploadDate.toIso8601String(),
      'size': size,
      'type': type,
    };
  }

  factory VaultFile.fromMap(Map<String, dynamic> map, String id) {
    return VaultFile(
      id: id,
      name: map['name'] ?? '',
      url: map['url'] ?? '',
      uploadDate: map['uploadDate'] != null ? DateTime.parse(map['uploadDate']) : DateTime.now(),
      size: map['size'] ?? 0,
      type: map['type'] ?? 'file',
    );
  }
}
