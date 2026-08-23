import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'theme/theme_provider.dart';
import 'screens/home_page.dart';
import 'widgets/custom_cursor.dart';
import 'screens/admin_login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyBonWFAZu_AcDkKEjbfKBeGqrly2ocerOY",
        appId: "1:333099047385:web:d35bb8a814744b063ea1c8",
        messagingSenderId: "333099047385",
        projectId: "suraj-portfolio-cfdff",
        authDomain: "suraj-portfolio-cfdff.firebaseapp.com",
        storageBucket: "suraj-portfolio-cfdff.firebasestorage.app",
        measurementId: "G-WDPK8QJ47G",
      ),
    );
    runApp(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const PortfolioApp(),
      ),
    );
  } catch (e, stack) {
    debugPrint("Firebase init failed: $e");
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text("App Initialization Error: $e", style: const TextStyle(color: Colors.red)),
        ),
      ),
    ));
  }
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Suraj Prajapati - Portfolio',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: const CustomCursorWidget(
            child: HomePage(),
          ),
          routes: {
            '/admin': (context) => const AdminLoginScreen(),
          },
        );
      },
    );
  }
}
