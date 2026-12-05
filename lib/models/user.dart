class User {
  final String id;
  final String name;
  final String email;
  int level;
  int experience;
  int totalPoints;
  final List<Achievement> achievements;
  final Map<String, int> categoryStats; // category -> completed goals count
  final DateTime joinDate;
  int streakDays;
  DateTime? lastActiveDate;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.level = 1,
    this.experience = 0,
    this.totalPoints = 0,
    List<Achievement>? achievements,
    Map<String, int>? categoryStats,
    required this.joinDate,
    this.streakDays = 0,
    this.lastActiveDate,
  }) : achievements = achievements ?? [],
       categoryStats = categoryStats ?? {};

  int get experienceToNextLevel => (level * 100);
  
  double get levelProgress => experience / experienceToNextLevel;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'level': level,
      'experience': experience,
      'totalPoints': totalPoints,
      'achievements': achievements.map((e) => e.toJson()).toList(),
      'categoryStats': categoryStats,
      'joinDate': joinDate.toIso8601String(),
      'streakDays': streakDays,
      'lastActiveDate': lastActiveDate?.toIso8601String(),
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      level: json['level'] ?? 1,
      experience: json['experience'] ?? 0,
      totalPoints: json['totalPoints'] ?? 0,
      achievements: (json['achievements'] as List<dynamic>?)
          ?.map((e) => Achievement.fromJson(e))
          .toList() ?? [],
      categoryStats: Map<String, int>.from(json['categoryStats'] ?? {}),
      joinDate: DateTime.parse(json['joinDate']),
      streakDays: json['streakDays'] ?? 0,
      lastActiveDate: json['lastActiveDate'] != null 
          ? DateTime.parse(json['lastActiveDate']) 
          : null,
    );
  }

  User copyWith({
    String? name,
    String? email,
    int? level,
    int? experience,
    int? totalPoints,
    List<Achievement>? achievements,
    Map<String, int>? categoryStats,
    int? streakDays,
    DateTime? lastActiveDate,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      level: level ?? this.level,
      experience: experience ?? this.experience,
      totalPoints: totalPoints ?? this.totalPoints,
      achievements: achievements ?? this.achievements,
      categoryStats: categoryStats ?? this.categoryStats,
      joinDate: joinDate,
      streakDays: streakDays ?? this.streakDays,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
    );
  }
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final int pointsReward;
  final DateTime unlockedAt;
  final AchievementType type;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.pointsReward,
    required this.unlockedAt,
    required this.type,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'iconName': iconName,
      'pointsReward': pointsReward,
      'unlockedAt': unlockedAt.toIso8601String(),
      'type': type.name,
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      iconName: json['iconName'],
      pointsReward: json['pointsReward'],
      unlockedAt: DateTime.parse(json['unlockedAt']),
      type: AchievementType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AchievementType.special,
      ),
    );
  }
}

enum AchievementType {
  firstGoal,
  streak,
  category,
  points,
  level,
  special,
}
