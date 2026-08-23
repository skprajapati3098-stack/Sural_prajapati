import '../models/project.dart';
import '../models/skill.dart';
import '../models/certificate.dart';
import '../models/journey_item.dart';

class PortfolioData {
  static const String name = "SURAJ PRAJAPATI";
  static const String title = "Aspiring Data Analyst | SQL | Excel | Python | Power BI";
  static const String shortBio = "Aspiring Data Analyst | SQL | Excel | Python | Power BI";
  static const String aboutMe = "Motivated and dedicated aspiring Data Analyst with a strong interest in data analysis, databases, and technology. Currently developing practical skills in SQL, Excel, Python, and Power BI through hands-on projects and continuous learning. Interested in transforming raw data into meaningful insights and building data-driven solutions. A quick learner who enjoys solving problems and learning new technologies.";
  
  static const String githubUrl = "https://github.com/yourusername";
  static const String linkedinUrl = "https://www.linkedin.com/in/suraj-prajapati-85938739b";
  static const String instagramUrl = "https://instagram.com/imsuraj.tech";
  static const String youtubeUrl = "https://www.youtube.com/@Excelwithsuraj.1";
  static const String email = "skprajapati3098@gmail.com";
  static const String mobile = "+91 8787079679";
  static const String dob = "20/08/2006";
  static const String educationClass = "12th";
  static const String resumeUrl = "";
  
  // Stats
  static const String sqlProjects = "5+";
  static const String excelProjects = "10+";
  static const String learningDays = "120+";
  static const String skillsCount = "9";
  
  // Legacy Resume Info (used in About/Resume UI fallback)
  static const String education = "12th - UP Board";
  static const String learning = "Data Analytics";
  static const String goal = "Become a Data Analyst";
  static const String approach = "Practice + Projects";
  
  // Resume info
  static const String careerObjective = "To start my career in the field of Data Analytics, continuously improve my technical skills, and contribute to real-world projects while growing as a professional Data Analyst.";
  static const String softSkills = "Problem Solving, Quick Learning, Teamwork, Communication, Time Management, Consistency";
  static const String languages = "Hindi — Native, English — Basic / Improving";
  static const String declaration = "I hereby declare that the information provided above is true and correct to the best of my knowledge.";
  
  static List<Skill> skills = [
    Skill(name: "SQL", description: "Data Analysis", progress: 0.90, iconPath: "assets/icons/sql.png"),
    Skill(name: "Microsoft Excel", description: "Data Analysis", progress: 0.85, iconPath: "assets/icons/excel.png"),
    Skill(name: "Power BI", description: "Data Analysis", progress: 0.80, iconPath: "assets/icons/powerbi.png"),
    Skill(name: "Data Cleaning", description: "Data Analysis", progress: 0.80, iconPath: "assets/icons/data.png"),
    Skill(name: "Data Visualization", description: "Data Analysis", progress: 0.80, iconPath: "assets/icons/data.png"),
    Skill(name: "Python", description: "Programming", progress: 0.70, iconPath: "assets/icons/python.png"),
    Skill(name: "Dart", description: "Programming", progress: 0.70, iconPath: "assets/icons/dart.png"),
    Skill(name: "MySQL", description: "Database", progress: 0.80, iconPath: "assets/icons/sql.png"),
    Skill(name: "Firebase", description: "Database", progress: 0.75, iconPath: "assets/icons/firebase.png"),
    Skill(name: "Flutter", description: "Development", progress: 0.70, iconPath: "assets/icons/flutter.png"),
    Skill(name: "Git & GitHub", description: "Development", progress: 0.75, iconPath: "assets/icons/git.png"),
  ];

  static List<Project> projects = [
    Project(
      title: "Sales Data Analysis Dashboard",
      description: "Analyzed sales data to identify important business trends.\nCreated interactive dashboards using Excel.\nUsed formulas, Pivot Tables and charts to summarize data.\nPresented key insights in an easy-to-understand format.",
      imagePath: "assets/images/project1.png",
      technologies: ["Excel", "Pivot Tables", "Charts", "Data Cleaning"],
      projectUrl: "",
      githubUrl: "",
    ),
    Project(
      title: "Employee Management Database",
      description: "Designed an employee database using MySQL.\nPracticed SELECT, WHERE, ORDER BY and GROUP BY queries.\nUsed JOINs, aggregate functions and subqueries for data analysis.\nCreated queries to extract useful information from employee data.",
      imagePath: "assets/images/project2.png",
      technologies: ["MySQL", "SQL"],
      projectUrl: "",
      githubUrl: "",
    ),
    Project(
      title: "Coaching Management App",
      description: "Developed a mobile application for managing coaching-related activities.\nImplemented user-friendly screens and navigation.\nWorked with Firebase for application data and authentication.",
      imagePath: "assets/images/project3.png",
      technologies: ["Flutter", "Firebase"],
      projectUrl: "",
      githubUrl: "",
    ),
  ];

  static List<JourneyItem> journey = [
    JourneyItem(id: "1", year: "2025", title: "Intermediate (12th) — UP Board", description: "Merchant Inter College"),
    JourneyItem(id: "2", year: "2023", title: "High School (10th) — UP Board", description: "Adarsh Shikshan Sthan, Chitbadagaon"),
    JourneyItem(id: "3", year: "Currently Pursuing", title: "ITI — Welding", description: ""),
  ];

  static List<Certificate> certificates = [];
}
