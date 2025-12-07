// import 'package:flutter/material.dart';
//
// import '../../modal/task_modal.dart';
// import '../daily_task.dart';
//
// class TaskTile extends StatelessWidget {
//   const TaskTile({
//     super.key,
//     required this.task,
//     required this.onToggle,
//     required this.onEdit,
//     required this.onDelete,
//   });
//
//   final Task task;
//   final VoidCallback onToggle;
//   final VoidCallback onEdit;
//   final VoidCallback onDelete;
//
//   @override
//   Widget build(BuildContext context) {
//     final color = switch (task.priority) {
//       TaskPriority.high => Colors.redAccent,
//       TaskPriority.medium => Colors.orangeAccent,
//       TaskPriority.low => Colors.green,
//     };
//     final time = task.dueTime.format(context);
//
//     return Card(
//       elevation: 0,
//       margin: const EdgeInsets.symmetric(vertical: 6),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: ListTile(
//         leading: Checkbox(
//           shape: const CircleBorder(),
//           value: task.isCompleted,
//           onChanged: (_) => onToggle(),
//         ),
//         title: Text(
//           task.title,
//           style: TextStyle(
//             decoration: task.isCompleted ? TextDecoration.lineThrough : null,
//           ),
//         ),
//         subtitle: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(task.description, maxLines: 2, overflow: TextOverflow.ellipsis),
//             const SizedBox(height: 6),
//             Row(
//               children: [
//                 Icon(Icons.schedule, size: 16, color: Theme.of(context).colorScheme.primary),
//                 const SizedBox(width: 4),
//                 Text(time),
//                 const SizedBox(width: 12),
//                 Icon(Icons.flag, size: 16, color: color),
//                 const SizedBox(width: 4),
//                 Text(task.priority.name),
//               ],
//             ),
//           ],
//         ),
//         onTap: onToggle,
//         onLongPress: () => _showTaskActions(context),
//       ),
//     );
//   }
//
//   void _showTaskActions(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       builder: (_) => SafeArea(
//         child: Wrap(
//           children: [
//             ListTile(
//               leading: const Icon(Icons.edit),
//               title: const Text('Edit task'),
//               onTap: () {
//                 Navigator.pop(context);
//                 onEdit();
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.delete_outline),
//               title: const Text('Delete task'),
//               onTap: () {
//                 Navigator.pop(context);
//                 onDelete();
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import '../../modal/task_modal.dart';
import '../daily_task.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final color = switch (task.priority) {
      TaskPriority.high => Colors.redAccent,
      TaskPriority.medium => Colors.orangeAccent,
      TaskPriority.low => Colors.green,
    };

    final time = task.dueTime.format(context);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onToggle,
       // onLongPress: () => _showTaskActions(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                shape: const CircleBorder(),
                value: task.isCompleted,
                activeColor: Theme.of(context).colorScheme.primary,
                onChanged: (_) => onToggle(),
              ),

              const SizedBox(width: 6),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      task.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Icon(Icons.schedule,
                            size: 16,
                            color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 4),
                        Text(time, style: const TextStyle(fontSize: 13)),

                        const SizedBox(width: 16),

                        Icon(Icons.flag, size: 16, color: color),
                        const SizedBox(width: 4),
                        Text(
                          task.priority.name.toUpperCase(),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // More actions icon
              IconButton(
                icon: const Icon(Icons.more_vert, size: 22),
                onPressed: () => _showTaskActions(context),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showTaskActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 5,
                width: 40,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              ListTile(
                leading: Icon(Icons.edit,
                    color: Theme.of(context).colorScheme.primary),
                title: const Text(
                  'Edit Task',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                onTap: () {
                  Navigator.pop(context);
                  onEdit();
                },
              ),

              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text(
                  'Delete Task',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  onDelete();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
