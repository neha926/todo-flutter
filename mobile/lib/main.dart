
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/api_service.dart';
import 'providers/todo_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TodoProvider(),
      child: const TodoApp(),
    ),
  );
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Todo App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const AuthScreen(),
    );
  }
}

// AUTH SCREEN

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLogin = true;
  bool loading = false;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> submit() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        (!isLogin && nameController.text.trim().isEmpty)) {
      showMessage('Please fill all required fields');
      return;
    }

    setState(() => loading = true);

    try {
      if (isLogin) {
        await ApiService.login(
          emailController.text.trim(),
          passwordController.text,
        );
      } else {
        await ApiService.register(
          nameController.text.trim(),
          emailController.text.trim(),
          passwordController.text,
        );

        await ApiService.login(
          emailController.text.trim(),
          passwordController.text,
        );
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const TodoHome()),
      );
    } catch (e) {
      showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Todo App'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.task_alt, size: 75, color: Colors.blue),
              const SizedBox(height: 20),
              Text(
                isLogin ? 'Login' : 'Create Account',
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              if (!isLogin) ...[
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
              ],
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : submit,
                  child: loading
                      ? const CircularProgressIndicator()
                      : Text(isLogin ? 'Login' : 'Register'),
                ),
              ),
              TextButton(
                onPressed: loading
                    ? null
                    : () => setState(() => isLogin = !isLogin),
                child: Text(
                  isLogin
                      ? 'Create a new account'
                      : 'Already have an account? Login',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// TODO SCREEN

class TodoHome extends StatefulWidget {
  const TodoHome({super.key});

  @override
  State<TodoHome> createState() => _TodoHomeState();
}

class _TodoHomeState extends State<TodoHome> {
  final controller = TextEditingController();
  final searchController = TextEditingController();

  String selectedStatus = 'Pending';
  String selectedPriority = 'Medium';
  String filterStatus = 'All';
  String searchText = '';

  String? editId;
  DateTime? selectedDueDate;
  bool saving = false;

  String toApiStatus(String status) {
    return {
      'Pending': 'pending',
      'In Progress': 'in-progress',
      'Done': 'done',
    }[status]!;
  }

  String fromApiStatus(String status) {
    return {
      'pending': 'Pending',
      'in-progress': 'In Progress',
      'done': 'Done',
    }[status] ?? 'Pending';
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Not selected';
    return '${date.day}/${date.month}/${date.year}';
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> pickDueDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() => selectedDueDate = pickedDate);
    }
  }

  void resetForm() {
    controller.clear();
    setState(() {
      editId = null;
      selectedStatus = 'Pending';
      selectedPriority = 'Medium';
      selectedDueDate = null;
    });
  }

  Future<void> addTodo() async {
    final title = controller.text.trim();

    if (title.isEmpty) {
      showMessage('Please enter task title');
      return;
    }

    setState(() => saving = true);

    final data = {
      'title': title,
      'description': '',
      'status': toApiStatus(selectedStatus),
      'priority': selectedPriority.toLowerCase(),
      'dueDate': selectedDueDate?.toIso8601String(),
    };

    try {
      final provider = context.read<TodoProvider>();

      if (editId == null) {
        await provider.addTodo(data);
        showMessage('Task added successfully');
      } else {
        await provider.updateTodo(editId!, data);
        showMessage('Task updated successfully');
      }

      resetForm();
    } catch (e) {
      showMessage(e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void editTodo(Map<String, dynamic> todo) {
    setState(() {
      controller.text = todo['title'] ?? '';
      selectedStatus = fromApiStatus(todo['status'] ?? 'pending');
      selectedPriority =
          todo['priority'].toString().capitalize();
      selectedDueDate = todo['dueDate'] == null
          ? null
          : DateTime.parse(todo['dueDate'].toString());
      editId = todo['_id'];
    });
  }

  Future<void> deleteTodo(String id) async {
    try {
      await context.read<TodoProvider>().deleteTodo(id);
      showMessage('Task deleted successfully');
    } catch (e) {
      showMessage(e.toString());
    }
  }

  Future<void> toggleTodo(
    Map<String, dynamic> todo,
    bool? value,
  ) async {
    try {
      await context.read<TodoProvider>().updateTodo(
        todo['_id'],
        {'status': value == true ? 'done' : 'pending'},
      );
    } catch (e) {
      showMessage(e.toString());
    }
  }

  Future<void> logout() async {
    await ApiService.logout();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TodoProvider>().loadTodos();
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TodoProvider>(
      builder: (context, provider, child) {
        final todos = provider.todos;

        final filteredTodos = todos.where((todo) {
          final status = fromApiStatus(todo['status'] ?? 'pending');

          final matchesStatus =
              filterStatus == 'All' || status == filterStatus;

          final matchesSearch = todo['title']
              .toString()
              .toLowerCase()
              .contains(searchText.toLowerCase());

          return matchesStatus && matchesSearch;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Todo App'),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                onPressed: logout,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    labelText: 'Enter Task',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Pending', 'In Progress', 'Done']
                      .map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedStatus = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedPriority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Low', 'Medium', 'High']
                      .map((priority) => DropdownMenuItem(
                            value: priority,
                            child: Text(priority),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedPriority = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: pickDueDate,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    selectedDueDate == null
                        ? 'Select Due Date'
                        : 'Due Date: ${formatDate(selectedDueDate)}',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saving ? null : addTodo,
                    child: saving
                        ? const CircularProgressIndicator()
                        : Text(editId == null ? 'Add Task' : 'Update Task'),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    labelText: 'Search Task',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();
                        setState(() => searchText = '');
                      },
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() => searchText = value);
                  },
                ),
                const SizedBox(height: 15),
                const Text(
                  'Filter Tasks',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Pending', 'In Progress', 'Done']
                        .map((status) => Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(status),
                                selected: filterStatus == status,
                                onSelected: (_) {
                                  setState(() => filterStatus = status);
                                },
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: provider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : provider.errorMessage.isNotEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(provider.errorMessage),
                                  ElevatedButton(
                                    onPressed: provider.loadTodos,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            )
                          : filteredTodos.isEmpty
                              ? RefreshIndicator(
                                  onRefresh: provider.loadTodos,
                                  child: ListView(
                                    children: const [
                                      SizedBox(height: 100),
                                      Center(child: Text('No tasks found')),
                                    ],
                                  ),
                                )
                              : RefreshIndicator(
                                  onRefresh: provider.loadTodos,
                                  child: ListView.builder(
                                    itemCount: filteredTodos.length,
                                    itemBuilder: (context, index) {
                                      final todo = filteredTodos[index];
                                      final status = fromApiStatus(
                                        todo['status'] ?? 'pending',
                                      );
                                      final priority = todo['priority']
                                          .toString()
                                          .capitalize();
                                      final dueDate = todo['dueDate'] == null
                                          ? null
                                          : DateTime.parse(
                                              todo['dueDate'].toString(),
                                            );
                                      final done = status == 'Done';

                                      return Card(
                                        child: ListTile(
                                          leading: Checkbox(
                                            value: done,
                                            onChanged: (value) {
                                              toggleTodo(todo, value);
                                            },
                                          ),
                                          title: Text(
                                            todo['title'] ?? '',
                                            style: TextStyle(
                                              decoration: done
                                                  ? TextDecoration.lineThrough
                                                  : TextDecoration.none,
                                            ),
                                          ),
                                          subtitle: Text(
                                            'Status: $status\n'
                                            'Priority: $priority\n'
                                            'Due Date: ${formatDate(dueDate)}',
                                          ),
                                          isThreeLine: true,
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                icon: const Icon(
                                                  Icons.edit,
                                                  color: Colors.blue,
                                                ),
                                                onPressed: () => editTodo(todo),
                                              ),
                                              IconButton(
                                                icon: const Icon(
                                                  Icons.delete,
                                                  color: Colors.red,
                                                ),
                                                onPressed: () {
                                                  deleteTodo(todo['_id']);
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

extension CapitalizeText on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
