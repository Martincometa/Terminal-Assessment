import 'package:flutter/material.dart';

// [Week 13 - Entry Point] Main function that launches the Flutter application
void main() {
  runApp(const NtcStudyPlannerApp());
}

// [Week 17 - Theming & Polish] Root widget configuring custom NTC-inspired theme (Blue & Gold)
class NtcStudyPlannerApp extends StatelessWidget {
  const NtcStudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NTC TANGLAW Study Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF003366), // NTC Navy Blue
          secondary: const Color(0xFFFFB300), // NTC Gold Accent
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF003366),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// Data model representing a single academic task
class StudyTask {
  String title;
  String subject;
  String priority;
  bool isCompleted;

  StudyTask({
    required this.title,
    required this.subject,
    required this.priority,
    this.isCompleted = false,
  });
}

// [Week 15 - State Management] Stateful screen managing the dynamic list of student tasks
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Initial sample tasks so the app starts with helpful context
  final List<StudyTask> _tasks = [
    StudyTask(
      title: 'Record Milestone 3 App Video Presentation',
      subject: 'PC16 - Mobile Dev',
      priority: 'High',
    ),
    StudyTask(
      title: 'Review Algorithms & Data Structures Notes',
      subject: 'CS Major',
      priority: 'Medium',
    ),
  ];

  String _selectedFilter = 'All';

  // [Week 15 - State Update] Adds a new task received from the AddTaskScreen
  void _addTask(StudyTask newTask) {
    setState(() {
      _tasks.add(newTask);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Task added to your study plan!'),
        backgroundColor: Color(0xFF003366),
      ),
    );
  }

  // [Week 16 - Interactivity] Toggles task completion checkbox state
  void _toggleTaskStatus(int index) {
    setState(() {
      _tasks[index].isCompleted = !_tasks[index].isCompleted;
    });
  }

  // [Week 16 & 17 - Interactivity & Confirmation] Deletes a task with confirmation dialog
  void _confirmDeleteTask(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task?'),
        content: Text('Remove "${_tasks[index].title}" from your list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                _tasks.removeAt(index);
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Task deleted.')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filter logic based on selected status chip
    final filteredTasks = _tasks.where((task) {
      if (_selectedFilter == 'Pending') return !task.isCompleted;
      if (_selectedFilter == 'Completed') return task.isCompleted;
      return true;
    }).toList();

    final completedCount = _tasks.where((t) => t.isCompleted).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TANGLAW Study Planner'),
        actions: [
          // [Week 13 - Navigation] Navigates to the About / Reflection screen
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About App & TANGLAW Value',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary progress banner card
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF003366),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Academic Progress Tracker',
                  style: TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Completed $completedCount of ${_tasks.length} tasks',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),

          // [Week 16 - Interactivity] Filter chips for All / Pending / Completed tasks
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: ['All', 'Pending', 'Completed'].map((filter) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(filter),
                  selected: _selectedFilter == filter,
                  onSelected: (_) {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  },
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),

          // [Week 16 & 17 - List Rendering & Empty State Handling]
          Expanded(
            child: filteredTasks.isEmpty
                ? const Center(
                    child: Text(
                      'No tasks found in this category.\nTap + to add a new study task!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task = filteredTasks[index];
                      final originalIndex = _tasks.indexOf(task);

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        child: ListTile(
                          leading: Checkbox(
                            value: task.isCompleted,
                            onChanged: (_) => _toggleTaskStatus(originalIndex),
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text('${task.subject} • Priority: ${task.priority}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.redAccent),
                            onPressed: () => _confirmDeleteTask(originalIndex),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      // [Week 13 - Navigation] Navigates to the Form screen to create a new task
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final createdTask = await Navigator.push<StudyTask>(
            context,
            MaterialPageRoute(builder: (_) => const AddTaskScreen()),
          );
          if (createdTask != null) {
            _addTask(createdTask);
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }
}

// [Week 14 - Forms & Input Validation] Screen for adding a validated study task
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  String _selectedPriority = 'High';

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  // Validates inputs before returning the new StudyTask object to HomeScreen
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newTask = StudyTask(
        title: _titleController.text.trim(),
        subject: _subjectController.text.trim(),
        priority: _selectedPriority,
      );
      Navigator.pop(context, newTask);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Study Task')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // [Week 14 & 17 - Validation & Error Handling] Prevents empty task titles
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  hintText: 'e.g., Finish PC16 Video Walkthrough',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a task title.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Subject input field with validation
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(
                  labelText: 'Subject / Course Code',
                  hintText: 'e.g., PC16 - Mobile Development',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the subject name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Dropdown selector for task priority level
              DropdownButtonFormField<String>(
                value: _selectedPriority,
                decoration: const InputDecoration(
                  labelText: 'Priority Level',
                  border: OutlineInputBorder(),
                ),
                items: ['High', 'Medium', 'Low']
                    .map((level) => DropdownMenuItem(
                          value: level,
                          child: Text(level),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedPriority = value);
                  }
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: _submitForm,
                icon: const Icon(Icons.save),
                label: const Text('Save Task'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF003366),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// [Week 13 - Multi-Screen Navigation] Informational screen explaining app purpose
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About & TANGLAW Value')),
      body: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'NTC TANGLAW Study Planner',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text(
              'Built for PC16 – Mobile Development with Lab (Milestone 3). '
              'This app empowers students to organize academic deadlines, '
              'prioritize coursework, and cultivate accountability and excellence.',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}