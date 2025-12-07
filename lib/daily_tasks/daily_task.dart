import 'dart:convert';

import 'package:dailytask/daily_tasks/widgets/taskFromSheet.dart';
import 'package:dailytask/daily_tasks/widgets/taskListSection.dart';
import 'package:dailytask/daily_tasks/widgets/taskSummaryCard.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../modal/task_modal.dart';
import '../notification_service.dart';

enum TaskPriority { low, medium, high }
enum TaskStatus { pending, completed }

class DailyTasksPage extends StatefulWidget {
  const DailyTasksPage({super.key});

  @override
  State<DailyTasksPage> createState() => _DailyTasksPageState();
}

class _DailyTasksPageState extends State<DailyTasksPage> {
  final List<Task> _tasks = [];
  static const _storageKey = 'daily_tasks';
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    // Initialize notifications first, then load tasks
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeNotifications().then((_) {
        _loadTasks();
      });
    });
  }

  Future<void> _initializeNotifications() async {
    await _notificationService.initialize();
    // Don't reschedule here - wait for tasks to load
  }
  //
  // Future<void> _rescheduleAllNotifications() async {
  //   print('🔄 Rescheduling notifications for ${_tasks.length} tasks');
  //   for (final task in _tasks) {
  //     if (!task.isCompleted) {
  //       await _scheduleTaskNotification(task);
  //     }
  //   }
  // }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey);
    print("rawList ${rawList}");
    if (rawList == null || rawList.isEmpty) {
      _seedDemoTasks();
      await _persistTasks();
      // Reschedule after seeding
      await _rescheduleAllNotifications();
    } else {
      setState(() {
        _tasks
          ..clear()
          ..addAll(
            rawList
                .map((item) => Task.fromMap(jsonDecode(item) as Map<String, dynamic>)),
          );
      });
      // Reschedule notifications after loading
      await _rescheduleAllNotifications();
    }
  }
  Future<void> _scheduleTaskNotification(Task task) async {
    if (task.isCompleted) {
      return;
    }

    try {
      // Generate notification ID from task ID
      final notificationId = task.notificationId ??
          (task.id.hashCode & 0x7FFFFFFF);
      task.notificationId = notificationId;

      final scheduledDate = task.getScheduledDateTime();

      // Validate scheduled date
      if (scheduledDate.isBefore(DateTime.now())) {
        print('⚠️ Task time has passed: ${task.title}');
        return;
      }

      await _notificationService.scheduleTaskReminder(
        id: notificationId,
        title: 'Task Reminder: ${task.title}',
        description: task.description,
        scheduledDate: scheduledDate,
      );

      // Persist the notification ID
      await _persistTasks();
    } catch (e) {
      // Don't crash - just log the error
      print('❌ Error scheduling notification for task ${task.title}: $e');
    }
  }

  Future<void> _rescheduleAllNotifications() async {
    try {
      for (final task in _tasks) {
        if (!task.isCompleted) {
          try {
            await _scheduleTaskNotification(task);
          } catch (e) {
            // Don't crash - just skip this task
            print('⚠️ Error rescheduling task ${task.title}: $e');
          }
        }
      }
    } catch (e) {
      // Don't crash the app
      print('⚠️ Error in rescheduleAllNotifications: $e');
    }
  }
  // Future<void> _scheduleTaskNotification(Task task) async {
  //   if (task.isCompleted) {
  //     print('⏭️ Skipping notification for completed task: ${task.title}');
  //     return;
  //   }
  //
  //   // Generate notification ID from task ID
  //   final notificationId = task.notificationId ??
  //       (task.id.hashCode & 0x7FFFFFFF);
  //   task.notificationId = notificationId;
  //
  //   final scheduledDate = task.getScheduledDateTime();
  //
  //   print('📝 Scheduling notification for task: ${task.title}');
  //   print('   Due time: ${task.dueTime.format(context)}');
  //   print('   Scheduled date: $scheduledDate');
  //
  //   await _notificationService.scheduleTaskReminder(
  //     id: notificationId,
  //     title: 'Task Reminder: ${task.title}',
  //     description: task.description,
  //     scheduledDate: scheduledDate,
  //   );
  //
  //   // Persist the notification ID
  //   _persistTasks();
  // }



  Future<void> _persistTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = _tasks.map((task) => jsonEncode(task.toMap())).toList();
    await prefs.setStringList(_storageKey, payload);
  }

  void _seedDemoTasks() {
    _tasks
      ..clear()
      ..addAll([
        // ...existing demo tasks...
      ]);
  }


  void _toggleStatus(Task task) {
    setState(() {
      task.status =
      task.status == TaskStatus.completed ? TaskStatus.pending : TaskStatus.completed;
    });
    _persistTasks();

    // Cancel notification if completed, reschedule if uncompleted
    if (task.isCompleted) {
      if (task.notificationId != null) {
        _notificationService.cancelNotification(task.notificationId!);
      }
    } else {
      _scheduleTaskNotification(task);
    }
  }

  Future<void> _openTaskSheet({Task? task}) async {
    final result = await showModalBottomSheet<Task>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TaskFormSheet(task: task?.copy()),
    );
    if (result == null) return;

    setState(() {
      if (task == null) {
        _tasks.add(result);
        // Schedule notification for new task
        _scheduleTaskNotification(result);
      } else {
        final index = _tasks.indexWhere((t) => t.id == task.id);
        if (index != -1) {
          // Cancel old notification
          if (_tasks[index].notificationId != null) {
            _notificationService.cancelNotification(_tasks[index].notificationId!);
          }

          _tasks[index]
            ..title = result.title
            ..description = result.description
            ..dueTime = result.dueTime
            ..priority = result.priority
            ..status = result.status
            ..notificationId = result.notificationId;

          // Schedule new notification if not completed
          if (!_tasks[index].isCompleted) {
            _scheduleTaskNotification(_tasks[index]);
          }
        }
      }
    });
    _persistTasks();
  }

  Future<void> _deleteTask(Task task) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(""),
          content: Text("Are you sure you want to delete this task?",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[700],
                height: 1.4,
              )),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      // Cancel notification before deleting
      if (task.notificationId != null) {
        await _notificationService.cancelNotification(task.notificationId!);
      }

      setState(() => _tasks.removeWhere((t) => t.id == task.id));
      _persistTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final completed = _tasks.where((t) => t.isCompleted).toList();
    final pending = _tasks.where((t) => !t.isCompleted).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Planner'),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TaskSummaryCard(
            total: _tasks.length,
            completed: completed.length,
            pending: pending.length,
          ),
          const SizedBox(height: 16),
          TaskListSection(
            title: 'Upcoming',
            tasks: pending,
            onToggle: _toggleStatus,
            onEdit: (task) => _openTaskSheet(task: task),
            onDelete: _deleteTask,
          ),
          const SizedBox(height: 16),
          TaskListSection(
            title: 'Completed',
            tasks: completed,
            onToggle: _toggleStatus,
            onEdit: (task) => _openTaskSheet(task: task),
            onDelete: _deleteTask,
          ),
          const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTaskSheet(),
        icon: const Icon(Icons.add),
        label: const Text('Add task'),
      ),
    );
  }
}

