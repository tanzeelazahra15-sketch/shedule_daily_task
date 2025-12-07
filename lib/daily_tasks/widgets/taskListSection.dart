import 'package:dailytask/daily_tasks/widgets/task_title.dart';
import 'package:flutter/material.dart';

import '../../modal/task_modal.dart';

class TaskListSection extends StatelessWidget {
  const TaskListSection({
    super.key,
    required this.title,
    required this.tasks,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final String title;
  final List<Task> tasks;
  final void Function(Task task) onToggle;
  final void Function(Task task) onEdit;
  final void Function(Task task) onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (tasks.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Text('No tasks here yet.', style: Theme.of(context).textTheme.bodyMedium),
          )
        else
          ...tasks.map(
                (task) => TaskTile(
              task: task,
              onToggle: () => onToggle(task),
              onEdit: () => onEdit(task),
              onDelete: () => onDelete(task),
            ),
          ),
      ],
    );
  }
}