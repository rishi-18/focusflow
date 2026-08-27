import 'subject.dart';

enum TaskPriority { LOW, MEDIUM, HIGH, URGENT }
enum TaskStatus { TODO, IN_PROGRESS, COMPLETED, CANCELLED }

class Task {
  final String id;
  final String title;
  final String? description;
  final String? subjectId;
  final TaskPriority priority;
  final int difficulty;
  final int estimatedMinutes;
  final int remainingMinutes;
  final DateTime deadline;
  final TaskStatus status;
  final Subject? subject;

  Task({
    required this.id,
    required this.title,
    this.description,
    this.subjectId,
    required this.priority,
    required this.difficulty,
    required this.estimatedMinutes,
    required this.remainingMinutes,
    required this.deadline,
    required this.status,
    this.subject,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      subjectId: json['subject_id'] as String?,
      priority: TaskPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => TaskPriority.MEDIUM,
      ),
      difficulty: json['difficulty'] as int? ?? 3,
      estimatedMinutes: json['estimated_minutes'] as int? ?? 60,
      remainingMinutes: json['remaining_minutes'] as int? ?? 60,
      deadline: DateTime.parse(json['deadline'] as String),
      status: TaskStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TaskStatus.TODO,
      ),
      subject: json['subject'] != null
          ? Subject.fromJson(json['subject'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'subject_id': subjectId,
      'priority': priority.name,
      'difficulty': difficulty,
      'estimated_minutes': estimatedMinutes,
      'remaining_minutes': remainingMinutes,
      'deadline': deadline.toIso8601String(),
      'status': status.name,
    };
  }
}
