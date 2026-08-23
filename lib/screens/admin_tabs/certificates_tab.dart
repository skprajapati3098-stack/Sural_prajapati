import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';
import '../../models/certificate.dart';
import '../../services/firebase_service.dart';

class CertificatesTab extends StatefulWidget {
  @override
  _CertificatesTabState createState() => _CertificatesTabState();
}

class _CertificatesTabState extends State<CertificatesTab> {
  final _firebaseService = FirebaseService();
  final _nameController = TextEditingController();
  final _orgController = TextEditingController();
  final _dateController = TextEditingController();
  final _urlController = TextEditingController();
  
  Uint8List? _imageBytes;
  String? _imageExt;
  bool _isAdding = false;

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _imageBytes = result.files.single.bytes;
        _imageExt = result.files.single.extension ?? 'jpg';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Add New Certificate", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Certificate Name")),
          const SizedBox(height: 8),
          TextField(controller: _orgController, decoration: const InputDecoration(labelText: "Organization (e.g. Coursera)")),
          const SizedBox(height: 8),
          TextField(controller: _dateController, decoration: const InputDecoration(labelText: "Date (e.g. August 2026)")),
          const SizedBox(height: 8),
          TextField(controller: _urlController, decoration: const InputDecoration(labelText: "Credential URL (Optional)")),
          const SizedBox(height: 16),
          Row(
            children: [
              ElevatedButton(
                onPressed: _pickImage,
                child: const Text("Select Certificate Image"),
              ),
              const SizedBox(width: 16),
              if (_imageBytes != null) const Text("Image selected!"),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _isAdding ? null : () async {
              if (_nameController.text.isNotEmpty && _orgController.text.isNotEmpty && _imageBytes != null) {
                setState(() => _isAdding = true);
                await _firebaseService.addCertificate(
                  name: _nameController.text,
                  organization: _orgController.text,
                  date: _dateController.text,
                  certificateUrl: _urlController.text.isNotEmpty ? _urlController.text : null,
                  imageBytes: _imageBytes!,
                  imageExtension: _imageExt!,
                );
                _nameController.clear();
                _orgController.clear();
                _dateController.clear();
                _urlController.clear();
                setState(() {
                  _imageBytes = null;
                  _imageExt = null;
                  _isAdding = false;
                });
              }
            },
            child: _isAdding ? const CircularProgressIndicator() : const Text("Add Certificate"),
          ),
          const SizedBox(height: 40),
          const Text("Existing Certificates", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          StreamBuilder<List<Certificate>>(
            stream: _firebaseService.getCertificates(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const CircularProgressIndicator();
              final items = snapshot.data ?? [];
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final cert = items[index];
                  return ListTile(
                    title: Text(cert.name),
                    subtitle: Text("${cert.organization} • ${cert.date}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _firebaseService.deleteCertificate(cert),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
