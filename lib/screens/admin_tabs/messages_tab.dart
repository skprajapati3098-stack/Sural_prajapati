import 'package:flutter/material.dart';
import '../../services/firebase_service.dart';
import '../../models/contact_message.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class MessagesTab extends StatelessWidget {
  MessagesTab({Key? key}) : super(key: key);

  final _firebaseService = FirebaseService();

  void _deleteMessage(BuildContext context, ContactMessage msg) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Message'),
        content: Text('Are you sure you want to delete this message from ${msg.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      )
    );

    if (confirm == true && msg.id != null) {
      await _firebaseService.deleteMessage(msg.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Inbox Messages", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              StreamBuilder<List<ContactMessage>>(
                stream: _firebaseService.getMessages(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final messages = snapshot.data ?? [];
                  
                  if (messages.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(40.0),
                        child: Center(
                          child: Text("No messages yet. When someone fills the contact form, it will appear here.", style: TextStyle(color: Colors.grey, fontSize: 16)),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: messages.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final dateString = DateFormat('MMM dd, yyyy - hh:mm a').format(msg.timestamp);
                      
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(child: Text(msg.name[0].toUpperCase())),
                                      const SizedBox(width: 16),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(msg.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                          Text(msg.email, style: const TextStyle(color: Colors.grey)),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(dateString, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.reply, color: Colors.blue),
                                            tooltip: 'Reply via Email',
                                            onPressed: () async {
                                              final uri = Uri.parse('mailto:${msg.email}');
                                              await launchUrl(uri);
                                            },
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete, color: Colors.red),
                                            tooltip: 'Delete Message',
                                            onPressed: () => _deleteMessage(context, msg),
                                          ),
                                        ],
                                      )
                                    ],
                                  )
                                ],
                              ),
                              const Divider(height: 32),
                              Text(msg.message, style: const TextStyle(fontSize: 16, height: 1.5)),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }
              )
            ],
          ),
        ),
      ),
    );
  }
}
