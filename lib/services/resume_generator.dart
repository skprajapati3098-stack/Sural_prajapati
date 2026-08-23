import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/portfolio_settings.dart';
import '../models/skill.dart';
import '../models/project.dart';
import '../models/journey_item.dart';
import '../models/certificate.dart';
import '../data/portfolio_data.dart';

class ResumeGenerator {
  static Future<void> generateAndDownloadResume() async {
    PortfolioSettings settings;
    List<Skill> skills;
    List<Project> projects;
    List<JourneyItem> journey;
    List<Certificate> certificates;

    // Fetch Settings
    try {
      final settingsDoc = await FirebaseFirestore.instance.collection('settings').doc('general').get();
      settings = settingsDoc.exists && settingsDoc.data() != null 
          ? PortfolioSettings.fromMap(settingsDoc.data()!) 
          : PortfolioSettings.fromMap({});
    } catch (e) {
      settings = PortfolioSettings.fromMap({});
    }

    // Fetch Skills
    try {
      final skillsSnap = await FirebaseFirestore.instance.collection('skills').get();
      skills = skillsSnap.docs.map((doc) => Skill.fromMap(doc.data(), doc.id)).toList();
    } catch (e) {
      skills = PortfolioData.skills;
    }
    
    // Fetch Projects
    try {
      final projectsSnap = await FirebaseFirestore.instance.collection('projects').get();
      projects = projectsSnap.docs.map((doc) => Project.fromMap(doc.data(), doc.id)).toList();
    } catch (e) {
      projects = PortfolioData.projects;
    }
    
    // Fetch Journey (Education)
    try {
      final journeySnap = await FirebaseFirestore.instance.collection('journey').orderBy('year', descending: true).get();
      journey = journeySnap.docs.map((doc) => JourneyItem.fromMap(doc.data(), doc.id)).toList();
    } catch (e) {
      journey = PortfolioData.journey;
    }
    
    // Fetch Certificates
    try {
      final certSnap = await FirebaseFirestore.instance.collection('certificates').get();
      certificates = certSnap.docs.map((doc) => Certificate.fromMap(doc.data(), doc.id)).toList();
    } catch (e) {
      certificates = PortfolioData.certificates;
    }

    final pdf = pw.Document();

    pw.Widget _sectionHeader(String title) {
      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(height: 16),
          pw.Text(title.toUpperCase(), style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
          pw.Divider(color: PdfColors.blueGrey300, thickness: 1),
          pw.SizedBox(height: 8),
        ],
      );
    }

    pw.Widget _bulletPoint(String text) {
      return pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text("• ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
          pw.Expanded(child: pw.Text(text, style: const pw.TextStyle(fontSize: 11, lineSpacing: 1.5))),
        ],
      );
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Center(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Text(settings.name.toUpperCase(), style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                  pw.SizedBox(height: 4),
                  pw.Text(settings.title, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                  pw.SizedBox(height: 8),
                  pw.Wrap(
                    alignment: pw.WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (settings.email.isNotEmpty) pw.Text("Email: ${settings.email}", style: const pw.TextStyle(fontSize: 10)),
                      if (settings.mobile.isNotEmpty) pw.Text("Phone: ${settings.mobile}", style: const pw.TextStyle(fontSize: 10)),
                      if (settings.dob.isNotEmpty) pw.Text("DOB: ${settings.dob}", style: const pw.TextStyle(fontSize: 10)),
                      if (settings.educationClass.isNotEmpty) pw.Text("Class: ${settings.educationClass}", style: const pw.TextStyle(fontSize: 10)),
                      if (settings.linkedinUrl.isNotEmpty) pw.Text("LinkedIn: ${settings.linkedinUrl}", style: const pw.TextStyle(fontSize: 10, color: PdfColors.blue)),
                      if (settings.githubUrl.isNotEmpty) pw.Text("GitHub: ${settings.githubUrl}", style: const pw.TextStyle(fontSize: 10, color: PdfColors.blue)),
                    ],
                  ),
                ],
              ),
            ),
            
            // Professional Summary (About Me)
            if (settings.aboutMe.isNotEmpty) ...[
              _sectionHeader('PROFESSIONAL SUMMARY'),
              pw.Paragraph(text: settings.aboutMe, style: const pw.TextStyle(fontSize: 11, lineSpacing: 1.5)),
            ],

            // Technical Skills
            if (skills.isNotEmpty) ...[
              _sectionHeader('TECHNICAL SKILLS'),
              pw.Wrap(
                spacing: 8,
                runSpacing: 8,
                children: skills.map((s) => pw.Text("${s.name} •", style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold))).toList(),
              ),
            ],

            // Projects
            if (projects.isNotEmpty) ...[
              _sectionHeader('PROJECTS'),
              ...projects.map((p) => pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(p.title, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      if (p.projectUrl != null && p.projectUrl!.isNotEmpty) pw.Text("Link", style: pw.TextStyle(fontSize: 10, color: PdfColors.blue, fontStyle: pw.FontStyle.italic)),
                    ],
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text("Tools: ${p.technologies.join(' | ')}", style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic, color: PdfColors.grey800)),
                  pw.SizedBox(height: 4),
                  _bulletPoint(p.description),
                  pw.SizedBox(height: 8),
                ],
              )).toList(),
            ],

            // Education / Journey
            if (journey.isNotEmpty) ...[
              _sectionHeader('EDUCATION & JOURNEY'),
              ...journey.map((j) => pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(j.title, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      pw.Text(j.year, style: pw.TextStyle(fontSize: 11, color: PdfColors.grey700)),
                    ],
                  ),
                  if (j.description.isNotEmpty) ...[
                    pw.SizedBox(height: 4),
                    pw.Text(j.description, style: const pw.TextStyle(fontSize: 11)),
                  ],
                  pw.SizedBox(height: 8),
                ],
              )).toList(),
            ],

            // Certifications
            if (certificates.isNotEmpty) ...[
              _sectionHeader('CERTIFICATIONS'),
              ...certificates.map((c) => pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("${c.name} — ${c.organization}", style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                  pw.Text(c.date, style: pw.TextStyle(fontSize: 11, color: PdfColors.grey700)),
                ],
              )).toList(),
            ],

            // Soft Skills
            if (settings.softSkills.isNotEmpty) ...[
              _sectionHeader('SOFT SKILLS'),
              pw.Wrap(
                spacing: 8,
                runSpacing: 8,
                children: settings.softSkills.split(',').map((s) => pw.Text("• ${s.trim()}", style: const pw.TextStyle(fontSize: 11))).toList(),
              ),
            ],

            // Languages
            if (settings.languages.isNotEmpty) ...[
              _sectionHeader('LANGUAGES'),
              pw.Wrap(
                spacing: 16,
                runSpacing: 8,
                children: settings.languages.split(',').map((s) => pw.Text("• ${s.trim()}", style: const pw.TextStyle(fontSize: 11))).toList(),
              ),
            ],

            // Career Objective
            if (settings.careerObjective.isNotEmpty) ...[
              _sectionHeader('CAREER OBJECTIVE'),
              pw.Paragraph(text: settings.careerObjective, style: const pw.TextStyle(fontSize: 11, lineSpacing: 1.5)),
            ],

            // Declaration
            if (settings.declaration.isNotEmpty) ...[
              _sectionHeader('DECLARATION'),
              pw.Paragraph(text: settings.declaration, style: const pw.TextStyle(fontSize: 11, lineSpacing: 1.5)),
              pw.SizedBox(height: 24),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text(settings.name, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                ]
              )
            ],
          ];
        },
      ),
    );

    await Printing.sharePdf(bytes: await pdf.save(), filename: '${settings.name.replaceAll(" ", "_")}_Resume.pdf');
  }
}
