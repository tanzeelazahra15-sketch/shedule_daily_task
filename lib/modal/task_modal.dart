
import 'package:flutter/material.dart';

import '../daily_tasks/daily_task.dart';

class Task {
  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueTime,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.pending,
    this.notificationId,
  });

  late final String id;
  String title;
  String description;
  TimeOfDay dueTime;
  TaskPriority priority;
  TaskStatus status;
  int? notificationId;

  bool get isCompleted => status == TaskStatus.completed;

  Task copy() => Task(
    id: id,
    title: title,
    description: description,
    dueTime: dueTime,
    priority: priority,
    status: status,
    notificationId: notificationId,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'hour': dueTime.hour,
    'minute': dueTime.minute,
    'priority': priority.index,
    'status': status.index,
    'notificationId': notificationId,
  };

  factory Task.fromMap(Map<String, dynamic> map) => Task(
    id: map['id'] as String,
    title: map['title'] as String,
    description: map['description'] as String,
    dueTime: TimeOfDay(
      hour: map['hour'] as int,
      minute: map['minute'] as int,
    ),
    priority: TaskPriority.values[map['priority'] as int],
    status: TaskStatus.values[map['status'] as int],
    notificationId: map['notificationId'] as int?,
  );

  // Helper method to get scheduled DateTime for today
  DateTime getScheduledDateTime() {
    final now = DateTime.now();
    var scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      dueTime.hour,
      dueTime.minute,
    );

    // If the time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }
}
