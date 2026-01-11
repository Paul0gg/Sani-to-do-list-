import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SANI Assignment ASSIGNMENT',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const TodoHomePage(),
    );
  }
}

class Todo {
  final String id;
  String title;
  String description;
  bool isCompleted;
  DateTime createdAt;
  DateTime? dueDate;
  String category;

  Todo({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.createdAt,
    this.dueDate,
    this.category = '',
  });
}

class TodoHomePage extends StatefulWidget {
  const TodoHomePage({super.key});

  @override
  State<TodoHomePage> createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  List<Todo> todos = [];
  List<Todo> filteredTodos = [];
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  DateTime? _selectedDate;
  String _filterStatus = 'all'; // 'all', 'completed', 'pending'
  String _sortBy = 'date'; // 'date', 'category'

  @override
  void initState() {
    super.initState();
    // Add some sample todos
    _addSampleTodos();
    _applyFilters();
  }

  void _addSampleTodos() {
    setState(() {
      todos = [
        Todo(
          id: '1',
          title: 'Complete Flutter Assignment',
          description: 'MUSA ASSIGNMENT',
          isCompleted: false,
          createdAt: DateTime.now(),
          dueDate: DateTime.now().add(const Duration(days: 2)),
          category: 'Education',
        ),
        Todo(
          id: '2',
          title: ' Groceries',
          description: 'Milk, Eggs, Fruits',
          isCompleted: true,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          category: 'Personal',
        ),
        Todo(
          id: '3',
          title: 'Prepare for Workshop',
          description: 'Create presentation slides',
          isCompleted: false,
          createdAt: DateTime.now(),
          dueDate: DateTime.now().add(const Duration(days: 5)),
          category: 'Work',
        ),
      ];
    });
  }

  void _addTodo() {
    if (_titleController.text.trim().isEmpty) return;
    final newTodo = Todo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text,
      description: _descController.text,
      isCompleted: false,
      createdAt: DateTime.now(),
      dueDate: _selectedDate,
      category: _categoryController.text.isEmpty ? 'MUSA ASSIGNMENT' : _categoryController.text,
    );
    setState(() {
      todos.insert(0, newTodo);
      _applyFilters();
    });
    _titleController.clear();
    _descController.clear();
    _categoryController.clear();
    _selectedDate = null;
    Navigator.of(context).pop();
  }

  void _deleteTodo(String id) {
    setState(() {
      todos.removeWhere((todo) => todo.id == id);
      _applyFilters();
    });
  }

  void _toggleTodo(String id) {
    setState(() {
      final index = todos.indexWhere((todo) => todo.id == id);
      if (index != -1) {
        todos[index].isCompleted = !todos[index].isCompleted;
        _applyFilters();
      }
    });
  }

  void _applyFilters() {
    List<Todo> tempTodos = List.from(todos);
    // Apply status filter
    if (_filterStatus == 'completed') {
      tempTodos = tempTodos.where((todo) => todo.isCompleted).toList();
    } else if (_filterStatus == 'pending') {
      tempTodos = tempTodos.where((todo) => !todo.isCompleted).toList();
    }
    // Apply sorting
    if (_sortBy == 'date') {
      tempTodos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else if (_sortBy == 'category') {
      tempTodos.sort((a, b) => a.category.compareTo(b.category));
    }
    setState(() {
      filteredTodos = tempTodos;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _showAddTodoDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add New Todo'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title*',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => _selectDate(context),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Due Date (Optional)',
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedDate == null
                              ? 'Select Date'
                              : DateFormat('MMM dd, yyyy').format(_selectedDate!),
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _addTodo,
              child: const Text('Add Todo'),
            ),
          ],
        );
      },
    );
  }

  void _showFiltersDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Filters & Sorting'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Filter by Status:'),
                  Row(
                    children: [
                      Radio(
                        value: 'all',
                        groupValue: _filterStatus,
                        onChanged: (value) {
                          setState(() {
                            _filterStatus = value.toString();
                          });
                        },
                      ),
                      const Text('All'),
                      Radio(
                        value: 'completed',
                        groupValue: _filterStatus,
                        onChanged: (value) {
                          setState(() {
                            _filterStatus = value.toString();
                          });
                        },
                      ),
                      const Text('Completed'),
                      Radio(
                        value: 'pending',
                        groupValue: _filterStatus,
                        onChanged: (value) {
                          setState(() {
                            _filterStatus = value.toString();
                          });
                        },
                      ),
                      const Text('Pending'),
                    ],
                  ),
                  const Divider(),
                  const Text('Sort by:'),
                  Row(
                    children: [
                      Radio(
                        value: 'date',
                        groupValue: _sortBy,
                        onChanged: (value) {
                          setState(() {
                            _sortBy = value.toString();
                          });
                        },
                      ),
                      const Text('Date'),
                      Radio(
                        value: 'category',
                        groupValue: _sortBy,
                        onChanged: (value) {
                          setState(() {
                            _sortBy = value.toString();
                          });
                        },
                      ),
                      const Text('Category'),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    _applyFilters();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildTodoItem(Todo todo) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        leading: Checkbox(
          value: todo.isCompleted,
          onChanged: (_) => _toggleTodo(todo.id),
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            decoration: todo.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: todo.isCompleted ? Colors.grey : Colors.black,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (todo.description.isNotEmpty)
              Text(
                todo.description,
                style: TextStyle(
                  color: todo.isCompleted ? Colors.grey : Colors.black54,
                  decoration: todo.isCompleted
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  label: Text(todo.category),
                  backgroundColor: _getCategoryColor(todo.category),
                ),
                if (todo.dueDate != null)
                  Chip(
                    label: Text(
                      DateFormat('MMM dd').format(todo.dueDate!),
                    ),
                    backgroundColor: Colors.orange[100],
                  ),
              ],
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _deleteTodo(todo.id),
        ),
      ),
    );
  }

  Color? _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'work':
        return Colors.blue[100];
      case 'education':
        return Colors.green[100];
      case 'personal':
        return Colors.purple[100];
      default:
        return Colors.grey[200];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edward Todo Assignment'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFiltersDialog,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTodoDialog,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Todos',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${todos.where((todo) => !todo.isCompleted).length} pending, '
                          '${todos.where((todo) => todo.isCompleted).length} completed',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                Badge(
                  label: Text(todos.length.toString()),
                  child: const Icon(Icons.task, size: 40),
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredTodos.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.task, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No todos yet!',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    'Tap the + button to add a new todo',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
                : ListView.builder(
              itemCount: filteredTodos.length,
              itemBuilder: (context, index) {
                return _buildTodoItem(filteredTodos[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}