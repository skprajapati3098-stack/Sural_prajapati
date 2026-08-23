import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/firebase_service.dart';
import '../models/portfolio_settings.dart';
import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';

class Footer extends StatelessWidget {
  Footer({Key? key}) : super(key: key);
  
  final _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 800;

    return StreamBuilder<PortfolioSettings>(
      stream: _firebaseService.getSettings(),
      builder: (context, snapshot) {
        final settings = snapshot.data ?? PortfolioSettings.fromMap({});
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
          color: AppTheme.background,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                children: [
                  Flex(
                    direction: isMobile ? Axis.vertical : Axis.horizontal,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                        children: [
                          Text(
                            settings.name.isNotEmpty ? settings.name : PortfolioData.name,
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primary),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Learning. Building. Growing.",
                            style: TextStyle(),
                          ),
                        ],
                      ),
                      if (isMobile) const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (settings.githubUrl.isNotEmpty) _socialIcon(FontAwesomeIcons.github, settings.githubUrl),
                          if (settings.linkedinUrl.isNotEmpty) _socialIcon(FontAwesomeIcons.linkedinIn, settings.linkedinUrl),
                          if (settings.instagramUrl.isNotEmpty) _socialIcon(FontAwesomeIcons.instagram, settings.instagramUrl),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  const Divider(color: AppTheme.cardColor),
                  const SizedBox(height: 20),
                  Flex(
                    direction: isMobile ? Axis.vertical : Axis.horizontal,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "© ${DateTime.now().year} ${settings.name.isNotEmpty ? settings.name : PortfolioData.name}. All rights reserved.",
                        style: const TextStyle(fontSize: 14),
                      ),
                      if (isMobile) const SizedBox(height: 16),
                      const Text(
                        "Built with Flutter ❤️",
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _socialIcon(IconData icon, String url) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: IconButton(
        icon: FaIcon(icon),
        onPressed: () async {
          try {
            final uri = Uri.parse(url);
            await launchUrl(uri);
          } catch (e) {
            // ignore
          }
        },
      ),
    );
  }
}
