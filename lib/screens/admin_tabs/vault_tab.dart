import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:typed_data';
import '../../models/vault_file.dart';
import '../../services/firebase_service.dart';

class VaultTab extends StatefulWidget {
  @override
  _VaultTabState createState() => _VaultTabState();
}

class _VaultTabState extends State<VaultTab> {
  final _firebaseService = FirebaseService();
  bool _isUploading = false;
  String? _uploadStatus;

  Future<void> _pickAndUploadFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _isUploading = true;
        _uploadStatus = "Uploading ${result.files.single.name}...";
      });
      
      try {
        final name = result.files.single.name;
        final ext = result.files.single.extension ?? 'unknown';
        final bytes = result.files.single.bytes!;
        
        String type = 'file';
        if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext.toLowerCase())) type = 'image';
        if (ext.toLowerCase() == 'pdf') type = 'pdf';
        
        await _firebaseService.uploadVaultFile(
          name: name,
          fileBytes: bytes,
          extension: ext,
          type: type,
        );
        setState(() => _uploadStatus = "Upload complete!");
      } catch (e) {
        setState(() => _uploadStatus = "Upload failed: $e");
      } finally {
        setState(() => _isUploading = false);
      }
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return "$bytes B";
    if (bytes < 1024 * 1024) return "${(bytes / 1024).toStringAsFixed(1)} KB";
    return "${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB";
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Digital Vault (DigiLocker)", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const Text("Upload your documents, PDFs, or images here to get shareable links.", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.upload_file),
            label: const Text("Upload New File"),
            onPressed: _isUploading ? null : _pickAndUploadFile,
          ),
          if (_uploadStatus != null) ...[
            const SizedBox(height: 8),
            Text(_uploadStatus!, style: TextStyle(color: _isUploading ? Colors.orange : Colors.green)),
          ],
          const SizedBox(height: 40),
          const Text("Your Vault Files", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          StreamBuilder<List<VaultFile>>(
            stream: _firebaseService.getVaultFiles(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const CircularProgressIndicator();
              final items = snapshot.data ?? [];
              if (items.isEmpty) return const Text("Your vault is empty.");
              
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 350,
                  childAspectRatio: 2.5,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final file = items[index];
                  IconData icon = Icons.insert_drive_file;
                  if (file.type == 'image') icon = Icons.image;
                  if (file.type == 'pdf') icon = Icons.picture_as_pdf;
                  
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Icon(icon, size: 40, color: Colors.blueAccent),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  file.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  "${_formatSize(file.size)} • ${file.uploadDate.day}/${file.uploadDate.month}/${file.uploadDate.year}",
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.copy, size: 18),
                                    tooltip: "Copy Link",
                                    onPressed: () {
                                      Clipboard.setData(ClipboardData(text: file.url));
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Link copied to clipboard!")));
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.download, size: 18),
                                    tooltip: "Download/Open",
                                    onPressed: () async {
                                      try {
                                        await launchUrl(Uri.parse(file.url));
                                      } catch (e) {}
                                    },
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                                tooltip: "Delete",
                                onPressed: () => _firebaseService.deleteVaultFile(file),
                              ),
                            ],
                          )
                        ],
                      ),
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
