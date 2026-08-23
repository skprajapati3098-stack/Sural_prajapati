import 'package:flutter/material.dart';
import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/firebase_service.dart';
import '../models/portfolio_settings.dart';
import '../services/resume_generator.dart';

class ResumeSection extends StatelessWidget {
  ResumeSection({Key? key}) : super(key: key);
  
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
                "My Resume",
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 60),
              StreamBuilder<PortfolioSettings>(
                stream: _firebaseService.getSettings(),
                builder: (context, snapshot) {
                  final settings = snapshot.data;
                  final name = settings?.name ?? PortfolioData.name;
                  final title = settings?.title ?? PortfolioData.title;
                  final email = settings?.email ?? "";
                  final mobile = settings?.mobile ?? "";
                  
                  // Calculate Age based on 20/08/2006
                  final dob = DateTime(2006, 8, 20);
                  final today = DateTime.now();
                  int age = today.year - dob.year;
                  if (today.month < dob.month || (today.month == dob.month && today.day < dob.day)) {
                    age--;
                  }

                  return Container(
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.primary.withOpacity(0.5)),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withOpacity(0.1),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: AppTheme.primary.withOpacity(0.1),
                          child: const Icon(Icons.person, size: 60, color: AppTheme.primary),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          name,
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          title,
                          style: const TextStyle(fontSize: 18, color: AppTheme.accent),
                        ),
                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 40,
                          runSpacing: 20,
                          alignment: WrapAlignment.center,
                          children: [
                            _buildInfoItem(Icons.cake, "Age", "$age Years"),
                            if (email.isNotEmpty) _buildInfoItem(Icons.email, "Email", email),
                            if (mobile.isNotEmpty) _buildInfoItem(Icons.phone, "Phone", mobile),
                            _buildInfoItem(Icons.school, "Education", PortfolioData.education),
                          ],
                        ),
                        const SizedBox(height: 40),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          alignment: WrapAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              icon: const Icon(Icons.download),
                              label: const Text("Download Resume"),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              ),
                              onPressed: () async {
                                try {
                                  await ResumeGenerator.generateAndDownloadResume();
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Could not generate resume: $e')),
                                  );
                                }
                              },
                            ),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.visibility),
                              label: const Text("View Resume"),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              ),
                              onPressed: () async {
                                try {
                                  await ResumeGenerator.generateAndDownloadResume();
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Could not generate resume: $e')),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fade(duration: 500.ms).slideY(begin: 0.2);
                }
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.secondary),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
