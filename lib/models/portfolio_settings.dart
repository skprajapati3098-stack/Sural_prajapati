import '../data/portfolio_data.dart';

class PortfolioSettings {
  final String name;
  final String title;
  final String shortBio;
  final String aboutMe;
  final String githubUrl;
  final String linkedinUrl;
  final String instagramUrl;
  final String youtubeUrl;
  final String email;
  final String mobile;
  final String dob;
  final String educationClass;
  
  // Stats
  final String sqlProjects;
  final String excelProjects;
  final String learningDays;
  final String skillsCount;
  
  // New Fields
  final String careerObjective;
  final String softSkills;
  final String languages;
  final String declaration;
  
  // Images
  final String profileImageUrl;

  PortfolioSettings({
    this.name = '',
    this.title = '',
    this.shortBio = '',
    this.aboutMe = '',
    this.githubUrl = '',
    this.linkedinUrl = '',
    this.instagramUrl = '',
    this.youtubeUrl = '',
    this.email = '',
    this.mobile = '',
    this.dob = '',
    this.educationClass = '',
    this.sqlProjects = '',
    this.excelProjects = '',
    this.learningDays = '',
    this.skillsCount = '',
    this.careerObjective = '',
    this.softSkills = '',
    this.languages = '',
    this.declaration = '',
    this.profileImageUrl = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'title': title,
      'shortBio': shortBio,
      'aboutMe': aboutMe,
      'githubUrl': githubUrl,
      'linkedinUrl': linkedinUrl,
      'instagramUrl': instagramUrl,
      'youtubeUrl': youtubeUrl,
      'email': email,
      'mobile': mobile,
      'dob': dob,
      'educationClass': educationClass,
      'sqlProjects': sqlProjects,
      'excelProjects': excelProjects,
      'learningDays': learningDays,
      'skillsCount': skillsCount,
      'careerObjective': careerObjective,
      'softSkills': softSkills,
      'languages': languages,
      'declaration': declaration,
      'profileImageUrl': profileImageUrl,
    };
  }

  factory PortfolioSettings.fromMap(Map<String, dynamic> map) {
    return PortfolioSettings(
      name: map['name'] ?? PortfolioData.name,
      title: map['title'] ?? PortfolioData.title,
      shortBio: map['shortBio'] ?? PortfolioData.shortBio,
      aboutMe: map['aboutMe'] ?? PortfolioData.aboutMe,
      githubUrl: map['githubUrl'] ?? PortfolioData.githubUrl,
      linkedinUrl: map['linkedinUrl'] ?? PortfolioData.linkedinUrl,
      instagramUrl: map['instagramUrl'] ?? PortfolioData.instagramUrl,
      youtubeUrl: map['youtubeUrl'] ?? PortfolioData.youtubeUrl,
      email: map['email'] ?? PortfolioData.email,
      mobile: map['mobile'] ?? PortfolioData.mobile,
      dob: map['dob'] ?? PortfolioData.dob,
      educationClass: map['educationClass'] ?? PortfolioData.educationClass,
      sqlProjects: map['sqlProjects'] ?? PortfolioData.sqlProjects,
      excelProjects: map['excelProjects'] ?? PortfolioData.excelProjects,
      learningDays: map['learningDays'] ?? PortfolioData.learningDays,
      skillsCount: map['skillsCount'] ?? PortfolioData.skillsCount,
      careerObjective: map['careerObjective'] ?? PortfolioData.careerObjective,
      softSkills: map['softSkills'] ?? PortfolioData.softSkills,
      languages: map['languages'] ?? PortfolioData.languages,
      declaration: map['declaration'] ?? PortfolioData.declaration,
      profileImageUrl: map['profileImageUrl'] ?? '',
    );
  }
}
