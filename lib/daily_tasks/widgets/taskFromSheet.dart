// import 'package:flutter/material.dart';
//
// import '../../modal/task_modal.dart';
// import '../daily_task.dart';
//
// class TaskFormSheet extends StatefulWidget {
//   const TaskFormSheet({super.key, this.task});
//
//   final Task? task;
//
//   @override
//   State<TaskFormSheet> createState() => _TaskFormSheetState();
// }
//
// class _TaskFormSheetState extends State<TaskFormSheet> {
//   final _formKey = GlobalKey<FormState>();
//   late String _title;
//   late String _description;
//   late TimeOfDay _dueTime;
//   late TaskPriority _priority;
//
//   @override
//   void initState() {
//     super.initState();
//     _title = widget.task?.title ?? '';
//     _description = widget.task?.description ?? '';
//     _dueTime = widget.task?.dueTime ?? TimeOfDay.now();
//     _priority = widget.task?.priority ?? TaskPriority.medium;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isEditing = widget.task != null;
//     return Padding(
//       padding: EdgeInsets.only(
//         left: 20,
//         right: 20,
//         bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//         top: 20,
//       ),
//       child: Form(
//         key: _formKey,
//         child: Wrap(
//           runSpacing: 12,
//           children: [
//             Text(
//               isEditing ? 'Edit task' : 'New task',
//               style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
//             ),
//             TextFormField(
//               initialValue: _title,
//               decoration: const InputDecoration(labelText: 'Title'),
//               validator: (value) => (value == null || value.trim().isEmpty) ? 'Title required' : null,
//               onSaved: (value) => _title = value!.trim(),
//             ),
//             TextFormField(
//               initialValue: _description,
//               decoration: const InputDecoration(labelText: 'Description'),
//               maxLines: 3,
//               onSaved: (value) => _description = value?.trim() ?? '',
//             ),
//             ListTile(
//               contentPadding: EdgeInsets.zero,
//               title: const Text('Due time'),
//               subtitle: Text(_dueTime.format(context)),
//               trailing: const Icon(Icons.schedule),
//               onTap: () async {
//                 final picked = await showTimePicker(context: context, initialTime: _dueTime);
//                 if (picked != null) setState(() => _dueTime = picked);
//               },
//             ),
//             DropdownButtonFormField<TaskPriority>(
//               value: _priority,
//               decoration: const InputDecoration(labelText: 'Priority'),
//               items: TaskPriority.values
//                   .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
//                   .toList(),
//               onChanged: (value) => setState(() => _priority = value ?? TaskPriority.medium),
//             ),
//             const SizedBox(height: 8),
//             FilledButton(
//               onPressed: _submit,
//               style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
//               child: Text(isEditing ? 'Save changes' : 'Create task'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//
//   void _submit() {
//     if (!_formKey.currentState!.validate()) return;
//     _formKey.currentState!.save();
//
//     final task = widget.task?.copy() ??
//         Task(
//           id: DateTime.now().millisecondsSinceEpoch.toString(),
//           title: '',
//           description: '',
//           dueTime: _dueTime,
//         );
//
//     task
//       ..title = _title
//       ..description = _description
//       ..dueTime = _dueTime
//       ..priority = _priority;
//
//     Navigator.pop(context, task);
//   }
// }

import 'package:flutter/material.dart';
import '../../modal/task_modal.dart';
import '../daily_task.dart';

class TaskFormSheet extends StatefulWidget {
  const TaskFormSheet({super.key, this.task});

  final Task? task;

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _description;
  late TimeOfDay _dueTime;
  late TaskPriority _priority;

  @override
  void initState() {
    super.initState();
    _title = widget.task?.title ?? '';
    _description = widget.task?.description ?? '';
    _dueTime = widget.task?.dueTime ?? TimeOfDay.now();
    _priority = widget.task?.priority ?? TaskPriority.medium;
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.task != null;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: Wrap(
          runSpacing: 16,
          children: [
            Text(
              isEditing ? 'Edit Task' : 'New Task',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            _buildTitleField(),
            _buildDescriptionField(),
            _buildDueTimeField(context),
            _buildPriorityDropdown(),
            const SizedBox(height: 16),
            _buildSubmitButton(isEditing),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      initialValue: _title,
      decoration: const InputDecoration(labelText: 'Title'),
      validator: (value) =>
      (value == null || value.trim().isEmpty) ? 'Title required' : null,
      onSaved: (value) => _title = value!.trim(),
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      initialValue: _description,
      decoration: const InputDecoration(labelText: 'Description'),
      maxLines: 2,
      onSaved: (value) => _description = value?.trim() ?? '',
    );
  }

  Widget _buildDueTimeField(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Due Time'),
      subtitle: Text(_dueTime.format(context)),
      trailing: const Icon(Icons.schedule),
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: _dueTime);
        if (picked != null) setState(() => _dueTime = picked);
      },
    );
  }

  Widget _buildPriorityDropdown() {
    return DropdownButtonFormField<TaskPriority>(
      value: _priority,
      decoration: const InputDecoration(labelText: 'Priority'),
      items: TaskPriority.values
          .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
          .toList(),
      onChanged: (value) => setState(() => _priority = value ?? TaskPriority.medium),
    );
  }

  Widget _buildSubmitButton(bool isEditing) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: _submit,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
        ),
        child: Text(isEditing ? 'Save Changes' : 'Create Task'),
      ),
    );
  }

  // void _submit() {
  //   if (!_formKey.currentState!.validate()) return;
  //   _formKey.currentState!.save();
  //
  //   final Task task = widget.task?.copy() ??
  //       Task(
  //         id: DateTime.now().millisecondsSinceEpoch.toString(),
  //         title: _title,
  //         description: _description,
  //         dueTime: _dueTime,
  //         priority: _priority,
  //       );
  //
  //   // If editing, update values
  //   task
  //     ..title = _title
  //     ..description = _description
  //     ..dueTime = _dueTime
  //     ..priority = _priority;
  //
  //   Navigator.pop(context, task);
  // }


  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final Task task = widget.task?.copy() ??
        Task(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _title,
          description: _description,
          dueTime: _dueTime,
          priority: _priority,
        );

    // If editing, update values and preserve notification ID
    task
      ..title = _title
      ..description = _description
      ..dueTime = _dueTime
      ..priority = _priority;
    // notificationId is preserved from copy() if editing

    Navigator.pop(context, task);
  }


}
