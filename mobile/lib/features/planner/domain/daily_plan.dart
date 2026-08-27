enum PlanItemStatus { PENDING, IN_PROGRESS, COMPLETED, SKIPPED }

class PlanItem {
  final String id;
  final String taskId;
  final String title;
  final String subjectName;
  final String subjectColor;
  final String startTime;
  final String endTime;
  final int plannedMinutes;
  final int completedMinutes;
  final PlanItemStatus status;

  PlanItem({
    required this.id,
    required this.taskId,
    required this.title,
    required this.subjectName,
    required this.subjectColor,
    required this.startTime,
    required this.endTime,
    required this.plannedMinutes,
    required this.completedMinutes,
    required this.status,
  });

  factory PlanItem.fromJson(Map<String, dynamic> json) {
    return PlanItem(
      id: json['id'] as String,
      taskId: json['task_id'] as String,
      title: json['title'] as String,
      subjectName: json['subject_name'] as String? ?? 'General',
      subjectColor: json['subject_color'] as String? ?? '#4F46E5',
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      plannedMinutes: json['planned_minutes'] as int,
      completedMinutes: json['completed_minutes'] as int? ?? 0,
      status: PlanItemStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => PlanItemStatus.PENDING,
      ),
    );
  }
}

class DailyPlan {
  final String id;
  final String planDate;
  final int totalAvailableMinutes;
  final List<PlanItem> items;

  DailyPlan({
    required this.id,
    required this.planDate,
    required this.totalAvailableMinutes,
    required this.items,
  });

  factory DailyPlan.fromJson(Map<String, dynamic> json) {
    return DailyPlan(
      id: json['id'] as String,
      planDate: json['plan_date'] as String,
      totalAvailableMinutes: json['total_available_minutes'] as int,
      items: (json['items'] as List? ?? [])
          .map((e) => PlanItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
