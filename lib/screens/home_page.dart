import 'package:flutter/material.dart';
import '../widgets/navbar.dart';
import '../widgets/hero_section.dart';
import '../widgets/about_section.dart';
import '../widgets/skills_section.dart';
import '../widgets/projects_section.dart';
import '../widgets/journey_section.dart';
import '../widgets/certificates_section.dart';
import '../widgets/resume_section.dart';
import '../widgets/content_section.dart';
import '../widgets/contact_section.dart';
import '../widgets/footer.dart';
import '../theme/app_theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  
  // Keys for scrolling
  final homeKey = GlobalKey();
  final aboutKey = GlobalKey();
  final skillsKey = GlobalKey();
  final projectsKey = GlobalKey();
  final journeyKey = GlobalKey();
  final certsKey = GlobalKey();
  final resumeKey = GlobalKey();
  final contactKey = GlobalKey();

  void scrollTo(GlobalKey key) {
    if (key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1000;

    return Scaffold(
      key: scaffoldKey,
      endDrawer: isMobile ? _buildDrawer() : null,
      body: Column(
        children: [
          NavBar(
            isMobile: isMobile,
            onMenuTap: () => scaffoldKey.currentState?.openEndDrawer(),
            onNavTap: (String section) {
              if (section == 'Home') scrollTo(homeKey);
              if (section == 'About') scrollTo(aboutKey);
              if (section == 'Skills') scrollTo(skillsKey);
              if (section == 'Projects') scrollTo(projectsKey);
              if (section == 'Journey') scrollTo(journeyKey);
              if (section == 'Certificates') scrollTo(certsKey);
              if (section == 'Resume') scrollTo(resumeKey);
              if (section == 'Contact') scrollTo(contactKey);
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  HeroSection(
                    key: homeKey,
                    onProjectsTap: () => scrollTo(projectsKey),
                  ),
                  AboutSection(key: aboutKey),
                  SkillsSection(key: skillsKey),
                  ProjectsSection(key: projectsKey),
                  JourneySection(key: journeyKey),
                  CertificatesSection(key: certsKey),
                  ResumeSection(key: resumeKey),
                  ContentSection(), // Optional separate key if needed
                  ContactSection(key: contactKey),
                  Footer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const DrawerHeader(
            child: Center(
              child: Text(
                'Menu',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          _drawerItem('Home', homeKey),
          _drawerItem('About', aboutKey),
          _drawerItem('Skills', skillsKey),
          _drawerItem('Projects', projectsKey),
          _drawerItem('Journey', journeyKey),
          _drawerItem('Certificates', certsKey),
          _drawerItem('Resume', resumeKey),
          _drawerItem('Contact', contactKey),
          ListTile(
            title: const Text('Admin Panel', style: TextStyle(fontSize: 18, color: AppTheme.primary)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin');
            },
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(String title, GlobalKey key) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontSize: 18)),
      onTap: () {
        Navigator.pop(context); // Close drawer
        scrollTo(key);
      },
    );
  }
}
