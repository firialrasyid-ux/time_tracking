import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/time_entry.dart';
import '../providers/time_entry_provider.dart';
import '../theme/app_colors.dart';
import 'add_time_entry_screen.dart';
import 'project_task_management_screen.dart';

/// Main dashboard displaying all time entries and entries grouped by project.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _formatHours(double hours) {
    return hours == hours.roundToDouble()
        ? hours.toInt().toString()
        : hours.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TimeEntryProvider>();
    final entries = provider.entries;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.tealPrimary,
          iconTheme: const IconThemeData(color: Colors.black87),
          centerTitle: true,
          title: const Text(
            'Time Tracking',
            style: TextStyle(color: Colors.white),
          ),
          bottom: const TabBar(
            indicatorColor: AppColors.amberAccent,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.black87,
            tabs: [
              Tab(text: 'All Entries'),
              Tab(text: 'Grouped by Projects'),
            ],
          ),
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const DrawerHeader(
                decoration: BoxDecoration(color: AppColors.tealPrimary),
                child: Center(
                  child: Text(
                    'Menu',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                    ),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.folder, color: Colors.black87),
                title: const Text('Projects'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const ProjectTaskManagementScreen(
                        mode: ManagementMode.projects,
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.assignment, color: Colors.black87),
                title: const Text('Tasks'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const ProjectTaskManagementScreen(
                        mode: ManagementMode.tasks,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildAllEntriesTab(provider, entries),
            _buildGroupedByProjectsTab(provider, entries),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.amberAccent,
          foregroundColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const AddTimeEntryScreen(),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildAllEntriesTab(
    TimeEntryProvider provider,
    List<TimeEntry> entries,
  ) {
    if (entries.isEmpty) {
      return const _EmptyEntriesView();
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final projectName = provider.getProjectName(entry.projectId);
        final taskName = provider.getTaskName(entry.taskId);
        final formattedDate = DateFormat('MMM d, yyyy').format(entry.date);

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(
              '$projectName - $taskName',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.tealPrimary,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Total Time: ${_formatHours(entry.totalTime)} hours'),
                Text('Date: $formattedDate'),
                if (entry.notes.isNotEmpty) Text('Note: ${entry.notes}'),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: AppColors.deleteRed),
              onPressed: () => provider.deleteTimeEntry(entry.id),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGroupedByProjectsTab(
    TimeEntryProvider provider,
    List<TimeEntry> entries,
  ) {
    if (entries.isEmpty) {
      return const _EmptyEntriesView();
    }

    final grouped = provider.entriesGroupedByProject;
    final projectIds = grouped.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: projectIds.length,
      itemBuilder: (context, index) {
        final projectId = projectIds[index];
        final projectEntries = grouped[projectId]!;
        final projectName = provider.getProjectName(projectId);
        final totalHours = projectEntries.fold<double>(
          0,
          (sum, entry) => sum + entry.totalTime,
        );

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        projectName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.tealPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '${_formatHours(totalHours)} hrs',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const Divider(),
                ...projectEntries.map((entry) {
                  final taskName = provider.getTaskName(entry.taskId);
                  final formattedDate = DateFormat('MMM d, yyyy').format(
                    entry.date,
                  );
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '- $taskName: ${_formatHours(entry.totalTime)} hours ($formattedDate)'
                            '${entry.notes.isNotEmpty ? ' - ${entry.notes}' : ''}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: AppColors.deleteRed,
                            size: 20,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => provider.deleteTimeEntry(entry.id),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyEntriesView extends StatelessWidget {
  const _EmptyEntriesView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.hourglass_empty,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No time entries yet!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to add your first entry.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

