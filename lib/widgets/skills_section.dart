import 'package:flutter/material.dart';
import '../data/portfolio_data.dart';
import '../models/skill.dart';
import '../theme/app_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:fl_chart/fl_chart.dart';
import '../services/firebase_service.dart';

class SkillsSection extends StatelessWidget {
  SkillsSection({Key? key}) : super(key: key);
  
  final _firebaseService = FirebaseService();

  Widget _buildSkillsChart(BuildContext context, List<Skill> skills) {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withOpacity(0.1)),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 1.0,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${skills[group.x.toInt()].name}\n${(rod.toY * 100).toInt()}%',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (double value, TitleMeta meta) {
                  if (value.toInt() >= skills.length) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      skills[value.toInt()].name,
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                },
                reservedSize: 30,
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: skills.asMap().entries.map((entry) {
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: entry.value.progress,
                  color: AppTheme.primary,
                  width: 20,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                )
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    int crossAxisCount = 4;
    if (width < 600) crossAxisCount = 1;
    else if (width < 900) crossAxisCount = 2;
    else if (width < 1200) crossAxisCount = 3;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
      color: AppTheme.cardColor.withOpacity(0.3),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
            child: StreamBuilder<List<Skill>>(
              initialData: const [],
              stream: _firebaseService.getSkills(),
              builder: (context, snapshot) {
                final skills = snapshot.data ?? PortfolioData.skills;
                if (skills.isEmpty) {
                  return const Center(child: Text("Skills coming soon..."));
                }
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Data Analytics Proficiency",
                      style: Theme.of(context).textTheme.displayMedium,
                    ).animate().fade().slideY(),
                    const SizedBox(height: 40),
                    _buildSkillsChart(context, skills).animate().fade(delay: 200.ms).scale(),
                    const SizedBox(height: 60),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 24,
                        mainAxisSpacing: 24,
                        childAspectRatio: 1.5,
                      ),
                      itemCount: skills.length,
                      itemBuilder: (context, index) {
                        return SkillCard(skill: skills[index])
                            .animate()
                            .fade(delay: (50 * index).ms)
                            .slideY(begin: 0.2, end: 0);
                      },
                    ),
                  ],
                );
              }
            ),
          ),
        ),
    );
  }
}

class SkillCard extends StatefulWidget {
  final Skill skill;
  const SkillCard({Key? key, required this.skill}) : super(key: key);

  @override
  State<SkillCard> createState() => _SkillCardState();
}

class _SkillCardState extends State<SkillCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  const Icon(Icons.star, color: AppTheme.primary, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    widget.skill.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                widget.skill.description,
                style: const TextStyle(fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Progress", style: TextStyle(fontSize: 12)),
                  Text("${(widget.skill.progress * 100).toInt()}%", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: widget.skill.progress,
                backgroundColor: AppTheme.background,
                color: AppTheme.primary,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ],
          ),
        ),
      )
      .animate(target: _isHovered ? 1 : 0)
      .scaleXY(end: 1.05, duration: 200.ms)
      .boxShadow(
        end: BoxShadow(
          color: AppTheme.primary.withOpacity(0.2),
          blurRadius: 15,
          spreadRadius: 1,
        ),
      ),
    );
  }
}
