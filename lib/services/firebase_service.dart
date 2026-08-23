import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/project.dart';
import '../models/skill.dart';
import '../models/portfolio_settings.dart';
import '../models/journey_item.dart';
import '../models/certificate.dart';
import '../models/vault_file.dart';
import '../models/contact_message.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- Messages (Contact Form) ---
  Future<void> sendMessage(ContactMessage msg) async {
    await _firestore.collection('messages').add(msg.toMap());
  }

  Stream<List<ContactMessage>> getMessages() {
    return _firestore.collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => ContactMessage.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> deleteMessage(String id) async {
    await _firestore.collection('messages').doc(id).delete();
  }

  static bool _isHardcodedAdmin = false;

  Future<bool> loginAdmin(String email, String password) async {
    final cleanPassword = password.trim().toLowerCase().replaceAll(' ', '');
    if (cleanPassword == "birthday2082006") {
      _isHardcodedAdmin = true;
      return true;
    }
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return cred.user != null;
    } catch (e) {
      print("Login error: $e");
      return false;
    }
  }

  Future<void> logout() async {
    _isHardcodedAdmin = false;
    await _auth.signOut();
  }

  bool get isAdminLoggedIn => _isHardcodedAdmin || _auth.currentUser != null;

  // --- Projects ---
  Stream<List<Project>> getProjects() {
    return _firestore.collection('projects').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Project.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addProject({
    required String title,
    required String description,
    required List<String> technologies,
    required Uint8List imageBytes,
    required String imageExtension,
    String? projectUrl,
    String? githubUrl,
  }) async {
    // 1. Upload Image
    final imageName = 'project_${DateTime.now().millisecondsSinceEpoch}.$imageExtension';
    final ref = _storage.ref().child('project_images/$imageName');
    await ref.putData(imageBytes);
    final imageUrl = await ref.getDownloadURL();

    // 2. Save to Firestore
    final project = Project(
      title: title,
      description: description,
      imagePath: imageUrl,
      technologies: technologies,
      projectUrl: projectUrl,
      githubUrl: githubUrl,
    );
    await _firestore.collection('projects').add(project.toMap());
  }

  Future<void> deleteProject(Project project) async {
    if (project.id != null) {
      // Delete from Firestore
      await _firestore.collection('projects').doc(project.id).delete();
      
      // Delete image from Storage if it's a firebase url
      if (project.imagePath.contains('firebasestorage')) {
        try {
          final ref = _storage.refFromURL(project.imagePath);
          await ref.delete();
        } catch (e) {
          print("Error deleting image: $e");
        }
      }
    }
  }

  // --- File Uploads ---
  Future<String> uploadResume(Uint8List fileBytes, String extension) async {
    final ref = _storage.ref().child('resumes/resume.$extension');
    await ref.putData(fileBytes);
    final url = await ref.getDownloadURL();
    
    // Also save URL to settings
    await _firestore.collection('settings').doc('general').set({
      'resumeUrl': url,
    }, SetOptions(merge: true));
    
    return url;
  }

  Future<String> uploadProfilePhoto(Uint8List fileBytes, String extension) async {
    final ref = _storage.ref().child('profile/photo.$extension');
    await ref.putData(fileBytes);
    final url = await ref.getDownloadURL();
    
    // Also save URL to settings
    await _firestore.collection('settings').doc('general').set({
      'profileImageUrl': url,
    }, SetOptions(merge: true));
    
    return url;
  }

  Stream<String?> getResumeUrl() {
    return _firestore.collection('settings').doc('general').snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return doc.data()!['resumeUrl'] as String?;
      }
      return null;
    });
  }

  // --- Skills ---
  Stream<List<Skill>> getSkills() {
    return _firestore.collection('skills').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Skill.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addSkill(Skill skill) async {
    await _firestore.collection('skills').add(skill.toMap());
  }

  Future<void> deleteSkill(Skill skill) async {
    if (skill.id != null) {
      await _firestore.collection('skills').doc(skill.id).delete();
    }
  }

  // --- General Settings ---
  Stream<PortfolioSettings> getSettings() {
    return _firestore.collection('settings').doc('general').snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return PortfolioSettings.fromMap(doc.data()!);
      }
      return PortfolioSettings.fromMap({}); // Returns default values
    });
  }

  Future<void> updateSettings(PortfolioSettings settings) async {
    await _firestore.collection('settings').doc('general').set(
      settings.toMap(), 
      SetOptions(merge: true)
    );
  }

  // --- Journey ---
  Stream<List<JourneyItem>> getJourney() {
    return _firestore.collection('journey').orderBy('year', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => JourneyItem.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addJourney(JourneyItem item) async {
    await _firestore.collection('journey').add(item.toMap());
  }

  Future<void> deleteJourney(String id) async {
    await _firestore.collection('journey').doc(id).delete();
  }

  // --- Certificates ---
  Stream<List<Certificate>> getCertificates() {
    return _firestore.collection('certificates').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Certificate.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addCertificate({
    required String name,
    required String organization,
    required String date,
    required Uint8List imageBytes,
    required String imageExtension,
    String? certificateUrl,
  }) async {
    final imageName = 'cert_${DateTime.now().millisecondsSinceEpoch}.$imageExtension';
    final ref = _storage.ref().child('certificates/$imageName');
    await ref.putData(imageBytes);
    final imageUrl = await ref.getDownloadURL();

    final cert = Certificate(
      id: '',
      name: name,
      organization: organization,
      date: date,
      imagePath: imageUrl,
      certificateUrl: certificateUrl,
    );
    await _firestore.collection('certificates').add(cert.toMap());
  }

  Future<void> deleteCertificate(Certificate cert) async {
    await _firestore.collection('certificates').doc(cert.id).delete();
    if (cert.imagePath.contains('firebasestorage')) {
      try {
        final ref = _storage.refFromURL(cert.imagePath);
        await ref.delete();
      } catch (e) {
        print("Error deleting cert image: $e");
      }
    }
  }

  // --- Vault ---
  Stream<List<VaultFile>> getVaultFiles() {
    return _firestore.collection('vault').orderBy('uploadDate', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => VaultFile.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> uploadVaultFile({
    required String name,
    required Uint8List fileBytes,
    required String extension,
    required String type,
  }) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_$name';
    final ref = _storage.ref().child('vault/$fileName');
    await ref.putData(fileBytes);
    final url = await ref.getDownloadURL();

    final vaultFile = VaultFile(
      id: '',
      name: name,
      url: url,
      uploadDate: DateTime.now(),
      size: fileBytes.length,
      type: type,
    );
    await _firestore.collection('vault').add(vaultFile.toMap());
  }

  Future<void> deleteVaultFile(VaultFile file) async {
    await _firestore.collection('vault').doc(file.id).delete();
    if (file.url.contains('firebasestorage')) {
      try {
        final ref = _storage.refFromURL(file.url);
        await ref.delete();
      } catch (e) {
        print("Error deleting vault file: $e");
      }
    }
  }
}
