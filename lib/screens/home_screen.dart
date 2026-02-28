import 'package:flutter/material.dart';
import '../models/todo_model.dart';
import '../widgets/todo_tile.dart';
import 'add_todo_screen.dart';

/// Filter options for viewing todos.
enum TodoFilter { all, active, completed }

/// Main screen showing the todo list with filter tabs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final List<Todo> _todos = [];
  TodoFilter _currentFilter = TodoFilter.all;
  late AnimationController _fabController;
  late Animation<double> _fabAnimation;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fabAnimation = CurvedAnimation(
      parent: _fabController,
      curve: Curves.elasticOut,
    );
    // Animate FAB entrance after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fabController.forward();
    });
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  List<Todo> get _filteredTodos {
    switch (_currentFilter) {
      case TodoFilter.active:
        return _todos.where((t) => !t.isCompleted).toList();
      case TodoFilter.completed:
        return _todos.where((t) => t.isCompleted).toList();
      case TodoFilter.all:
        return _todos;
    }
  }

  int get _completedCount => _todos.where((t) => t.isCompleted).length;

  void _addTodo(String title, String description, Priority priority) {
    setState(() {
      _todos.insert(
        0,
        Todo(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title,
          description: description,
          priority: priority,
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  void _editTodo(
    Todo todo,
    String title,
    String description,
    Priority priority,
  ) {
    setState(() {
      todo.title = title;
      todo.description = description;
      todo.priority = priority;
    });
  }

  void _toggleTodo(Todo todo) {
    setState(() {
      todo.toggleCompleted();
    });
  }

  void _deleteTodo(Todo todo) {
    final index = _todos.indexOf(todo);
    setState(() {
      _todos.remove(todo);
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${todo.title}" deleted',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2A2A4A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: const Color(0xFF7C3AED),
          onPressed: () {
            setState(() {
              _todos.insert(index.clamp(0, _todos.length), todo);
            });
          },
        ),
      ),
    );
  }

  void _showAddSheet({Todo? existingTodo}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTodoSheet(
        existingTodo: existingTodo,
        onSave: (title, description, priority) {
          if (existingTodo != null) {
            _editTodo(existingTodo, title, description, priority);
          } else {
            _addTodo(title, description, priority);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredTodos;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFF7C3AED), Color(0xFF3B82F6)],
                            ).createShader(bounds),
                            child: const Text(
                              'My Tasks',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _todos.isEmpty
                                ? 'No tasks yet'
                                : '$_completedCount of ${_todos.length} completed',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withValues(alpha: 0.4),
                            ),
                          ),
                        ],
                      ),
                      // Progress ring
                      if (_todos.isNotEmpty)
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: _completedCount / _todos.length,
                                strokeWidth: 3,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.08,
                                ),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF7C3AED),
                                ),
                              ),
                              Text(
                                '${((_completedCount / _todos.length) * 100).round()}%',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Filter chips
                  Row(
                    children: TodoFilter.values.map((filter) {
                      final isActive = filter == _currentFilter;
                      final label =
                          filter.name[0].toUpperCase() +
                          filter.name.substring(1);
                      final count = switch (filter) {
                        TodoFilter.all => _todos.length,
                        TodoFilter.active =>
                          _todos.where((t) => !t.isCompleted).length,
                        TodoFilter.completed => _completedCount,
                      };
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _currentFilter = filter),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: isActive
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0xFF7C3AED),
                                        Color(0xFF3B82F6),
                                      ],
                                    )
                                  : null,
                              color: isActive
                                  ? null
                                  : Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isActive
                                    ? Colors.transparent
                                    : Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Text(
                              '$label ($count)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isActive
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Todo list
            Expanded(
              child: filtered.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final todo = filtered[index];
                        return TodoTile(
                          todo: todo,
                          onToggle: () => _toggleTodo(todo),
                          onDelete: () => _deleteTodo(todo),
                          onTap: () => _showAddSheet(existingTodo: todo),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabAnimation,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C3AED).withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: FloatingActionButton(
            onPressed: () => _showAddSheet(),
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF3B82F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 30,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    String message;
    IconData icon;

    switch (_currentFilter) {
      case TodoFilter.all:
        message = 'No tasks yet.\nTap + to create one!';
        icon = Icons.task_alt_rounded;
      case TodoFilter.active:
        message = 'No active tasks.\nAll caught up! 🎉';
        icon = Icons.check_circle_outline_rounded;
      case TodoFilter.completed:
        message = 'No completed tasks yet.\nKeep going! 💪';
        icon = Icons.pending_actions_rounded;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.04),
            ),
            child: Icon(
              icon,
              size: 40,
              color: Colors.white.withValues(alpha: 0.15),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.3),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
