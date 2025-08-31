import 'package:hive/hive.dart';

import '../models/task.dart';

class HiveDataStore {
  late Box<Task> taskBox;

  // Added getter to expose the box if needed
  Box<Task> get box => taskBox;

  Future<void> init() async {
    taskBox = await Hive.openBox<Task>('tasks');
  }

  Future<List<Task>> getAllTasksForUser(String username) async {
    return taskBox.values.where((task) => task.username == username).toList();
  }

  Future<void> addTask({required Task task}) async {
    await taskBox.put(task.id, task);
  }

  Future<void> updateTask(Task task) async {
    await task.save();
  }

  Future<void> deleteTask(Task task) async {
    await task.delete();
  }

  Future<void> toggleTaskCompleted(Task task) async {
    task.isCompleted = !task.isCompleted;
    await task.save();

    if (task.isCompleted) {
      await handleTaskCompletion(task);
    }
  }

  Future<void> handleTaskCompletion(Task task) async {
    if (task.repeatPattern == RepeatPattern.none) return;

    DateTime? nextDueDate;
    final baseDate = task.dueDate ?? task.createdAtDate;

    switch (task.repeatPattern) {
      case RepeatPattern.daily:
        nextDueDate = baseDate.add(const Duration(days: 1));
        break;
      case RepeatPattern.weekly:
        nextDueDate = baseDate.add(const Duration(days: 7));
        break;
      case RepeatPattern.monthly:
        nextDueDate = DateTime(baseDate.year, baseDate.month + 1, baseDate.day);
        break;
      case RepeatPattern.yearly:
        nextDueDate = DateTime(baseDate.year + 1, baseDate.month, baseDate.day);
        break;
      case RepeatPattern.none:
        return;
    }

    if (nextDueDate != null) {
      final newTask = Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: task.title,
        subtitle: task.subtitle,
        isCompleted: false,
        createdAtDate: DateTime.now(),
        createdAtTime: DateTime.now(),
        username: task.username,
        priority: task.priority,
        category: task.category,
        dueDate: nextDueDate,
        repeatPattern: task.repeatPattern,
      );
      await addTask(task: newTask);
    }
  }
}
