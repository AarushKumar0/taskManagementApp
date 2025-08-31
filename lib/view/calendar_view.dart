import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/task.dart';
import '../utils/colors.dart';
import '../view/tasks/task_view.dart';
import '../data/hive_data_store.dart';

class CalendarView extends StatefulWidget {
  final String currentUsername;
  final HiveDataStore dataStore;

  const CalendarView({
    Key? key,
    required this.currentUsername,
    required this.dataStore,
  }) : super(key: key);

  @override
  _CalendarViewState createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  Map<DateTime, List<Task>> _groupedTasks = {};
  late ValueNotifier<List<Task>> _selectedTasks;

  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  final List<String> categories = ['General', 'Work', 'Personal', 'Shopping'];
  List<String> selectedCategories = [];
  List<TaskPriority> selectedPriorities = [];
  String completionFilter = 'All'; // All, Completed, Pending
  DateTime? dueDateStart;
  DateTime? dueDateEnd;

  String selectedSort = 'Due Date';
  final List<String> sortOptions = [
    'Due Date',
    'Priority',
    'Creation Date',
    'Alphabetical',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _selectedTasks = ValueNotifier([]);
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await widget.dataStore.getAllTasksForUser(widget.currentUsername);
    setState(() {
      _groupedTasks = _groupTasksByDate(tasks);
      _selectedTasks.value = _getTasksForDay(_selectedDay!);
    });
  }

  Map<DateTime, List<Task>> _groupTasksByDate(List<Task> tasks) {
    final Map<DateTime, List<Task>> data = {};
    for (var task in tasks) {
      final day = DateTime(task.createdAtDate.year, task.createdAtDate.month, task.createdAtDate.day);
      data[day] ??= [];
      data[day]!.add(task);
    }
    return data;
  }

  List<Task> _getTasksForDay(DateTime day) {
    final allTasks = _groupedTasks[DateTime(day.year, day.month, day.day)] ?? [];
    return _applyFiltersToList(allTasks);
  }

  List<Task> _applyFiltersToList(List<Task> tasks) {
    var filtered = tasks;

    if (selectedCategories.isNotEmpty) {
      filtered = filtered.where((t) => selectedCategories.contains(t.category)).toList();
    }

    if (completionFilter != 'All') {
      final bool completed = completionFilter == 'Completed';
      filtered = filtered.where((t) => t.isCompleted == completed).toList();
    }

    if (selectedPriorities.isNotEmpty) {
      filtered = filtered.where((t) => selectedPriorities.contains(t.priority)).toList();
    }

    if (dueDateStart != null && dueDateEnd != null) {
      filtered = filtered.where((t) =>
          t.dueDate != null &&
          !t.dueDate!.isBefore(dueDateStart!) &&
          !t.dueDate!.isAfter(dueDateEnd!)).toList();
    }

    switch (selectedSort) {
      case 'Due Date':
        filtered.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        break;
      case 'Priority':
        filtered.sort((a, b) => b.priority.index.compareTo(a.priority.index));
        break;
      case 'Creation Date':
        filtered.sort((a, b) => a.createdAtDate.compareTo(b.createdAtDate));
        break;
      case 'Alphabetical':
        filtered.sort((a, b) => a.title.compareTo(b.title));
        break;
    }

    return filtered;
  }

  Color priorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Colors.redAccent.shade400;
      case TaskPriority.medium:
        return Colors.orangeAccent.shade400;
      case TaskPriority.low:
        return Colors.lightGreenAccent.shade400;
    }
  }

  Future<void> _showFilterSortDialog() async {
    // Temporary copies for dialog state
    List<String> tempSelectedCategories = List.from(selectedCategories);
    List<TaskPriority> tempSelectedPriorities = List.from(selectedPriorities);
    String tempCompletionFilter = completionFilter;
    DateTime? tempDueStart = dueDateStart;
    DateTime? tempDueEnd = dueDateEnd;
    String tempSelectedSort = selectedSort;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1D1B33),
              title: const Text(
                'Filter & Sort Tasks',
                style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Categories', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: categories.map((cat) {
                        final isSelected = tempSelectedCategories.contains(cat);
                        return FilterChip(
                          label: Text(cat, style: const TextStyle(color: Colors.white)),
                          selected: isSelected,
                          selectedColor: Colors.cyanAccent.withOpacity(0.3),
                          checkmarkColor: Colors.cyanAccent,
                          backgroundColor: Colors.grey.shade800,
                          onSelected: (selected) {
                            setDialogState(() {
                              if (selected) {
                                tempSelectedCategories.add(cat);
                              } else {
                                tempSelectedCategories.remove(cat);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    const Text('Priority', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: TaskPriority.values.map((p) {
                        final isSelected = tempSelectedPriorities.contains(p);
                        return FilterChip(
                          label: Text(
                            p.toString().split('.').last.toUpperCase(),
                            style: const TextStyle(color: Colors.white),
                          ),
                          selected: isSelected,
                          selectedColor: priorityColor(p).withOpacity(0.3),
                          checkmarkColor: priorityColor(p),
                          backgroundColor: Colors.grey.shade800,
                          onSelected: (selected) {
                            setDialogState(() {
                              if (selected) {
                                tempSelectedPriorities.add(p);
                              } else {
                                tempSelectedPriorities.remove(p);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    const Text('Completion Status', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                    const SizedBox(height: 8),
                    DropdownButton<String>(
                      dropdownColor: const Color(0xFF1D1B33),
                      value: tempCompletionFilter,
                      isExpanded: true,
                      items: ['All', 'Completed', 'Pending'].map((status) {
                        return DropdownMenuItem<String>(
                          value: status,
                          child: Text(status, style: const TextStyle(color: Colors.white)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          tempCompletionFilter = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text('Due Date Range', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDatePickerBox(
                            context,
                            tempDueStart,
                            'Start',
                            (picked) => setDialogState(() => tempDueStart = picked),
                            isDark: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDatePickerBox(
                            context,
                            tempDueEnd,
                            'End',
                            (picked) => setDialogState(() => tempDueEnd = picked),
                            isDark: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text('Sort By', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                    const SizedBox(height: 8),
                    DropdownButton<String>(
                      dropdownColor: const Color(0xFF1D1B33),
                      value: tempSelectedSort,
                      isExpanded: true,
                      items: sortOptions.map((sort) {
                        return DropdownMenuItem<String>(
                          value: sort,
                          child: Text(sort, style: const TextStyle(color: Colors.white)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          tempSelectedSort = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          setDialogState(() {
                            tempSelectedCategories.clear();
                            tempSelectedPriorities.clear();
                            tempCompletionFilter = 'All';
                            tempDueStart = null;
                            tempDueEnd = null;
                            tempSelectedSort = 'Due Date';
                          });
                        },
                        child: const Text(
                          'Clear Filters & Sorting',
                          style: TextStyle(color: Colors.cyanAccent),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel', style: TextStyle(color: Colors.cyanAccent)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent),
                  onPressed: () async {
                    final allTasks = await widget.dataStore.getAllTasksForUser(widget.currentUsername);
                    setState(() {
                      selectedCategories = List.from(tempSelectedCategories);
                      selectedPriorities = List.from(tempSelectedPriorities);
                      completionFilter = tempCompletionFilter;
                      dueDateStart = tempDueStart;
                      dueDateEnd = tempDueEnd;
                      selectedSort = tempSelectedSort;
                      _groupedTasks = _groupTasksByDate(allTasks);
                      _selectedTasks.value = _getTasksForDay(_selectedDay!);
                    });
                    Navigator.of(context).pop();
                  },
                  child: const Text('Apply', style: TextStyle(color: Colors.black87)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildDatePickerBox(
    BuildContext context,
    DateTime? date,
    String label,
    ValueChanged<DateTime?> onDatePicked, {
    bool isDark = false,
  }) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
          builder: (context, child) {
            if (!isDark) return child!;
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: Colors.cyanAccent,
                  onPrimary: Colors.black,
                  surface: Color(0xFF1D1B33),
                  onSurface: Colors.white,
                ),
                dialogBackgroundColor: const Color(0xFF1D1B33),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          onDatePicked(picked);
        }
      },
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.cyanAccent.withOpacity(0.6)),
          borderRadius: BorderRadius.circular(6),
          color: const Color(0xFF252547),
        ),
        alignment: Alignment.center,
        child: Text(
          date != null ? DateFormat.yMd().format(date) : label,
          style: const TextStyle(fontSize: 14, color: Colors.cyanAccent),
        ),
      ),
    );
  }

  Widget _buildTaskItem(Task task) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Icon(
        task.isCompleted ? Icons.check_circle : Icons.circle_outlined,
        color: task.isCompleted ? Colors.cyanAccent : Colors.grey.shade600,
        size: 28,
        shadows: task.isCompleted
            ? [
                const Shadow(color: Colors.cyanAccent, blurRadius: 6),
              ]
            : null,
      ),
      title: Text(
        task.title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          fontSize: 16,
          color: Colors.cyanAccent.shade100,
          shadows: [
            Shadow(
              color: Colors.cyanAccent.withOpacity(0.8),
              blurRadius: 4,
            ),
          ],
        ),
      ),
      subtitle: Text(
        'Due: ' +
            (task.dueDate != null
                ? DateFormat.yMd().format(task.dueDate!)
                : 'None') +
            (task.repeatPattern != RepeatPattern.none
                ? ' • Repeats: ${task.repeatPattern.toString().split('.').last}'
                : ''),
        style: TextStyle(fontSize: 13, color: Colors.cyanAccent.shade200.withOpacity(0.7)),
      ),
      trailing: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: priorityColor(task.priority),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: priorityColor(task.priority).withOpacity(0.7),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TaskView(
              currentUsername: widget.currentUsername,
              taskControllerForTitle: TextEditingController(text: task.title),
              taskControllerForSubtitle: TextEditingController(text: task.subtitle ?? ''),
              task: task,
              dataStore: widget.dataStore,
            ),
          ),
        );
        final allTasks = await widget.dataStore.getAllTasksForUser(widget.currentUsername);
        setState(() {
          _groupedTasks = _groupTasksByDate(allTasks);
          _selectedTasks.value = _getTasksForDay(_selectedDay!);
        });
      },
    );
  }

  @override
  void dispose() {
    _selectedTasks.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF121026),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A2753),
        title: const Text(
          'Task Calendar',
          style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, shadows: [
            Shadow(color: Colors.cyanAccent, blurRadius: 6),
          ]),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.cyanAccent),
            onPressed: _showFilterSortDialog,
            tooltip: 'Filter & Sort Tasks',
          ),
        ],
        elevation: 3,
      ),
      body: Column(
        children: [
          TableCalendar<Task>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            eventLoader: (day) {
              final dayTasks = _groupedTasks[DateTime(day.year, day.month, day.day)] ?? [];
              return _applyFiltersToList(dayTasks);
            },
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
                _selectedTasks.value = _getTasksForDay(selectedDay);
              });
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Colors.cyanAccent.withOpacity(0.6),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.cyanAccent.withOpacity(0.8), blurRadius: 12),
                ],
              ),
              selectedDecoration: BoxDecoration(
                color: Colors.cyanAccent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.cyanAccent.withOpacity(0.9), blurRadius: 14),
                ],
              ),
              defaultTextStyle: const TextStyle(color: Colors.white70),
              weekendTextStyle: const TextStyle(color: Colors.cyanAccent),
              outsideDaysVisible: false,
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
              formatButtonDecoration: BoxDecoration(
                color: Color(0xFF2A2753),
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              formatButtonTextStyle: TextStyle(color: Colors.cyanAccent),
              leftChevronIcon: Icon(Icons.chevron_left, color: Colors.cyanAccent),
              rightChevronIcon: Icon(Icons.chevron_right, color: Colors.cyanAccent),
              titleTextStyle: TextStyle(
                color: Colors.cyanAccent,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                shadows: [
                  Shadow(color: Colors.cyanAccent, blurRadius: 6),
                ],
              ),
            ),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, tasks) {
                if (tasks.isEmpty) return const SizedBox();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: tasks.take(3).map((task) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: priorityColor(task.priority).withOpacity(0.9),
                        boxShadow: [
                          BoxShadow(
                            color: priorityColor(task.priority).withOpacity(0.9),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ValueListenableBuilder<List<Task>>(
              valueListenable: _selectedTasks,
              builder: (context, value, _) {
                if (value.isEmpty) {
                  return Center(
                    child: Text(
                      'No tasks for this day',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.cyanAccent.withOpacity(0.5),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: value.length,
                  itemBuilder: (context, index) => _buildTaskItem(value[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
