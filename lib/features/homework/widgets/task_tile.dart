import 'package:flutter/material.dart';
import '../../homework/data/models/homework.dart';
import '../../../utils/date_format.dart';

class TaskTile extends StatelessWidget {
  final Homework task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = '${task.subject} • ${fmtDate(task.due)}';
    final overdue = isOverdue(task.due);
    final dueSoon = isDueSoon(task.due);

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        leading: Checkbox(value: task.completed, onChanged: (_) => onToggle()),
        title: Text(
          task.title,
          style: task.completed
              ? const TextStyle(
              decoration: TextDecoration.lineThrough, color: Colors.grey)
              : null,
        ),
        subtitle: Row(
          children: [
            Expanded(child: Text(subtitle)),
            if (overdue)
              const Padding(
                padding: EdgeInsets.only(left: 8.0),
                child: Chip(
                  label: Text('Overdue', style: TextStyle(color: Colors.white)),
                  backgroundColor: Colors.red,
                  visualDensity: VisualDensity.compact,
                ),
              )
            else if (dueSoon)
              const Padding(
                padding: EdgeInsets.only(left: 8.0),
                child: Chip(
                  label: Text('Due soon'),
                  backgroundColor: Colors.orange,
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
        onTap: onEdit,
      ),
    );
  }
}
