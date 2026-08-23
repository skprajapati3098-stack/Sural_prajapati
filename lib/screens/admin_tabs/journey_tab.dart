import 'package:flutter/material.dart';
import '../../models/journey_item.dart';
import '../../services/firebase_service.dart';

class JourneyTab extends StatefulWidget {
  @override
  _JourneyTabState createState() => _JourneyTabState();
}

class _JourneyTabState extends State<JourneyTab> {
  final _firebaseService = FirebaseService();
  final _yearController = TextEditingController();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  bool _isAdding = false;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Add New Journey Milestone", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(controller: _yearController, decoration: const InputDecoration(labelText: "Year (e.g. 2026)")),
          const SizedBox(height: 8),
          TextField(controller: _titleController, decoration: const InputDecoration(labelText: "Event / Title")),
          const SizedBox(height: 8),
          TextField(controller: _descController, decoration: const InputDecoration(labelText: "Description (optional)")),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _isAdding ? null : () async {
              if (_yearController.text.isNotEmpty && _titleController.text.isNotEmpty) {
                setState(() => _isAdding = true);
                final item = JourneyItem(
                  id: '',
                  year: _yearController.text,
                  title: _titleController.text,
                  description: _descController.text,
                );
                await _firebaseService.addJourney(item);
                _yearController.clear();
                _titleController.clear();
                _descController.clear();
                setState(() => _isAdding = false);
              }
            },
            child: _isAdding ? const CircularProgressIndicator() : const Text("Add Milestone"),
          ),
          const SizedBox(height: 40),
          const Text("Existing Milestones", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          StreamBuilder<List<JourneyItem>>(
            stream: _firebaseService.getJourney(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const CircularProgressIndicator();
              final items = snapshot.data ?? [];
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    title: Text("${item.year} - ${item.title}"),
                    subtitle: Text(item.description),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _firebaseService.deleteJourney(item.id),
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
