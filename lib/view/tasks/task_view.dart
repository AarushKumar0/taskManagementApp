import 'package:flutter/material.dart';
import 'package:flutter_hive_tdo/utils/constanst.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../utils/colors.dart';
import '../../utils/strings.dart';
import '../../data/hive_data_store.dart';

class TaskView extends StatefulWidget {
  final TextEditingController taskControllerForTitle;
  final TextEditingController taskControllerForSubtitle;
  final Task? task;
  final String currentUsername;
  final HiveDataStore dataStore;

  TaskView({
    Key? key,
    required this.taskControllerForTitle,
    required this.taskControllerForSubtitle,
    required this.currentUsername,
    required this.dataStore,
    this.task,
  }) : super(key: key);

  @override
  State<TaskView> createState() => _TaskViewState();
}

class _TaskViewState extends State<TaskView> {
  DateTime? time;
  DateTime? date;
  DateTime? dueDate;
  TaskPriority? priority;
  RepeatPattern repeatPattern = RepeatPattern.none;

  String selectedCategory = 'General';
  final List<String> categories = ['General', 'Work', 'Personal', 'Shopping'];

  @override
  void initState() {
    super.initState();
    priority = widget.task?.priority ?? TaskPriority.medium;
    selectedCategory = widget.task?.category ?? 'General';
    dueDate = widget.task?.dueDate;
    repeatPattern = widget.task?.repeatPattern ?? RepeatPattern.none;
  }

  String showTime(DateTime? time) {
    if (widget.task?.createdAtTime == null) {
      if (time == null) return DateFormat('hh:mm a').format(DateTime.now());
      return DateFormat('hh:mm a').format(time);
    } else {
      return DateFormat('hh:mm a').format(widget.task!.createdAtTime);
    }
  }

  DateTime showTimeAsDateTime(DateTime? time) {
    if (widget.task?.createdAtTime == null) {
      return time ?? DateTime.now();
    } else {
      return widget.task!.createdAtTime;
    }
  }

  String showDate(DateTime? date) {
    if (widget.task?.createdAtDate == null) {
      if (date == null) return DateFormat.yMMMEd().format(DateTime.now());
      return DateFormat.yMMMEd().format(date);
    } else {
      return DateFormat.yMMMEd().format(widget.task!.createdAtDate);
    }
  }

  DateTime showDateAsDateTime(DateTime? date) {
    if (widget.task?.createdAtDate == null) {
      return date ?? DateTime.now();
    } else {
      return widget.task!.createdAtDate;
    }
  }

  String showDueDate(DateTime? dueDate) {
    if (dueDate == null) return 'No due date set';
    return DateFormat.yMMMEd().format(dueDate);
  }

  bool isTaskAlreadyExistBool() {
    return (widget.taskControllerForTitle.text.isEmpty &&
        widget.taskControllerForSubtitle.text.isEmpty);
  }

  Future<void> isTaskAlreadyExistUpdateTask() async {
    final title = widget.taskControllerForTitle.text.trim();
    final subtitle = widget.taskControllerForSubtitle.text.trim();

    if (title.isEmpty || subtitle.isEmpty) {
      emptyFieldsWarning(context);
      return;
    }

    if (widget.task != null) {
      widget.task!.title = title;
      widget.task!.subtitle = subtitle;
      if (time != null) widget.task!.createdAtTime = time!;
      if (date != null) widget.task!.createdAtDate = date!;
      widget.task!.priority = priority ?? TaskPriority.medium;
      widget.task!.category = selectedCategory;
      widget.task!.dueDate = dueDate;
      widget.task!.repeatPattern = repeatPattern;
      await widget.task!.save();
      Navigator.of(context).pop();
    } else {
      final newTask = Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        subtitle: subtitle,
        isCompleted: false,
        createdAtDate: date ?? DateTime.now(),
        createdAtTime: time ?? DateTime.now(),
        username: widget.currentUsername,
        priority: priority ?? TaskPriority.medium,
        category: selectedCategory,
        dueDate: dueDate,
        repeatPattern: repeatPattern,
      );

      await widget.dataStore.addTask(task: newTask);
      Navigator.of(context).pop();
    }
  }

  Future<void> deleteTask() async {
    if (widget.task != null) {
      await widget.task!.delete();
    }
  }

  Color priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return const Color(0xFFFF5F7E); // Neon Pink
      case TaskPriority.medium:
        return const Color(0xFFFFC300); // Neon Yellow
      case TaskPriority.low:
        return const Color(0xFF00D1FF); // Neon Cyan
    }
  }

  Color getCategoryColor(String category) {
    switch (category) {
      case 'Work':
        return const Color(0xFF9F5FFF); // Neon Purple
      case 'Personal':
        return const Color(0xFFFF5F7E); // Neon Pink
      case 'Shopping':
        return const Color(0xFFFFC300); // Neon Yellow
      default:
        return const Color(0xFF00D1FF); // Neon Cyan
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFF1E1E2E),
        appBar: const MyAppBar(),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 25),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A3B).withOpacity(0.95),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purpleAccent.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopText(textTheme),
                    const SizedBox(height: 20),
                    _buildMiddleTextFieldsANDTimeAndDateSelection(context, textTheme),
                    const SizedBox(height: 20),
                    _buildPriorityDropdown(theme),
                    _buildCategoryDropdown(theme),
                    _buildDueDatePicker(context, theme),
                    _buildRepeatPatternDropdown(theme),
                    _buildBottomButtons(context, theme),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Padding _buildPriorityDropdown(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(
            'Priority:',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600, color: Colors.white70),
          ),
          const SizedBox(width: 20),
          DropdownButton<TaskPriority>(
            value: priority,
            dropdownColor: const Color(0xFF2E2E3E),
            elevation: 6,
            style: TextStyle(
              color: priorityColor(priority ?? TaskPriority.medium),
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
            items: TaskPriority.values.map((priority) {
              return DropdownMenuItem<TaskPriority>(
                value: priority,
                child: Text(priority.toString().split('.').last.toUpperCase()),
              );
            }).toList(),
            onChanged: (newPriority) {
              setState(() {
                priority = newPriority;
              });
            },
          )
        ],
      ),
    );
  }

  Padding _buildCategoryDropdown(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(
            'Category:',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600, color: Colors.white70),
          ),
          const SizedBox(width: 20),
          DropdownButton<String>(
            value: selectedCategory,
            dropdownColor: const Color(0xFF2E2E3E),
            elevation: 6,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600, color: getCategoryColor(selectedCategory)),
            items: categories.map((cat) {
              return DropdownMenuItem<String>(
                value: cat,
                child: Text(cat),
              );
            }).toList(),
            onChanged: (newCategory) {
              setState(() {
                selectedCategory = newCategory!;
              });
            },
          )
        ],
      ),
    );
  }

  Padding _buildDueDatePicker(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: GestureDetector(
        onTap: () async {
          DateTime initialDate = dueDate ?? DateTime.now();
          final pickedDate = await showDatePicker(
            context: context,
            initialDate: initialDate,
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
            builder: (context, child) => Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: Color(0xFF9F5FFF),
                  onPrimary: Colors.white,
                  surface: Color(0xFF2A2A3B),
                  onSurface: Colors.white70,
                ),
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF9F5FFF),
                  ),
                ),
              ),
              child: child!,
            ),
          );
          if (pickedDate != null) {
            setState(() {
              dueDate = pickedDate;
            });
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: const Color(0xFF252537),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFF9F5FFF).withOpacity(0.4)),
            boxShadow: [
              BoxShadow(
                color: Colors.purpleAccent.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Text(
                'Due Date:',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600, color: Colors.white70),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  dueDate != null ? DateFormat.yMMMEd().format(dueDate!) : 'No due date set',
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w500, color: Colors.white70),
                ),
              ),
              if (dueDate != null)
                IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFFFF5F7E)),
                  onPressed: () {
                    setState(() {
                      dueDate = null;
                    });
                  },
                  splashRadius: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Padding _buildRepeatPatternDropdown(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(
            'Repeat:',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600, color: Colors.white70),
          ),
          const SizedBox(width: 20),
          DropdownButton<RepeatPattern>(
            value: repeatPattern,
            dropdownColor: const Color(0xFF2E2E3E),
            elevation: 6,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600, color: Colors.cyanAccent),
            items: RepeatPattern.values.map((pattern) {
              return DropdownMenuItem<RepeatPattern>(
                value: pattern,
                child: Text(pattern.toString().split('.').last.toUpperCase()),
              );
            }).toList(),
            onChanged: (newPattern) {
              setState(() {
                repeatPattern = newPattern ?? RepeatPattern.none;
              });
            },
          ),
        ],
      ),
    );
  }

  Padding _buildBottomButtons(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, top: 30),
      child: Row(
        mainAxisAlignment: isTaskAlreadyExistBool()
            ? MainAxisAlignment.center
            : MainAxisAlignment.spaceEvenly,
        children: [
          if (!isTaskAlreadyExistBool())
            SizedBox(
              width: 160,
              height: 55,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.delete_outline, color: Color(0xFF9F5FFF)),
                label: Text(
                  MyString.deleteTask,
                  style: const TextStyle(
                      color: Color(0xFF9F5FFF), fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF9F5FFF), width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shadowColor: const Color(0xFF9F5FFF).withOpacity(0.4),
                ),
                onPressed: () async {
                  await deleteTask();
                  Navigator.pop(context);
                },
              ),
            ),
          SizedBox(
            width: 160,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9F5FFF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 10,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shadowColor: const Color(0xFF9F5FFF).withOpacity(0.8),
              ),
              onPressed: () async {
                await isTaskAlreadyExistUpdateTask();
              },
              child: Text(
                isTaskAlreadyExistBool()
                    ? MyString.addTaskString
                    : MyString.updateTaskString,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  SizedBox _buildMiddleTextFieldsANDTimeAndDateSelection(
      BuildContext context, TextTheme textTheme) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      height: 535,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10, bottom: 8),
            child: Text(
              MyString.titleOfTitleTextField,
              style: textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold, color: Colors.cyanAccent),
            ),
          ),
          Container(
            width: MediaQuery.of(context).size.width,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              shadowColor: Colors.deepPurpleAccent.withOpacity(0.6),
              color: const Color(0xFF2A2A3B),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                child: TextFormField(
                  controller: widget.taskControllerForTitle,
                  maxLines: 6,
                  cursorHeight: 55,
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(color: Colors.cyanAccent, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: "Enter task title...",
                    hintStyle: TextStyle(color: Colors.white38),
                  ),
                  onFieldSubmitted: (value) => setState(() {}),
                  onChanged: (value) => setState(() {}),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: MediaQuery.of(context).size.width,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              shadowColor: Colors.deepPurpleAccent.withOpacity(0.6),
              color: const Color(0xFF2A2A3B),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                child: TextFormField(
                  controller: widget.taskControllerForSubtitle,
                  style:
                      theme.textTheme.bodyLarge?.copyWith(color: Colors.white70),
                  decoration: InputDecoration(
                    prefixIcon:
                        const Icon(Icons.bookmark_border, color: Colors.white38),
                    border: InputBorder.none,
                    counter: Container(),
                    hintText: MyString.addNote,
                    hintStyle: TextStyle(color: Colors.white38),
                  ),
                  onFieldSubmitted: (value) => setState(() {}),
                  onChanged: (value) => setState(() {}),
                ),
              ),
            ),
          ),

          // Time picker
          GestureDetector(
            onTap: () async {
              TimeOfDay? selectedTime = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(showTimeAsDateTime(time)),
                builder: (context, child) => Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.dark(
                      primary: Color(0xFF9F5FFF),
                      onPrimary: Colors.white,
                      onSurface: Colors.white70,
                    ),
                    textButtonTheme: TextButtonThemeData(
                      style:
                          TextButton.styleFrom(foregroundColor: Color(0xFF9F5FFF)),
                    ),
                  ),
                  child: child!,
                ),
              );
              if (selectedTime != null) {
                setState(() {
                  final now = DateTime.now();
                  time = DateTime(now.year, now.month, now.day,
                      selectedTime.hour
, selectedTime.minute);
});
}
FocusManager.instance.primaryFocus?.unfocus();
},
child: Container(
margin: const EdgeInsets.fromLTRB(5, 25, 5, 10),
width: double.infinity,
height: 60,
decoration: BoxDecoration(
color: const Color(0xFF252537),
borderRadius: BorderRadius.circular(18),
border: Border.all(
color: const Color(0xFF9F5FFF).withOpacity(0.3),
width: 1.2,
),
boxShadow: [
BoxShadow(
color: Colors.purpleAccent.withOpacity(0.15),
blurRadius: 8,
offset: const Offset(0, 5),
)
],
),
child: Row(
children: [
Padding(
padding: const EdgeInsets.only(left: 16),
child: Text(
MyString.timeString,
style: textTheme.titleMedium
?.copyWith(fontWeight: FontWeight.w600, color: Colors.white70),
),
),
const Spacer(),
Container(
margin: const EdgeInsets.only(right: 16),
padding:
const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
decoration: BoxDecoration(
borderRadius: BorderRadius.circular(15),
color: const Color(0xFF1E1E2E),
boxShadow: [
BoxShadow(
color: Colors.purpleAccent.withOpacity(0.3),
blurRadius: 4,
offset: const Offset(0, 2),
)
],
),
alignment: Alignment.center,
child: Text(
showTime(time),
style: const TextStyle(
fontSize: 18,
fontWeight: FontWeight.w700,
color: Colors.cyanAccent),
),
),
],
),
),
),


      // Date picker
      GestureDetector(
        onTap: () async {
          final pickedDate = await showDatePicker(
            context: context,
            initialDate: showDateAsDateTime(date),
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
            builder: (context, child) => Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: Color(0xFF9F5FFF),
                  onPrimary: Colors.white,
                  onSurface: Colors.white70,
                ),
                textButtonTheme: TextButtonThemeData(
                  style:
                      TextButton.styleFrom(foregroundColor: Color(0xFF9F5FFF)),
                ),
              ),
              child: child!,
            ),
          );
          if (pickedDate != null) {
            setState(() {
              date = pickedDate;
            });
          }
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Container(
          margin: const EdgeInsets.fromLTRB(5, 10, 5, 10),
          width: double.infinity,
          height: 60,
          decoration: BoxDecoration(
            color: const Color(0xFF252537),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF9F5FFF).withOpacity(0.3),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.purpleAccent.withOpacity(0.15),
                blurRadius: 8,
                offset: const Offset(0, 5),
              )
            ],
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Text(
                  MyString.dateString,
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600, color: Colors.white70),
                ),
              ),
              const Spacer(),
              Container(
                margin: const EdgeInsets.only(right: 16),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: const Color(0xFF1E1E2E),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purpleAccent.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  showDate(date),
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.cyanAccent),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  ),
);
}

Padding _buildTopText(TextTheme textTheme) {
return Padding(
padding: const EdgeInsets.only(bottom: 10),
child: Text(
widget.task == null ? 'Add New Task' : 'Edit Task',
style: textTheme.headlineMedium?.copyWith(
fontWeight: FontWeight.bold,
color: const Color(0xFF9F5FFF),
shadows: [
Shadow(
color: Colors.purpleAccent.withOpacity(0.7),
blurRadius: 10,
offset: const Offset(0, 0),
),
],
),
),
);
}
}

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
const MyAppBar({Key? key}) : super(key: key);

@override
Widget build(BuildContext context) {
return AppBar(
title: const Text(
'Task Details',
style: TextStyle(
color: Colors.cyanAccent,
fontWeight: FontWeight.bold,
shadows: [
Shadow(
color: Colors.purpleAccent,
blurRadius: 8,
offset: Offset(0, 0),
),
],
),
),
centerTitle: true,
backgroundColor: const Color(0xFF1E1E2E),
elevation: 0,
shadowColor: Colors.transparent,
iconTheme: const IconThemeData(color: Colors.cyanAccent),
);
}

@override
Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
