import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import '../models/portfolio_settings.dart';
import '../services/resume_generator.dart';

class HeroSection extends StatefulWidget {
  final VoidCallback? onProjectsTap;
  const HeroSection({Key? key, this.onProjectsTap}) : super(key: key);

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  final _firebaseService = FirebaseService();

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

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
        builder: (context, snapshot) {
          final settings = snapshot.data ?? PortfolioSettings.fromMap({});

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Flex(
                direction: isMobile ? Axis.vertical : Axis.horizontal,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                children: [
                  // Left Content
                  Expanded(
                    flex: isMobile ? 0 : 3,
                    child: Column(
                      crossAxisAlignment: isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Hi, I'm ${settings.name.split(' ').first} 👋",
                          style: const TextStyle(fontSize: 24, color: AppTheme.accent, fontWeight: FontWeight.bold),
                        ).animate().fade(duration: 500.ms).slideY(begin: 0.5, end: 0),
                        const SizedBox(height: 16),
                        Text(
                          settings.title,
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            height: 1.2,
                            fontSize: isMobile ? 40 : 64,
                          ),
                          textAlign: isMobile ? TextAlign.center : TextAlign.left,
                        ).animate().fade(delay: 200.ms, duration: 500.ms).slideY(begin: 0.5, end: 0),
                        const SizedBox(height: 24),
                        
                        // Typing effect
                        SizedBox(
                          height: isMobile ? 120 : 80,
                          child: DefaultTextStyle(
                            style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontSize: 18, height: 1.5),
                            textAlign: isMobile ? TextAlign.center : TextAlign.left,
                            child: AnimatedTextKit(
                              animatedTexts: [
                                TypewriterAnimatedText(
                                  settings.shortBio,
                                  speed: const Duration(milliseconds: 50),
                                ),
                              ],
                              isRepeatingAnimation: false,
                              displayFullTextOnTap: true,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
                          children: [
                            ElevatedButton(
                              onPressed: widget.onProjectsTap, 
                              child: const Text('View My Projects'),
                            ),
                            OutlinedButton(
                              onPressed: () async {
                                try {
                                  await ResumeGenerator.generateAndDownloadResume();
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Could not generate resume: $e')),
                                  );
                                }
                              }, 
                              child: const Text('Download Resume'),
                            ),
                          ],
                        ).animate().fade(delay: 600.ms, duration: 500.ms),
                        const SizedBox(height: 32),
                        Row(
                          mainAxisAlignment: isMobile ? MainAxisAlignment.center : MainAxisAlignment.start,
                          children: [
                            if (settings.githubUrl.isNotEmpty) _socialIcon(FontAwesomeIcons.github, settings.githubUrl),
                            if (settings.linkedinUrl.isNotEmpty) _socialIcon(FontAwesomeIcons.linkedinIn, settings.linkedinUrl),
                            if (settings.instagramUrl.isNotEmpty) _socialIcon(FontAwesomeIcons.instagram, settings.instagramUrl),
                            if (settings.youtubeUrl.isNotEmpty) _socialIcon(FontAwesomeIcons.youtube, settings.youtubeUrl),
                          ],
                        ).animate().fade(delay: 800.ms, duration: 500.ms),
                        const SizedBox(height: 48),
                        _buildStats(isMobile, settings).animate().fade(delay: 1000.ms, duration: 500.ms),
                      ],
                    ),
                  ),
                  
                  if (isMobile) const SizedBox(height: 60),

                  // Right Content (Illustration placeholder + Floating Particles)
                  Expanded(
                    flex: isMobile ? 0 : 2,
                    child: Center(
                      child: Container(
                        height: 350,
                        width: 350,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.cardColor,
                          border: Border.all(color: AppTheme.primary.withOpacity(0.3), width: 4),
                          image: const DecorationImage(
                            image: AssetImage('assets/images/profile.jpg'),
                            fit: BoxFit.cover,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withOpacity(0.2),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ).animate().fade(delay: 500.ms, duration: 800.ms),
                  ),
                ],
              ),
            ),
          );
        }
      ),
    );
  }

  Widget _socialIcon(IconData icon, String url) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: IconButton(
        icon: FaIcon(icon),
        hoverColor: AppTheme.primary.withOpacity(0.2),
        onPressed: () async {
          String finalUrl = url;
          if (!finalUrl.startsWith('http') && !finalUrl.startsWith('https')) {
            finalUrl = 'https://$finalUrl';
          }
          final uri = Uri.parse(finalUrl);
          await launchUrl(uri);
        },
      ),
    );
  }

  Widget _buildStats(bool isMobile, PortfolioSettings settings) {
    return Wrap(
      spacing: 24,
      runSpacing: 24,
      alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
      children: [
        _statCard("SQL Projects", settings.sqlProjects),
        _statCard("Excel Projects", settings.excelProjects),
        _statCard("Learning Days", settings.learningDays),
        _statCard("Skills", settings.skillsCount),
      ],
    );
  }

  Widget _statCard(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 14),
        ),
      ],
    );
  }
}
