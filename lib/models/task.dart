import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
enum TaskPriority {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
}

@HiveType(typeId: 1)
enum RepeatPattern {
  @HiveField(0)
  none,
  @HiveField(1)
  daily,
  @HiveField(2)
  weekly,
  @HiveField(3)
  monthly,
  @HiveField(4)
  yearly,
}

@HiveType(typeId: 2)
class Task extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? subtitle;

  @HiveField(3)
  bool isCompleted;

  @HiveField(4)
  DateTime createdAtDate;

  @HiveField(5)
  DateTime createdAtTime;

  @HiveField(6)
  String username;

  @HiveField(7)
  TaskPriority priority;

  @HiveField(8)
  String category;

  @HiveField(9)
  DateTime? dueDate;

  @HiveField(10)
  RepeatPattern repeatPattern;

  Task({
    required this.id,
    required this.title,
    this.subtitle,
    this.isCompleted = false,
    required this.createdAtDate,
    required this.createdAtTime,
    required this.username,
    this.priority = TaskPriority.low,
    this.category = 'General',
    this.dueDate,
    this.repeatPattern = RepeatPattern.none,
  });
}

