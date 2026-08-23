import 'package:cloud_firestore/cloud_firestore.dart';

class ContactMessage {
  final String? id;
  final String name;
  final String email;
  final String message;
  final DateTime timestamp;

  ContactMessage({
    this.id,
    required this.name,
    required this.email,
    required this.message,
    required this.timestamp,
  });

  factory ContactMessage.fromMap(Map<String, dynamic> map, String id) {
    return ContactMessage(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      message: map['message'] ?? '',
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'message': message,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
