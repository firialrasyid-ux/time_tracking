import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/time_entry_provider.dart';
import '../theme/app_colors.dart';

/// Determines whether [ProjectTaskManagementScreen] manages projects or tasks.
enum ManagementMode { projects, tasks }

/// Screen for listing, adding, and deleting projects or tasks.
class ProjectTaskManagementScreen extends StatelessWidget {
  final ManagementMode mode;

  const ProjectTaskManagementScreen({
    super.key,
    required this.mode,
  });

  bool get _isProjects => mode == ManagementMode.projects;

  Future<void> _showAddDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _AddItemDialog(isProjects: _isProjects),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TimeEntryProvider>();
    final items = _isProjects
        ? provider.projects.map((p) => (id: p.id, name: p.name)).toList()
        : provider.tasks.map((t) => (id: t.id, name: t.name)).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.deepPurple,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        title: Text(
          _isProjects ? 'Manage Projects' : 'Manage Tasks',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: items.isEmpty
          ? Center(
              child: Text(
                _isProjects
                    ? 'No projects yet. Tap + to add one.'
                    : 'No tasks yet. Tap + to add one.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 2,
                  ),
                  title: Text(
                    item.name,
                    style: const TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: AppColors.deleteRed,
                    ),
                    onPressed: () {
                      if (_isProjects) {
                        provider.deleteProject(item.id);
                      } else {
                        provider.deleteTask(item.id);
                      }
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.amberAccent,
        foregroundColor: Colors.white,
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _AddItemDialog extends StatefulWidget {
  final bool isProjects;

  const _AddItemDialog({required this.isProjects});

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;

    final provider = context.read<TimeEntryProvider>();
    if (widget.isProjects) {
      await provider.addProject(name);
    } else {
      await provider.addTask(name);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isProjects ? 'Add Project' : 'Add Task';
    final label = widget.isProjects ? 'Project Name' : 'Task Name';

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      title: Text(title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AppColors.actionBlue),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.actionBlue),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.actionBlue, width: 2),
          ),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.actionBlue),
          ),
        ),
        TextButton(
          onPressed: _submit,
          child: const Text(
            'Add',
            style: TextStyle(color: AppColors.actionBlue),
          ),
        ),
      ],
    );
  }
}
