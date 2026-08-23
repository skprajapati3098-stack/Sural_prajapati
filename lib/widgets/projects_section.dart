import 'package:flutter/material.dart';
import '../data/portfolio_data.dart';
import '../models/project.dart';
import '../theme/app_theme.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/firebase_service.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({Key? key}) : super(key: key);
  
  static final _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    int crossAxisCount = 3;
    if (width < 700) crossAxisCount = 1;
    else if (width < 1100) crossAxisCount = 2;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "My Projects",
                style: Theme.of(context).textTheme.displayMedium,
              ).animate().fade().slideY(),
              const SizedBox(height: 60),
              StreamBuilder<List<Project>>(
                initialData: const [],
                stream: _firebaseService.getProjects(),
                builder: (context, snapshot) {
                  final projects = snapshot.data ?? PortfolioData.projects; // fallback
                  if (projects.isEmpty) {
                    return const Center(child: Text("Projects coming soon."));
                  }
                  
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 30,
                      mainAxisSpacing: 30,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: projects.length,
                    itemBuilder: (context, index) {
                      return ProjectCard(project: projects[index])
                          .animate()
                          .fade(delay: (100 * index).ms)
                          .slideY(begin: 0.2, end: 0);
                    },
                  );
                }
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProjectCard extends StatefulWidget {
  final Project project;
  const ProjectCard({Key? key, required this.project}) : super(key: key);

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Placeholder
            Container(
              height: 180,
              width: double.infinity,
              color: Theme.of(context).scaffoldBackgroundColor,
              child: widget.project.imagePath.startsWith('http')
                  ? Image.network(widget.project.imagePath, fit: BoxFit.cover)
                  : const Center(child: Icon(Icons.image, size: 50)),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.project.title,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.project.description,
                    style: const TextStyle(fontSize: 14),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.project.technologies.map((tech) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                      ),
                      child: Text(tech, style: const TextStyle(fontSize: 12, color: AppTheme.accent)),
                    )).toList(),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        if (widget.project.projectUrl != null) {
                          final uri = Uri.parse(widget.project.projectUrl!);
                          await launchUrl(uri);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text("View Project"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (widget.project.githubUrl != null)
                    IconButton(
                      icon: const FaIcon(FontAwesomeIcons.github),
                      onPressed: () async {
                        final uri = Uri.parse(widget.project.githubUrl!);
                        await launchUrl(uri);
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: AppTheme.background,
                      ),
                    )
                ],
              ),
            ),
          ],
        ),
      )
      .animate(target: _isHovered ? 1 : 0)
      .scaleXY(end: 1.05, duration: 200.ms)
      .boxShadow(
        end: BoxShadow(
          color: AppTheme.primary.withOpacity(0.3),
          blurRadius: 20,
          spreadRadius: 2,
        ),
      ),
    );
  }
}
