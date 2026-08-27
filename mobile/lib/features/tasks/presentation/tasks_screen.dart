import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'task_controller.dart';
import '../domain/task.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCreateTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final estController = TextEditingController(text: '60');
    TaskPriority selectedPriority = TaskPriority.MEDIUM;
    int difficulty = 3;
    DateTime selectedDeadline = DateTime.now().add(const Duration(days: 3));

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create New Task'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Task Title', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Description (Optional)', border: OutlineInputBorder()),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: estController,
                        decoration: const InputDecoration(labelText: 'Est. Minutes', border: OutlineInputBorder()),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<TaskPriority>(
                        value: selectedPriority,
                        decoration: const InputDecoration(labelText: 'Priority', border: OutlineInputBorder()),
                        items: TaskPriority.values
                            .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setDialogState(() => selectedPriority = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Difficulty: '),
                    Expanded(
                      child: Slider(
                        value: difficulty.toDouble(),
                        min: 1,
                        max: 5,
                        divisions: 4,
                        label: difficulty.toString(),
                        onChanged: (val) => setDialogState(() => difficulty = val.round()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.trim().isEmpty) return;
                final est = int.tryParse(estController.text) ?? 60;
                await ref.read(taskControllerProvider.notifier).createTask(
                      title: titleController.text.trim(),
                      description: descController.text.trim().isEmpty ? null : descController.text.trim(),
                      priority: selectedPriority,
                      difficulty: difficulty,
                      estimatedMinutes: est,
                      deadline: selectedDeadline,
                    );
                if (mounted) Navigator.pop(dialogCtx);
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAIAssistantModal(BuildContext context) {
    final promptController = TextEditingController();
    bool isProcessing = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Text('AI Natural Language Task Creator', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              const Text('Enter natural text like: "Finish graphs assignment in DSA by Friday"', style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 16),
              TextField(
                controller: promptController,
                decoration: const InputDecoration(
                  hintText: 'e.g. Prepare DBMS exam review before Thursday',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isProcessing
                      ? null
                      : () async {
                          if (promptController.text.trim().isEmpty) return;
                          setSheetState(() => isProcessing = true);
                          try {
                            final repo = ref.read(taskRepositoryProvider);
                            final parsed = await repo.parseTaskPrompt(promptController.text.trim());
                            final deadlineDays = parsed['deadline_days_from_now'] as int? ?? 3;
                            await ref.read(taskControllerProvider.notifier).createTask(
                                  title: parsed['title'] as String,
                                  description: parsed['description'] as String?,
                                  priority: TaskPriority.values.firstWhere(
                                    (e) => e.name == parsed['priority'],
                                    orElse: () => TaskPriority.MEDIUM,
                                  ),
                                  difficulty: parsed['difficulty'] as int? ?? 3,
                                  estimatedMinutes: parsed['estimated_minutes'] as int? ?? 60,
                                  deadline: DateTime.now().add(Duration(days: deadlineDays)),
                                );
                            if (mounted) Navigator.pop(sheetCtx);
                          } catch (e) {
                            setSheetState(() => isProcessing = false);
                          }
                        },
                  icon: const Icon(Icons.auto_awesome),
                  label: isProcessing
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Extract & Save Task'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(taskControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'AI Natural Language Task Parser',
            onPressed: () => _showAIAssistantModal(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateTaskDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search tasks...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (val) => ref.read(taskControllerProvider.notifier).setSearchQuery(val),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: state.filterStatus == null,
                        onSelected: (_) => ref.read(taskControllerProvider.notifier).setFilterStatus(null),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('To Do'),
                        selected: state.filterStatus == 'TODO',
                        onSelected: (_) => ref.read(taskControllerProvider.notifier).setFilterStatus('TODO'),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('In Progress'),
                        selected: state.filterStatus == 'IN_PROGRESS',
                        onSelected: (_) => ref.read(taskControllerProvider.notifier).setFilterStatus('IN_PROGRESS'),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Completed'),
                        selected: state.filterStatus == 'COMPLETED',
                        onSelected: (_) => ref.read(taskControllerProvider.notifier).setFilterStatus('COMPLETED'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Task List Body
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.tasks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.assignment_outlined, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text('No tasks found.', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey)),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: () => _showCreateTaskDialog(context),
                              icon: const Icon(Icons.add),
                              label: const Text('Create your first task'),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => ref.read(taskControllerProvider.notifier).loadTasksAndSubjects(),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: state.tasks.length,
                          itemBuilder: (context, index) {
                            final task = state.tasks[index];
                            final isCompleted = task.status == TaskStatus.COMPLETED;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: Checkbox(
                                  value: isCompleted,
                                  onChanged: (_) => ref.read(taskControllerProvider.notifier).toggleTaskStatus(task),
                                ),
                                title: Text(
                                  task.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (task.description != null) Text(task.description!, maxLines: 1, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Due: ${task.deadline.day}/${task.deadline.month} • ${task.remainingMinutes} min left',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                  onPressed: () => ref.read(taskControllerProvider.notifier).deleteTask(task.id),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
