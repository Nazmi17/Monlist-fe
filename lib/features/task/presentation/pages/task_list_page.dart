// lib/features/task/presentation/pages/task_list_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/task_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/models/task.dart';
import '../../../../core/routes/routes.dart';
import '../widgets/task_card_widget.dart';
import '../widgets/empty_task_widget.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  DateTime _selectedDate = DateTime.now();
  String _selectedFilter = 'All';
  late ScrollController _dateScrollController;

  @override
  void initState() {
    super.initState();
    _dateScrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchTasks();
      _scrollToSelected();
    });
  }

  @override
  void dispose() {
    _dateScrollController.dispose();
    super.dispose();
  }

  List<DateTime> _getDates() {
    final today = DateTime.now();
    return List.generate(5, (index) => today.add(Duration(days: index - 2)));
  }

  String _getMonthName(DateTime date) {
    return DateFormat('MMM').format(date);
  }

  String _getDayName(DateTime date) {
    return DateFormat('E').format(date);
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  List<Task> _getFilteredTasks(List<Task> tasks) {
    switch (_selectedFilter) {
      case 'Share':
        return tasks.where((task) => task.folderId != null).toList();
      case 'In Progress':
        return tasks.where((task) => !task.complete).toList();
      case 'Completed':
        return tasks.where((task) => task.complete).toList();
      default:
        return tasks;
    }
  }

  void _scrollToSelected() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final today = DateTime.now();
      final diff = _selectedDate.difference(today).inDays;
      final selectedIndex = diff + 2;
      const itemExtent = 72.0;
      final screenWidth = MediaQuery.of(context).size.width;
      final itemLeft = 16.0 + selectedIndex * itemExtent;
      final itemCenter = itemLeft + 30.0;
      final targetOffset = itemCenter - (screenWidth / 2);
      _dateScrollController.animateTo(
        targetOffset.clamp(0.0, _dateScrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final taskProvider = context.watch<TaskProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1D1D1D),
        elevation: 0,
        title: const Text(
          'My Tasks',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () async {
              // Show logout confirmation
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: const Color(0xFF1D1D1D),
                  title: const Text(
                    'Logout',
                    style: TextStyle(color: Colors.white),
                  ),
                  content: const Text(
                    'Are you sure you want to logout?',
                    style: TextStyle(color: Colors.grey),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(
                        'Logout',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
              if (shouldLogout == true && mounted) {
                await authProvider.logout();
                if (mounted) {
                  Navigator.pushReplacementNamed(context, AppRoutes.login);
                }
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Date Selector
          Container(
            height: 101,
            color: const Color(0xFF1D1D1D),
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: ListView.builder(
              controller: _dateScrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _getDates().length,
              itemBuilder: (context, index) {
                final date = _getDates()[index];
                final isSelected = _isSameDay(date, _selectedDate);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDate = date;
                    });
                    _scrollToSelected();
                  },
                  child: Container(
                    width: 60,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF8875FF)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF8875FF)
                            : Colors.grey[800]!,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _getMonthName(date),
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected ? Colors.white : Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getDayName(date),
                          style: TextStyle(
                            fontSize: 11,
                            color: isSelected ? Colors.white : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Filter Chips
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: ['All', 'Share', 'In Progress', 'Completed'].map((
                  filter,
                ) {
                  final isSelected = _selectedFilter == filter;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF8875FF)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF8875FF)
                              : Colors.grey[700]!,
                        ),
                      ),
                      child: Text(
                        filter,
                        style: TextStyle(
                          fontSize: 14,
                          color: isSelected ? Colors.white : Colors.grey[400],
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          // Task List
          Expanded(
            child: taskProvider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF8875FF)),
                  )
                : _getFilteredTasks(taskProvider.tasks).isEmpty
                ? const EmptyTaskWidget()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _getFilteredTasks(taskProvider.tasks).length,
                    itemBuilder: (context, index) {
                      final task = _getFilteredTasks(taskProvider.tasks)[index];
                      return TaskCardWidget(
                        task: task,
                        onTap: () {
                          // TODO: Navigate to task detail
                        },
                        onToggleComplete: () async {
                          // Panggil toggle dan tunggu hasil
                          final success = await taskProvider.toggleTaskComplete(
                            task.id,
                          );
                          if (success) {
                            // Debug print (bisa dihapus nanti)
                            print(
                              'Toggle success for task ${task.id}. Complete now: ${task.complete}',
                            );
                            print('Current filter: $_selectedFilter');
                            print('Total tasks: ${taskProvider.tasks.length}');
                            print(
                              'Filtered tasks: ${_getFilteredTasks(taskProvider.tasks).length}',
                            );

                            // Jika task sekarang complete dan filter 'In Progress', auto-switch ke 'All'
                            if (task.complete &&
                                _selectedFilter == 'In Progress') {
                              setState(() {
                                _selectedFilter = 'All';
                              });
                              // Tampilkan snackbar untuk info
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Task completed! Switched to "All" filter to keep it visible.',
                                  ),
                                  duration: Duration(seconds: 3),
                                ),
                              );
                            }
                          } else {
                            // Handle error jika toggle gagal (opsional)
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to update task.'),
                              ),
                            );
                          }
                        },
                        onDelete: () async {
                          final shouldDelete = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              backgroundColor: const Color(0xFF1D1D1D),
                              title: const Text(
                                'Delete Task',
                                style: TextStyle(color: Colors.white),
                              ),
                              content: const Text(
                                'Are you sure you want to delete this task?',
                                style: TextStyle(color: Colors.grey),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text(
                                    'Delete',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          );
                          if (shouldDelete == true) {
                            taskProvider.deleteTask(task.id);
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
