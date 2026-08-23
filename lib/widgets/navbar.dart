import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../theme/theme_provider.dart';

class NavBar extends StatelessWidget {
  final bool isMobile;
  final VoidCallback onMenuTap;
  final Function(String) onNavTap;

  const NavBar({
    Key? key,
    required this.isMobile,
    required this.onMenuTap,
    required this.onNavTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      color: AppTheme.background.withOpacity(0.95), // Slight transparency for sticky effect
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo/Name
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => onNavTap('Home'),
              child: Text(
                PortfolioData.name,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  foreground: Paint()..shader = AppTheme.primaryGradient.createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
                ),
              ),
            ),
          ),
          if (isMobile)
            IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: onMenuTap,
            )
          else
            Row(
              children: [
                _navItem('Home', context),
                _navItem('About', context),
                _navItem('Skills', context),
                _navItem('Projects', context),
                _navItem('Journey', context),
                _navItem('Certificates', context),
                _navItem('Resume', context),
                _navItem('Contact', context),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.admin_panel_settings, color: AppTheme.primary),
                  tooltip: 'Admin Panel',
                  onPressed: () => Navigator.pushNamed(context, '/admin'),
                ),
                const SizedBox(width: 8),
                _themeToggle(context),
              ],
            ),
        ],
      ),
    );
  }

  Widget _themeToggle(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return IconButton(
      icon: Icon(
        themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
        
      ),
      onPressed: () {
        themeProvider.toggleTheme();
      },
    );
  }

  Widget _navItem(String title, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextButton(
        onPressed: () => onNavTap(title),
        style: TextButton.styleFrom(
          foregroundColor: AppTheme.textSecondary,
        ),
        child: Text(
          title,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
