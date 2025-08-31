import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:ui';


import '../../../data/hive_data_store.dart';
import '../../../models/task.dart';
import '../../../utils/colors.dart';
import '../../../view/tasks/task_view.dart';

class TaskWidget extends StatefulWidget {
  final Task task;
  final String currentUsername;
  final HiveDataStore dataStore;

  const TaskWidget({
    Key? key,
    required this.task,
    required this.currentUsername,
    required this.dataStore,
  }) : super(key: key);

  @override
  State<TaskWidget> createState() => _TaskWidgetState();
}

class _TaskWidgetState extends State<TaskWidget> with SingleTickerProviderStateMixin {
  late TextEditingController taskControllerForTitle;
  late TextEditingController taskControllerForSubtitle;

  @override
  void initState() {
    super.initState();
    taskControllerForTitle = TextEditingController(text: widget.task.title);
    taskControllerForSubtitle = TextEditingController(text: widget.task.subtitle ?? '');
  }

  @override
  void dispose() {
    taskControllerForTitle.dispose();
    taskControllerForSubtitle.dispose();
    super.dispose();
  }

  Color priorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Colors.redAccent;
      case TaskPriority.medium:
        return Colors.orangeAccent;
      case TaskPriority.low:
        return Colors.greenAccent;
    }
  }

  LinearGradient categoryGradient(String category, bool isDone) {
    if (isDone) {
      return LinearGradient(
        colors: [
          MyColors.primaryColor.withOpacity(0.25),
          MyColors.primaryColor.withOpacity(0.1),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    switch (category.toLowerCase()) {
      case 'work':
        return const LinearGradient(colors: [Color(0xFF1E3C72), Color(0xFF2A5298)]);
      case 'personal':
        return const LinearGradient(colors: [Color(0xFF56ab2f), Color(0xFFA8E063)]);
      case 'shopping':
        return const LinearGradient(colors: [Color(0xFFf7971e), Color(0xFFFFD200)]);
      case 'general':
      default:
        return const LinearGradient(colors: [Color(0xFF5f2c82), Color(0xFF49a09d)]);
    }
  }

  Color categoryBorderColor(String category) {
    switch (category.toLowerCase()) {
      case 'work':
        return Colors.blueAccent.shade400;
      case 'personal':
        return Colors.greenAccent.shade400;
      case 'shopping':
        return Colors.orangeAccent.shade400;
      case 'general':
      default:
        return Colors.purpleAccent.shade400;
    }
  }

  Icon categoryIcon(String category, bool isDone) {
    Color iconColor = isDone ? Colors.white70 : Colors.white;
    double iconSize = 28;
    var shadow = const [Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(1, 1))];

    switch (category.toLowerCase()) {
      case 'work':
        return Icon(Icons.work, size: iconSize, color: iconColor, shadows: shadow);
      case 'personal':
        return Icon(Icons.person, size: iconSize, color: iconColor, shadows: shadow);
      case 'shopping':
        return Icon(Icons.shopping_cart, size: iconSize, color: iconColor, shadows: shadow);
      case 'general':
      default:
        return Icon(Icons.task_alt, size: iconSize, color: iconColor, shadows: shadow);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDone = widget.task.isCompleted;
    final gradient = categoryGradient(widget.task.category, isDone);
    final borderColor = categoryBorderColor(widget.task.category);
    final icon = categoryIcon(widget.task.category, isDone);

    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (ctx) => TaskView(
              currentUsername: widget.currentUsername,
              taskControllerForTitle: taskControllerForTitle,
              taskControllerForSubtitle: taskControllerForSubtitle,
              task: widget.task,
              dataStore: widget.dataStore,
            ),
          ),
        );
        setState(() {});
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: borderColor.withOpacity(0.6),
              blurRadius: 14,
              spreadRadius: 2,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: isDone
                ? ImageFilter.blur(sigmaX: 1.5, sigmaY: 1.5)
                : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
              leading: GestureDetector(
                onTap: () {
                  setState(() {
                    widget.task.isCompleted = !isDone;
                    widget.task.save();
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone ? Colors.white24 : borderColor,
                    border: Border.all(
                      color: isDone ? Colors.white54 : Colors.white,
                      width: 2,
                    ),
                    boxShadow: [
                      if (!isDone)
                        BoxShadow(
                          color: borderColor.withOpacity(0.8),
                          blurRadius: 12,
                          spreadRadius: 1,
                          offset: const Offset(0, 4),
                        ),
                    ],
                  ),
                  child: isDone
                      ? const Icon(Icons.check, color: Colors.white, size: 24)
                      : icon,
                ),
              ),
              title: Text(
                taskControllerForTitle.text,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDone ? Colors.white70 : Colors.white,
                  decoration: isDone ? TextDecoration.lineThrough : null,
                  shadows: const [
                    Shadow(color: Colors.black45, offset: Offset(1, 1), blurRadius: 2),
                  ],
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (taskControllerForSubtitle.text.trim().isNotEmpty)
                      Text(
                        taskControllerForSubtitle.text,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDone ? Colors.white54 : Colors.white70,
                          fontWeight: FontWeight.w500,
                          decoration: isDone ? TextDecoration.lineThrough : null,
                          shadows: const [
                            Shadow(color: Colors.black38, offset: Offset(1, 1), blurRadius: 2),
                          ],
                        ),
                      ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            DateFormat('hh:mm a').format(widget.task.createdAtTime),
                            style: TextStyle(
                              fontSize: 13,
                              color: isDone ? Colors.white60 : Colors.white70,
                              shadows: const [
                                Shadow(color: Colors.black45, offset: Offset(1, 1), blurRadius: 2),
                              ],
                            ),
                          ),
                          Text(
                            DateFormat.yMMMEd().format(widget.task.createdAtDate),
                            style: TextStyle(
                              fontSize: 12,
                              color: isDone ? Colors.white60 : Colors.white70,
                              shadows: const [
                                Shadow(color: Colors.black45, offset: Offset(1, 1), blurRadius: 2),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
