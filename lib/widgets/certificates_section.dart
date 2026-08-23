import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/certificate.dart';
import '../theme/app_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';

class CertificatesSection extends StatelessWidget {
  CertificatesSection({Key? key}) : super(key: key);

  final _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
      color: AppTheme.background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Certificates & Achievements",
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 60),
              StreamBuilder<List<Certificate>>(
                initialData: const [],
                stream: _firebaseService.getCertificates(),
                builder: (context, snapshot) {
                  final certs = snapshot.data ?? [];
                  if (certs.isEmpty) {
                    return const Text("No certificates added yet.");
                  }

                  return Wrap(
                    spacing: 30,
                    runSpacing: 30,
                    alignment: WrapAlignment.center,
                    children: certs.asMap().entries.map((entry) {
                      int index = entry.key;
                      Certificate cert = entry.value;
                      return Container(
                        width: 300,
                        decoration: BoxDecoration(
                          color: AppTheme.cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                              child: cert.imagePath.startsWith('http') 
                                ? Image.network(cert.imagePath, height: 180, width: double.infinity, fit: BoxFit.cover)
                                : Image.asset(cert.imagePath, height: 180, width: double.infinity, fit: BoxFit.cover),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cert.name,
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    cert.organization,
                                    style: const TextStyle(color: AppTheme.accent),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    cert.date,
                                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                  const SizedBox(height: 16),
                                  if (cert.certificateUrl != null && cert.certificateUrl!.isNotEmpty)
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton(
                                        onPressed: () async {
                                          try {
                                            final uri = Uri.parse(cert.certificateUrl ?? '');
                                            await launchUrl(uri);
                                          } catch (e) {
                                            // ignore
                                          }
                                        },
                                        child: const Text("View Certificate"),
                                      ),
                                    )
                                ],
                              ),
                            ),
                          ],
                        ),
                      ).animate().fade(delay: (200 * index).ms).scale(begin: const Offset(0.9, 0.9));
                    }).toList(),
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
