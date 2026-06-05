import 'package:flutter/material.dart';
import 'package:spend_wise/models/todo.dart';
import 'package:intl/intl.dart';

class TodoTile extends StatelessWidget {
  const TodoTile({
    super.key,
    required this.todo,
    required this.onChanged,
  });

  final Todo todo;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return CheckboxListTile(
      value: todo.isDone,
      onChanged: onChanged,
      activeColor: colorScheme.primary,
      checkboxShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      title: Text(
        todo.title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          decoration: todo.isDone ? TextDecoration.lineThrough : null,
          decorationColor: colorScheme.primary,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          'Added on ${DateFormat.yMMMd().format(todo.createdAt)}',
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
