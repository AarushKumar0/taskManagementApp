import 'package:flutter/material.dart';
import 'package:flutter_hive_tdo/view/analytics_view.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../data/hive_data_store.dart';
import '../tasks/task_view.dart';
import '../home/widgets/task_widget.dart';
import '../../view/calendar_view.dart';

class HomeView extends StatefulWidget {
  final String currentUsername;
  final HiveDataStore dataStore;

  const HomeView({
    Key? key,
    required this.currentUsername,
    required this.dataStore,
  }) : super(key: key);

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  List<Task> allTasks = [];
  List<Task> filteredTasks = [];

  bool _showTodaysTasksOnly = false;

  List<String> categories = ['General', 'Work', 'Personal', 'Shopping'];
  List<String> selectedCategories = [];

  List<TaskPriority> selectedPriorities = [];

  String completionFilter = 'All';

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
    loadTasks();
  }

  Future<void> loadTasks() async {
    final tasks = await widget.dataStore.getAllTasksForUser(widget.currentUsername);
    setState(() {
      allTasks = tasks;
      applyFiltersAndSorting();
    });
  }

  void applyFiltersAndSorting() {
    List<Task> tempTasks = allTasks;

    if (_showTodaysTasksOnly) {
      final now = DateTime.now();
      tempTasks = tempTasks.where((t) {
        final d = t.dueDate;
        return d != null &&
            d.year == now.year &&
            d.month == now.month &&
            d.day == now.day;
      }).toList();
    }
    if (selectedCategories.isNotEmpty) {
      tempTasks = tempTasks.where((t) => selectedCategories.contains(t.category)).toList();
    }
    if (completionFilter != 'All') {
      bool completed = completionFilter == 'Completed';
      tempTasks = tempTasks.where((t) => t.isCompleted == completed).toList();
    }
    if (selectedPriorities.isNotEmpty) {
      tempTasks = tempTasks.where((t) => selectedPriorities.contains(t.priority)).toList();
    }
    if (dueDateStart != null && dueDateEnd != null) {
      tempTasks = tempTasks.where((t) =>
          t.dueDate != null &&
          t.dueDate!.isAfter(dueDateStart!.subtract(const Duration(days: 1))) &&
          t.dueDate!.isBefore(dueDateEnd!.add(const Duration(days: 1)))).toList();
    }
    switch (selectedSort) {
      case 'Due Date':
        tempTasks.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        break;
      case 'Priority':
        tempTasks.sort((a, b) => b.priority.index.compareTo(a.priority.index));
        break;
      case 'Creation Date':
        tempTasks.sort((a, b) => a.createdAtDate.compareTo(b.createdAtDate));
        break;
      case 'Alphabetical':
        tempTasks.sort((a, b) => a.title.compareTo(b.title));
        break;
    }

    setState(() {
      filteredTasks = tempTasks;
    });
  }

  Future<void> _showFiltersDialog() async {
    List<String> tempSelectedCategories = List.from(selectedCategories);
    List<TaskPriority> tempSelectedPriorities = List.from(selectedPriorities);
    String tempCompletionFilter = completionFilter;
    DateTime? tempDueStart = dueDateStart;
    DateTime? tempDueEnd = dueDateEnd;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E2C),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text(
                'Filter Tasks',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDarkLabel('Categories'),
                    Wrap(
                      spacing: 8,
                      children: categories.map((cat) {
                        final isSelected = tempSelectedCategories.contains(cat);
                        return FilterChip(
                          label: Text(cat, style: TextStyle(color: isSelected ? Colors.black : Colors.white)),
                          selected: isSelected,
                          selectedColor: Colors.amberAccent,
                          checkmarkColor: Colors.black,
                          backgroundColor: Colors.grey[800],
                          onSelected: (bool selected) {
                            setDialogState(() {
                              selected
                                  ? tempSelectedCategories.add(cat)
                                  : tempSelectedCategories.remove(cat);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    _buildDarkLabel('Priority'),
                    Wrap(
                      spacing: 8,
                      children: TaskPriority.values.map((p) {
                        final isSelected = tempSelectedPriorities.contains(p);
                        return FilterChip(
                          label: Text(
                            p.toString().split('.').last.toUpperCase(),
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          selected: isSelected,
                          selectedColor: Colors.cyanAccent,
                          checkmarkColor: Colors.black,
                          backgroundColor: Colors.grey[800],
                          onSelected: (bool selected) {
                            setDialogState(() {
                              selected
                                  ? tempSelectedPriorities.add(p)
                                  : tempSelectedPriorities.remove(p);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    _buildDarkLabel('Completion Status'),
                    DropdownButton<String>(
                      isExpanded: true,
                      dropdownColor: Colors.grey[900],
                      style: const TextStyle(color: Colors.white),
                      value: tempCompletionFilter,
                      items: ['All', 'Completed', 'Pending'].map((status) {
                        return DropdownMenuItem<String>(
                          value: status,
                          child: Text(status),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          tempCompletionFilter = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildDarkLabel('Due Date Range'),
                    Row(
                      children: [
                        _buildDateSelector(context, tempDueStart, 'Start', (picked) {
                          setDialogState(() {
                            tempDueStart = picked;
                          });
                        }),
                        const SizedBox(width: 10),
                        _buildDateSelector(context, tempDueEnd, 'End', (picked) {
                          setDialogState(() {
                            tempDueEnd = picked;
                          });
                        }),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          setDialogState(() {
                            tempSelectedCategories.clear();
                            tempSelectedPriorities.clear();
                            tempCompletionFilter = 'All';
                            tempDueStart = null;
                            tempDueEnd = null;
                          });
                        },
                        child: const Text('Clear Filters', style: TextStyle(color: Colors.redAccent)),
                      ),
                    )
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purpleAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    setState(() {
                      selectedCategories = List.from(tempSelectedCategories);
                      selectedPriorities = List.from(tempSelectedPriorities);
                      completionFilter = tempCompletionFilter;
                      dueDateStart = tempDueStart;
                      dueDateEnd = tempDueEnd;
                      applyFiltersAndSorting();
                    });
                    Navigator.of(context).pop();
                  },
                  child: const Text('Apply', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildDarkLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white70,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context, DateTime? date, String label, Function(DateTime) onPicked) {
    return Expanded(
      child: GestureDetector(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: date ?? DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
            builder: (context, child) {
              return Theme(
                data: ThemeData.dark().copyWith(
                  colorScheme: const ColorScheme.dark(
                    primary: Colors.deepPurple,
                    onPrimary: Colors.white,
                    surface: Color(0xFF222235),
                  ),
                ),
                child: child!,
              );
            },
          );
          if (picked != null) {
            onPicked(picked);
          }
        },
        child: Container(
          height: 45,
          decoration: BoxDecoration(
            color: Colors.grey[800],
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            date != null ? DateFormat.yMMMd().format(date) : label,
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, Color color, VoidCallback onPressed) {
    return IconButton(
      icon: Icon(icon, color: color),
      onPressed: onPressed,
      splashRadius: 28,
    );
  }

  Widget _buildSortPopup() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.sort, color: Colors.white),
      onSelected: (value) {
        setState(() {
          selectedSort = value;
          applyFiltersAndSorting();
        });
      },
      itemBuilder: (context) {
        return sortOptions.map((sort) {
          return PopupMenuItem<String>(
            value: sort,
            child: Text(sort, style: const TextStyle(fontWeight: FontWeight.w600)),
          );
        }).toList();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E2C),
        elevation: 6,
        centerTitle: true,
        title: const Text(
          'Tasks',
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            shadows: [Shadow(color: Colors.black26, offset: Offset(0, 2), blurRadius: 4)],
          ),
        ),
        actions: [
          _buildIconButton(Icons.today, _showTodaysTasksOnly ? Colors.amberAccent : Colors.white, () {
            setState(() {
              _showTodaysTasksOnly = !_showTodaysTasksOnly;
              applyFiltersAndSorting();
            });
          }),
          _buildIconButton(Icons.filter_alt, Colors.white, _showFiltersDialog),
          _buildSortPopup(),
          _buildIconButton(Icons.calendar_today, Colors.white, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CalendarView(
                  currentUsername: widget.currentUsername,
                  dataStore: widget.dataStore,
                ),
              ),
            );
          }),
          _buildIconButton(Icons.analytics, Colors.white, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AnalyticsView(tasks: allTasks)),
            );
          }),
          const SizedBox(width: 6),
        ],
      ),
      body: filteredTasks.isEmpty
          ? Center(
              child: Text(
                'No tasks found',
                style: theme.textTheme.titleLarge?.copyWith(color: Colors.grey[400]),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: filteredTasks.length,
              itemBuilder: (context, index) {
                final task = filteredTasks[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: TaskWidget(
                    task: task,
                    currentUsername: widget.currentUsername,
                    dataStore: widget.dataStore,
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purpleAccent,
        tooltip: 'Add New Task',
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TaskView(
                currentUsername: widget.currentUsername,
                taskControllerForTitle: TextEditingController(),
                taskControllerForSubtitle: TextEditingController(),
                dataStore: widget.dataStore,
              ),
            ),
          );
          await loadTasks();
        },
        child: const Icon(Icons.add, size: 30),
        splashColor: Colors.deepPurple,
      ),
    );
  }
}
