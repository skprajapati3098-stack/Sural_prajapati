import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/journey_item.dart';
import '../theme/app_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';

class JourneySection extends StatelessWidget {
  JourneySection({Key? key}) : super(key: key);

  final _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
      color: AppTheme.cardColor.withOpacity(0.3),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "My Learning Journey",
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 60),
              StreamBuilder<List<JourneyItem>>(
                initialData: const [],
                stream: _firebaseService.getJourney(),
                builder: (context, snapshot) {
                  final items = snapshot.data ?? [];
                  if (items.isEmpty) {
                    return const Text("No journey milestones added yet.");
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 30),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                if (index != items.length - 1)
                                  Container(
                                    width: 2,
                                    height: 80,
                                    color: AppTheme.primary.withOpacity(0.3),
                                  )
                              ],
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.year,
                                    style: const TextStyle(fontSize: 16, color: AppTheme.accent, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Card(
                                    elevation: 0,
                                    color: AppTheme.cardColor,
                                    child: Padding(
                                      padding: const EdgeInsets.all(20.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            style: const TextStyle(fontSize: 18),
                                          ),
                                          if (item.description.isNotEmpty) ...[
                                            const SizedBox(height: 8),
                                            Text(
                                              item.description,
                                              style: const TextStyle(color: Colors.grey),
                                            ),
                                          ]
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ).animate().fade(delay: (200 * index).ms).slideX(begin: 0.1);
                    },
                  );
                }
              )
            ],
          ).animate().fade().slideY(),
        ),
      ),
    );
  }
}
