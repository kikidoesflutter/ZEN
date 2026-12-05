class Goal {
  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime? deadline;
  final GoalCategory category;
  final GoalPriority priority;
  bool isCompleted;
  int progress; // 0-100
  final List<String> subTasks;
  final List<DateTime> completedSessions;

  Goal({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    this.deadline,
    required this.category,
    required this.priority,
    this.isCompleted = false,
    this.progress = 0,
    List<String>? subTasks,
    List<DateTime>? completedSessions,
  }) : subTasks = subTasks ?? [],
       completedSessions = completedSessions ?? [];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
      'category': category.name,
      'priority': priority.name,
      'isCompleted': isCompleted,
      'progress': progress,
      'subTasks': subTasks,
      'completedSessions': completedSessions.map((e) => e.toIso8601String()).toList(),
    };
  }

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      createdAt: DateTime.parse(json['createdAt']),
      deadline: json['deadline'] != null ? DateTime.parse(json['deadline']) : null,
      category: GoalCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => GoalCategory.other,
      ),
      priority: GoalPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => GoalPriority.medium,
      ),
      isCompleted: json['isCompleted'] ?? false,
      progress: json['progress'] ?? 0,
      subTasks: List<String>.from(json['subTasks'] ?? []),
      completedSessions: (json['completedSessions'] as List<dynamic>?)
          ?.map((e) => DateTime.parse(e))
          .toList() ?? [],
    );
  }

  Goal copyWith({
    String? title,
    String? description,
    DateTime? deadline,
    bool clearDeadline = false,
    GoalCategory? category,
    GoalPriority? priority,
    bool? isCompleted,
    int? progress,
    List<String>? subTasks,
    List<DateTime>? completedSessions,
  }) {
    return Goal(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt,
      deadline: clearDeadline ? null : (deadline ?? this.deadline),
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      progress: progress ?? this.progress,
      subTasks: subTasks ?? this.subTasks,
      completedSessions: completedSessions ?? this.completedSessions,
    );
  }
}

enum GoalCategory {
  work,
  health,
  learning,
  personal,
  finance,
  social,
  creative,
  other,
}

enum GoalPriority {
  low,
  medium,
  high,
  urgent,
}

extension GoalCategoryExtension on GoalCategory {
  String get displayName {
    switch (this) {
      case GoalCategory.work:
        return 'Work';
      case GoalCategory.health:
        return 'Health & Fitness';
      case GoalCategory.learning:
        return 'Learning';
      case GoalCategory.personal:
        return 'Personal';
      case GoalCategory.finance:
        return 'Finance';
      case GoalCategory.social:
        return 'Social';
      case GoalCategory.creative:
        return 'Creative';
      case GoalCategory.other:
        return 'Other';
    }
  }
}

extension GoalPriorityExtension on GoalPriority {
  String get displayName {
    switch (this) {
      case GoalPriority.low:
        return 'Low';
      case GoalPriority.medium:
        return 'Medium';
      case GoalPriority.high:
        return 'High';
      case GoalPriority.urgent:
        return 'Urgent';
    }
  }
}
