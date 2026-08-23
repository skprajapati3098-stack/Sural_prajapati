import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/firebase_service.dart';
import '../models/portfolio_settings.dart';

class ContentSection extends StatelessWidget {
  ContentSection({Key? key}) : super(key: key);

  final _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 800;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
      child: StreamBuilder<PortfolioSettings>(
        stream: _firebaseService.getSettings(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final settings = snapshot.data ?? PortfolioSettings.fromMap({});
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "My Content",
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  const SizedBox(height: 60),
                  Wrap(
                    spacing: 30,
                    runSpacing: 30,
                    alignment: WrapAlignment.center,
                    children: [
                      if (settings.youtubeUrl.isNotEmpty) _contentCard(
                        context,
                        "YouTube",
                        "I share my learning journey, Excel tutorials and practical projects.",
                        FontAwesomeIcons.youtube,
                        Colors.red,
                        isMobile,
                        settings.youtubeUrl,
                      ),
                      if (settings.instagramUrl.isNotEmpty) _contentCard(
                        context,
                        "Instagram",
                        "Short-form educational and learning content.",
                        FontAwesomeIcons.instagram,
                        Colors.pink,
                        isMobile,
                        settings.instagramUrl,
                      ),
                      if (settings.githubUrl.isNotEmpty) _contentCard(
                        context,
                        "GitHub",
                        "Explore my open-source projects and code.",
                        FontAwesomeIcons.github,
                        Colors.white,
                        isMobile,
                        settings.githubUrl,
                      ),
                      if (settings.mobile.isNotEmpty) _contentCard(
                        context,
                        "WhatsApp",
                        "Chat with me directly on WhatsApp.",
                        FontAwesomeIcons.whatsapp,
                        Colors.green,
                        isMobile,
                        "https://wa.me/${settings.mobile.replaceAll(RegExp(r'[^0-9]'), '')}",
                      ),
                    ],
                  )
                ],
              ).animate().fade(duration: 500.ms).scaleXY(begin: 0.9),
            ),
          );
        }
      ),
    );
  }

  Widget _contentCard(BuildContext context, String title, String desc, IconData icon, Color iconColor, bool isMobile, String url) {
    return Container(
      width: isMobile ? double.infinity : 300,
      margin: EdgeInsets.all(isMobile ? 12 : 16),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primary.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          FaIcon(icon, size: 48, color: iconColor),
          const SizedBox(height: 24),
          Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text(
            desc,
            style: const TextStyle(height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () async {
              try {
                // Ensure URL has http or https
                String finalUrl = url;
                if (!finalUrl.startsWith('http') && !finalUrl.startsWith('https')) {
                  finalUrl = 'https://$finalUrl';
                }
                final uri = Uri.parse(finalUrl);
                await launchUrl(uri);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Could not open link: $url')),
                );
              }
            },
            child: const Text("Visit"),
          )
        ],
      ),
    );
  }
}
