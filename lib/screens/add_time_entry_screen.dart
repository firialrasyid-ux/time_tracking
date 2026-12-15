import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/time_entry.dart';
import '../providers/time_entry_provider.dart';
import '../theme/app_colors.dart';

/// Screen for creating and persisting a new [TimeEntry].
class AddTimeEntryScreen extends StatefulWidget {
  const AddTimeEntryScreen({super.key});

  @override
  State<AddTimeEntryScreen> createState() => _AddTimeEntryScreenState();
}

class _AddTimeEntryScreenState extends State<AddTimeEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _totalTimeController = TextEditingController();
  final _noteController = TextEditingController();

  String? _selectedProjectId;
  String? _selectedTaskId;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _totalTimeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveTimeEntry() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_selectedProjectId == null || _selectedTaskId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please ensure at least one project and task exist.'),
        ),
      );
      return;
    }

    final totalTime = double.parse(_totalTimeController.text.trim());
    final entry = TimeEntry(
      id: 'entry_${DateTime.now().microsecondsSinceEpoch}',
      projectId: _selectedProjectId!,
      taskId: _selectedTaskId!,
      totalTime: totalTime,
      date: _selectedDate,
      notes: _noteController.text.trim(),
    );

    await context.read<TimeEntryProvider>().addTimeEntry(entry);
    if (mounted) {
      Navigator.pop(context);
    }
  }

  InputDecoration _fieldDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: AppColors.actionBlue, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TimeEntryProvider>();
    final projects = provider.projects;
    final tasks = provider.tasks;

    if (projects.isNotEmpty &&
        (_selectedProjectId == null ||
            !projects.any((p) => p.id == _selectedProjectId))) {
      _selectedProjectId = projects.first.id;
    } else if (projects.isEmpty) {
      _selectedProjectId = null;
    }

    if (tasks.isNotEmpty &&
        (_selectedTaskId == null ||
            !tasks.any((t) => t.id == _selectedTaskId))) {
      _selectedTaskId = tasks.first.id;
    } else if (tasks.isEmpty) {
      _selectedTaskId = null;
    }

    final formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.tealPrimary,
        iconTheme: const IconThemeData(color: Colors.black87),
        centerTitle: true,
        title: const Text(
          'Add Time Entry',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Project',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
              DropdownButtonFormField<String>(
                initialValue: _selectedProjectId,
                isExpanded: true,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 6),
                ),
                hint: const Text('No projects available'),
                items: projects
                    .map(
                      (project) => DropdownMenuItem<String>(
                        value: project.id,
                        child: Text(project.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedProjectId = value;
                  });
                },
                validator: (value) =>
                    value == null ? 'Please select a project' : null,
              ),
              const SizedBox(height: 16),
              Text(
                'Task',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
              DropdownButtonFormField<String>(
                initialValue: _selectedTaskId,
                isExpanded: true,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 6),
                ),
                hint: const Text('No tasks available'),
                items: tasks
                    .map(
                      (task) => DropdownMenuItem<String>(
                        value: task.id,
                        child: Text(task.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedTaskId = value;
                  });
                },
                validator: (value) =>
                    value == null ? 'Please select a task' : null,
              ),
              const SizedBox(height: 16),
              Text(
                'Date: $formattedDate',
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
              const SizedBox(height: 6),
              OutlinedButton(
                onPressed: _pickDate,
                style: OutlinedButton.styleFrom(
                  shape: const StadiumBorder(),
                  side: BorderSide(color: Colors.grey.shade300),
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                child: const Text(
                  'Select Date',
                  style: TextStyle(color: AppColors.actionBlue),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Total Time (in hours)',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
              TextFormField(
                controller: _totalTimeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _fieldDecoration(hintText: 'e.g. 1.5'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter total time';
                  }
                  final parsed = double.tryParse(value.trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Please enter a valid number greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              Text(
                'Note',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
              TextFormField(
                controller: _noteController,
                decoration: _fieldDecoration(hintText: 'Enter work notes'),
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: _saveTimeEntry,
                style: OutlinedButton.styleFrom(
                  shape: const StadiumBorder(),
                  side: BorderSide(color: Colors.grey.shade300),
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 10,
                  ),
                ),
                child: const Text(
                  'Save Time Entry',
                  style: TextStyle(color: AppColors.actionBlue),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

