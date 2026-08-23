import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';
import '../services/firebase_service.dart';
import '../models/project.dart';
import '../models/skill.dart';
import '../models/portfolio_settings.dart';
import '../theme/app_theme.dart';
import 'admin_login.dart';
import 'admin_tabs/journey_tab.dart';
import 'admin_tabs/certificates_tab.dart';
import 'admin_tabs/vault_tab.dart';
import 'admin_tabs/messages_tab.dart';
import '../../data/portfolio_data.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _firebaseService = FirebaseService();
  bool _isUploadingCv = false;

  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _techController = TextEditingController(); // comma separated
  final _liveUrlController = TextEditingController();
  final _githubUrlController = TextEditingController();
  
  Uint8List? _projectImageBytes;
  String? _projectImageExt;
  bool _isAddingProject = false;

  final _skillNameController = TextEditingController();
  final _skillDescController = TextEditingController();
  final _skillProgressController = TextEditingController(); // 0.0 to 1.0
  final _skillIconController = TextEditingController(); // e.g. assets/icons/sql.png
  bool _isAddingSkill = false;

  // Settings Controllers
  final _setNameCtrl = TextEditingController();
  final _setTitleCtrl = TextEditingController();
  final _setBioCtrl = TextEditingController();
  final _setAboutCtrl = TextEditingController();
  final _setGitCtrl = TextEditingController();
  final _setLinCtrl = TextEditingController();
  final _setInstaCtrl = TextEditingController();
  final _setYtCtrl = TextEditingController();
  final _setEmailCtrl = TextEditingController();
  final _setMobCtrl = TextEditingController();
  final _setDobCtrl = TextEditingController();
  final _setEduClassCtrl = TextEditingController();
  final _setSqlCtrl = TextEditingController();
  final _setExlCtrl = TextEditingController();
  final _setLrnCtrl = TextEditingController();
  final _setSklCtrl = TextEditingController();
  
  // New Resume Fields
  final _setCareerObjCtrl = TextEditingController();
  final _setSoftSkillsCtrl = TextEditingController();
  final _setLanguagesCtrl = TextEditingController();
  final _setDeclarationCtrl = TextEditingController();

  bool _isSavingSettings = false;
  bool _isSeedingData = false;
  bool _isUploadingProfilePhoto = false;
  bool _settingsLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    _firebaseService.getSettings().listen((settings) {
      _setNameCtrl.text = settings.name;
      _setTitleCtrl.text = settings.title;
      _setBioCtrl.text = settings.shortBio;
      _setAboutCtrl.text = settings.aboutMe;
      _setGitCtrl.text = settings.githubUrl;
      _setLinCtrl.text = settings.linkedinUrl;
      _setInstaCtrl.text = settings.instagramUrl;
      _setYtCtrl.text = settings.youtubeUrl;
      _setEmailCtrl.text = settings.email;
      _setMobCtrl.text = settings.mobile;
      _setDobCtrl.text = settings.dob;
      _setEduClassCtrl.text = settings.educationClass;
      _setSqlCtrl.text = settings.sqlProjects;
      _setExlCtrl.text = settings.excelProjects;
      _setLrnCtrl.text = settings.learningDays;
      _setSklCtrl.text = settings.skillsCount;
      _setCareerObjCtrl.text = settings.careerObjective;
      _setSoftSkillsCtrl.text = settings.softSkills;
      _setLanguagesCtrl.text = settings.languages;
      _setDeclarationCtrl.text = settings.declaration;
      
      if (mounted) {
        setState(() {
          _settingsLoaded = true;
        });
      }
    });
  }

  void _saveSettings() {
    final s = PortfolioSettings(
      name: _setNameCtrl.text,
      title: _setTitleCtrl.text,
      shortBio: _setBioCtrl.text,
      aboutMe: _setAboutCtrl.text,
      githubUrl: _setGitCtrl.text,
      linkedinUrl: _setLinCtrl.text,
      instagramUrl: _setInstaCtrl.text,
      youtubeUrl: _setYtCtrl.text,
      email: _setEmailCtrl.text,
      mobile: _setMobCtrl.text,
      dob: _setDobCtrl.text,
      educationClass: _setEduClassCtrl.text,
      sqlProjects: _setSqlCtrl.text,
      excelProjects: _setExlCtrl.text,
      learningDays: _setLrnCtrl.text,
      skillsCount: _setSklCtrl.text,
      careerObjective: _setCareerObjCtrl.text,
      softSkills: _setSoftSkillsCtrl.text,
      languages: _setLanguagesCtrl.text,
      declaration: _setDeclarationCtrl.text,
      profileImageUrl: '', // We don't overwrite the image url from text fields
    );
    
    // Optimistic UI Update: Save in background
    _firebaseService.updateSettings(s).timeout(const Duration(seconds: 5)).catchError((e) {
      debugPrint("Firebase sync delayed: $e");
    });
    
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings Saved Successfully!')));
  }

  void _seedRealData() async {
    setState(() => _isSeedingData = true);
    try {
      // Seed Settings
      final s = PortfolioSettings(
        name: PortfolioData.name,
        title: PortfolioData.title,
        shortBio: PortfolioData.shortBio,
        aboutMe: PortfolioData.aboutMe,
        githubUrl: PortfolioData.githubUrl,
        linkedinUrl: PortfolioData.linkedinUrl,
        instagramUrl: PortfolioData.instagramUrl,
        youtubeUrl: PortfolioData.youtubeUrl,
        email: PortfolioData.email,
        mobile: PortfolioData.mobile,
        sqlProjects: PortfolioData.sqlProjects,
        excelProjects: PortfolioData.excelProjects,
        learningDays: PortfolioData.learningDays,
        skillsCount: PortfolioData.skillsCount,
        careerObjective: PortfolioData.careerObjective,
        softSkills: PortfolioData.softSkills,
        languages: PortfolioData.languages,
        declaration: PortfolioData.declaration,
      );
      await _firebaseService.updateSettings(s).timeout(const Duration(seconds: 15));
      
      // Seed Skills
      for (var skill in PortfolioData.skills) {
        await FirebaseFirestore.instance.collection('skills').doc(skill.name).set(skill.toMap()).timeout(const Duration(seconds: 5));
      }
      
      // Seed Projects
      for (var project in PortfolioData.projects) {
        await FirebaseFirestore.instance.collection('projects').doc(project.title).set(project.toMap()).timeout(const Duration(seconds: 5));
      }
      
      // Seed Journey
      for (var j in PortfolioData.journey) {
        await FirebaseFirestore.instance.collection('journey').doc(j.id).set(j.toMap()).timeout(const Duration(seconds: 5));
      }

      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Real Data Seeded Successfully!')));
      _loadSettings();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error seeding data: $e')));
    } finally {
      if (mounted) setState(() => _isSeedingData = false);
    }
  }

  void _uploadCV() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );

    if (result != null && result.files.first.bytes != null) {
      setState(() => _isUploadingCv = true);
      try {
        await _firebaseService.uploadResume(
          result.files.first.bytes!,
          result.files.first.extension ?? 'pdf',
        );
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CV Uploaded Successfully!')));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
      setState(() => _isUploadingCv = false);
    }
  }

  void _uploadProfilePhoto() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result != null && result.files.first.bytes != null) {
      setState(() => _isUploadingProfilePhoto = true);
      try {
        await _firebaseService.uploadProfilePhoto(
          result.files.first.bytes!,
          result.files.first.extension ?? 'png',
        );
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile Photo Uploaded Successfully!')));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error uploading photo: $e')));
      } finally {
        if (mounted) setState(() => _isUploadingProfilePhoto = false);
      }
    }
  }

  void _pickProjectImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result != null && result.files.first.bytes != null) {
      setState(() {
        _projectImageBytes = result.files.first.bytes;
        _projectImageExt = result.files.first.extension ?? 'png';
      });
    }
  }

  void _addProject() async {
    if (_titleController.text.isEmpty || _projectImageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Title and Image are required')));
      return;
    }

    setState(() => _isAddingProject = true);
    
    final techList = _techController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    try {
      await _firebaseService.addProject(
        title: _titleController.text,
        description: _descController.text,
        technologies: techList,
        imageBytes: _projectImageBytes!,
        imageExtension: _projectImageExt!,
        projectUrl: _liveUrlController.text.isEmpty ? null : _liveUrlController.text,
        githubUrl: _githubUrlController.text.isEmpty ? null : _githubUrlController.text,
      );
      
      _titleController.clear();
      _descController.clear();
      _techController.clear();
      _liveUrlController.clear();
      _githubUrlController.clear();
      setState(() => _projectImageBytes = null);
      
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Project Added!')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    
    setState(() => _isAddingProject = false);
  }

  void _deleteProject(Project project) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Project'),
        content: Text('Are you sure you want to delete ${project.title}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      )
    );
    if (confirm == true) await _firebaseService.deleteProject(project);
  }

  void _addSkill() {
    if (_skillNameController.text.isEmpty || _skillProgressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name and Progress are required')));
      return;
    }
    
    final progress = double.tryParse(_skillProgressController.text) ?? 0.5;
    final skill = Skill(
      name: _skillNameController.text,
      description: _skillDescController.text,
      progress: progress,
      iconPath: _skillIconController.text.isEmpty ? 'assets/icons/dart.png' : _skillIconController.text,
    );
    
    // Optimistic background save
    _firebaseService.addSkill(skill).catchError((e) {
      debugPrint("Failed to sync skill: $e");
    });
    
    _skillNameController.clear();
    _skillDescController.clear();
    _skillProgressController.clear();
    _skillIconController.clear();
    
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Skill Added Successfully!')));
  }

  void _deleteSkill(Skill skill) {
    _firebaseService.deleteSkill(skill).catchError((e) => debugPrint("Failed to delete: $e"));
  }

  @override
  Widget build(BuildContext context) {
    if (!_firebaseService.isAdminLoggedIn) {
      return const Center(child: Text("Not authorized."));
    }

    return DefaultTabController(
      length: 7,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: "Projects"),
              Tab(text: "Skills"),
              Tab(text: "Journey"),
              Tab(text: "Certificates"),
              Tab(text: "Vault"),
              Tab(text: "Messages"),
              Tab(text: "Settings"),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await _firebaseService.logout();
                if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const AdminLoginScreen()));
              },
            )
          ],
        ),
        body: TabBarView(
          children: [
            _buildProjectsTab(),
            _buildSkillsTab(),
            JourneyTab(),
            CertificatesTab(),
            VaultTab(),
            MessagesTab(),
            _buildSettingsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectsTab() {
    final isMobile = MediaQuery.of(context).size.width < 800;
    
    final formColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Upload Resume (CV)", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _isUploadingCv
                    ? const CircularProgressIndicator()
                    : ElevatedButton.icon(
                        onPressed: _uploadCV,
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Select & Upload PDF'),
                      )
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Add New Project", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title')),
                const SizedBox(height: 16),
                TextField(controller: _descController, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
                const SizedBox(height: 16),
                TextField(controller: _techController, decoration: const InputDecoration(labelText: 'Technologies (comma separated)')),
                const SizedBox(height: 16),
                TextField(controller: _liveUrlController, decoration: const InputDecoration(labelText: 'Live Project URL')),
                const SizedBox(height: 16),
                TextField(controller: _githubUrlController, decoration: const InputDecoration(labelText: 'GitHub URL')),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickProjectImage,
                      icon: const Icon(Icons.image),
                      label: const Text('Select Image'),
                    ),
                    if (_projectImageBytes != null)
                      const Text("Image selected!", style: TextStyle(color: Colors.green)),
                  ],
                ),
                const SizedBox(height: 24),
                _isAddingProject
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _addProject,
                        child: const Text('Add Project'),
                      )
              ],
            ),
          ),
        ),
      ],
    );

    final listColumn = Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Manage Projects", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            StreamBuilder<List<Project>>(
              stream: _firebaseService.getProjects(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.isEmpty) return const Text("No projects found.");
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final project = snapshot.data![index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: project.imagePath.startsWith('http') 
                          ? Image.network(project.imagePath, width: 50, height: 50, fit: BoxFit.cover)
                          : const Icon(Icons.image),
                      title: Text(project.title),
                      subtitle: Text(project.technologies.join(', ')),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteProject(project),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      child: isMobile 
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                formColumn,
                const SizedBox(height: 24),
                listColumn,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: formColumn),
                const SizedBox(width: 32),
                Expanded(child: listColumn),
              ],
            ),
    );
  }

  Widget _buildSkillsTab() {
    final isMobile = MediaQuery.of(context).size.width < 800;

    final formColumn = Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Add New Skill", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: _skillNameController, decoration: const InputDecoration(labelText: 'Skill Name (e.g. Flutter)')),
            const SizedBox(height: 16),
            TextField(controller: _skillDescController, decoration: const InputDecoration(labelText: 'Description (e.g. UI Development)')),
            const SizedBox(height: 16),
            TextField(controller: _skillProgressController, decoration: const InputDecoration(labelText: 'Progress (0.0 to 1.0, e.g. 0.8)')),
            const SizedBox(height: 16),
            TextField(controller: _skillIconController, decoration: const InputDecoration(labelText: 'Icon Path (e.g. assets/icons/sql.png)')),
            const SizedBox(height: 24),
            _isAddingSkill
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _addSkill,
                    child: const Text('Add Skill'),
                  )
          ],
        ),
      ),
    );

    final listColumn = Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Manage Skills", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            StreamBuilder<List<Skill>>(
              stream: _firebaseService.getSkills(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.isEmpty) return const Text("No skills found.");
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final skill = snapshot.data![index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(skill.name),
                      subtitle: Text("${(skill.progress * 100).toInt()}% - ${skill.description}"),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteSkill(skill),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      child: isMobile 
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                formColumn,
                const SizedBox(height: 24),
                listColumn,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: formColumn),
                const SizedBox(width: 32),
                Expanded(child: listColumn),
              ],
            ),
    );
  }

  Widget _buildSettingsTab() {
    if (!_settingsLoaded) return const Center(child: CircularProgressIndicator());
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("General Settings (Hero & Bio)", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  
                  const Text("Personal Info", style: TextStyle(fontSize: 18, color: AppTheme.accent)),
                  TextField(controller: _setNameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
                  TextField(controller: _setTitleCtrl, decoration: const InputDecoration(labelText: 'Hero Title (⭐ Update Job Role Here)')),
                  TextField(controller: _setBioCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Short Bio (⭐ Update Job Role Here)')),
                  TextField(controller: _setAboutCtrl, maxLines: 4, decoration: const InputDecoration(labelText: 'About Me (⭐ Update Job Role Here)')),
                  const SizedBox(height: 24),

                  const Text("Social Links", style: TextStyle(fontSize: 18, color: AppTheme.accent)),
                  TextField(controller: _setGitCtrl, decoration: const InputDecoration(labelText: 'GitHub URL')),
                  TextField(controller: _setLinCtrl, decoration: const InputDecoration(labelText: 'LinkedIn URL')),
                  TextField(controller: _setInstaCtrl, decoration: const InputDecoration(labelText: 'Instagram URL')),
                  TextField(controller: _setYtCtrl, decoration: const InputDecoration(labelText: 'YouTube URL')),
                  TextField(controller: _setEmailCtrl, decoration: const InputDecoration(labelText: 'Email Address')),
                  TextField(controller: _setMobCtrl, decoration: const InputDecoration(labelText: 'Mobile Number')),
                  TextField(controller: _setDobCtrl, decoration: const InputDecoration(labelText: 'Date of Birth (e.g. 20/08/2006)')),
                  TextField(controller: _setEduClassCtrl, decoration: const InputDecoration(labelText: 'Class/Education (e.g. 12th)')),
                  const SizedBox(height: 24),

                  const Text("Stats", style: TextStyle(fontSize: 18, color: AppTheme.accent)),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _setSqlCtrl, decoration: const InputDecoration(labelText: 'SQL Projects (e.g. 5+)'))),
                      const SizedBox(width: 16),
                      Expanded(child: TextField(controller: _setExlCtrl, decoration: const InputDecoration(labelText: 'Excel Projects'))),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _setLrnCtrl, decoration: const InputDecoration(labelText: 'Learning Days'))),
                      const SizedBox(width: 16),
                      Expanded(child: TextField(controller: _setSklCtrl, decoration: const InputDecoration(labelText: 'Skills Count'))),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  const Text("Resume specific fields", style: TextStyle(fontSize: 18, color: AppTheme.accent)),
                  TextField(controller: _setCareerObjCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Career Objective (⭐ Update Job Role Here)')),
                  TextField(controller: _setSoftSkillsCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Soft Skills (comma separated)')),
                  TextField(controller: _setLanguagesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Languages (comma separated)')),
                  TextField(controller: _setDeclarationCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Declaration')),
                  
                  const SizedBox(height: 32),

                  _isSavingSettings
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: _saveSettings,
                          child: const Text('Save Settings'),
                        ),
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 24),
                  const Text("Media Management", style: TextStyle(fontSize: 18, color: AppTheme.accent)),
                  const SizedBox(height: 16),
                  _isUploadingCv
                      ? const CircularProgressIndicator()
                      : ElevatedButton.icon(
                          onPressed: _uploadCV,
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Upload Resume (PDF)'),
                        ),
                  const SizedBox(height: 16),
                  _isUploadingProfilePhoto
                      ? const CircularProgressIndicator()
                      : ElevatedButton.icon(
                          onPressed: _uploadProfilePhoto,
                          icon: const Icon(Icons.image),
                          label: const Text('Upload Profile Photo'),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
