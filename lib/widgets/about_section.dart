import 'package:flutter/material.dart';
import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../services/firebase_service.dart';
import '../models/portfolio_settings.dart';
import '../models/skill.dart';

class AboutSection extends StatelessWidget {
  AboutSection({Key? key}) : super(key: key);

  final _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 800;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
      child: StreamBuilder<PortfolioSettings>(
        initialData: PortfolioSettings.fromMap({}),
        stream: _firebaseService.getSettings(),
        builder: (context, settingsSnapshot) {
          final settings = settingsSnapshot.data ?? PortfolioSettings.fromMap({});
          
          return StreamBuilder<List<Skill>>(
            initialData: const [],
            stream: _firebaseService.getSkills(),
            builder: (context, skillsSnapshot) {
              final skills = skillsSnapshot.data ?? [];
              
              String finalAboutMe = settings.aboutMe.isNotEmpty ? settings.aboutMe : PortfolioData.aboutMe;
              if (skills.isNotEmpty) {
                final skillNames = skills.map((s) => s.name).toList();
                String skillsStr = skillNames.length == 1 
                    ? skillNames.first 
                    : '${skillNames.sublist(0, skillNames.length - 1).join(', ')} and ${skillNames.last}';
                
                if (finalAboutMe.contains('[SKILLS]')) {
                  finalAboutMe = finalAboutMe.replaceAll('[SKILLS]', skillsStr);
                } else {
                  finalAboutMe = finalAboutMe.replaceAll(
                    'SQL, Excel, Python, Power BI and Data Analytics', 
                    skillsStr
                  );
                }
              }

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "About Me",
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const SizedBox(height: 60),
                      Flex(
                        direction: isMobile ? Axis.vertical : Axis.horizontal,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Photo Section
                          Expanded(
                            flex: isMobile ? 0 : 2,
                            child: isMobile ? const SizedBox() : Center(
                              child: Container(
                                height: 300,
                                width: 300,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.cardColor,
                                  border: Border.all(color: AppTheme.primary.withOpacity(0.3), width: 4),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primary.withOpacity(0.2),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: settings.profileImageUrl.isNotEmpty
                                      ? Image.network(
                                          settings.profileImageUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => Image.asset(
                                            'assets/images/profile.jpg',
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : Image.asset(
                                          'assets/images/profile.jpg',
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              color: AppTheme.cardColor,
                                              child: const Center(
                                                child: Icon(Icons.person, size: 100, color: AppTheme.textSecondary),
                                              ),
                                            );
                                          },
                                        ),
                                ),
                              ),
                            ),
                          ).animate().fadeIn(duration: 800.ms, delay: 200.ms).slideX(begin: -0.2),
                          
                          if (isMobile) const SizedBox(height: 40) else const SizedBox(width: 60),
                          
                          // Text Section
                          Expanded(
                            flex: isMobile ? 0 : 3,
                            child: Column(
                              crossAxisAlignment: isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                              children: [
                                Text(
                                  finalAboutMe,
                                  style: const TextStyle(fontSize: 16, height: 1.6),
                                  textAlign: isMobile ? TextAlign.center : TextAlign.left,
                                ),
                        const SizedBox(height: 32),
                        
                        // Info cards
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
                          children: [
                            _infoCard("Education", PortfolioData.education),
                            _infoCard("Currently Learning", PortfolioData.learning),
                            _infoCard("Main Goal", PortfolioData.goal),
                            _infoCard("Learning Approach", PortfolioData.approach),
                          ],
                        ),
                        
                        const SizedBox(height: 32),
                        ElevatedButton(
                          onPressed: () {},
                          child: const Text("View My Journey"),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            ],
          ).animate().fade(duration: 500.ms).slideY(begin: 0.1),
        ),
      );
            }
          );
        }
      ),
    );
  }

  Widget _infoCard(String title, String value) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
