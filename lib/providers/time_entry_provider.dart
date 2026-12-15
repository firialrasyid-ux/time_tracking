import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';

/// Manages time entries, projects, and tasks with Hive local persistence.
class TimeEntryProvider with ChangeNotifier {
  static const String entriesBoxName = 'time_entries';
  static const String projectsBoxName = 'projects';
  static const String tasksBoxName = 'tasks';
  static const String settingsBoxName = 'app_settings';
  static const String _seededKey = 'has_seeded_defaults';

  Box<TimeEntry>? _entriesBox;
  Box<Project>? _projectsBox;
  Box<Task>? _tasksBox;
  Box<dynamic>? _settingsBox;

  List<TimeEntry> _entries = [];
  List<Project> _projects = [];
  List<Task> _tasks = [];

  List<TimeEntry> get entries => List.unmodifiable(_entries);
  List<Project> get projects => List.unmodifiable(_projects);
  List<Task> get tasks => List.unmodifiable(_tasks);

  /// Groups all time entries by their [TimeEntry.projectId] using `collection`.
  Map<String, List<TimeEntry>> get entriesGroupedByProject =>
      groupBy(_entries, (TimeEntry entry) => entry.projectId);

  /// Opens Hive boxes, seeds default projects/tasks on first run, and loads state.
  Future<void> init({
    Box<TimeEntry>? entriesBox,
    Box<Project>? projectsBox,
    Box<Task>? tasksBox,
    Box<dynamic>? settingsBox,
  }) async {
    _entriesBox = entriesBox ?? await Hive.openBox<TimeEntry>(entriesBoxName);
    _projectsBox = projectsBox ?? await Hive.openBox<Project>(projectsBoxName);
    _tasksBox = tasksBox ?? await Hive.openBox<Task>(tasksBoxName);
    _settingsBox = settingsBox ?? await Hive.openBox<dynamic>(settingsBoxName);

    final hasSeeded = _settingsBox!.get(_seededKey, defaultValue: false) == true;
    if (!hasSeeded && _projectsBox!.isEmpty && _tasksBox!.isEmpty) {
      await _seedDefaults();
      await _settingsBox!.put(_seededKey, true);
    }

    _syncFromBoxes();
  }

  Future<void> _seedDefaults() async {
    const defaultProjects = [
      Project(id: 'proj_alpha', name: 'Project Alpha'),
      Project(id: 'proj_beta', name: 'Project Beta'),
      Project(id: 'proj_gamma', name: 'Project Gamma'),
    ];
    const defaultTasks = [
      Task(id: 'task_a', name: 'Task A'),
      Task(id: 'task_b', name: 'Task B'),
      Task(id: 'task_c', name: 'Task C'),
    ];

    for (final project in defaultProjects) {
      await _projectsBox!.put(project.id, project);
    }
    for (final task in defaultTasks) {
      await _tasksBox!.put(task.id, task);
    }
  }

  void _syncFromBoxes() {
    _entries = _entriesBox!.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    _projects = _projectsBox!.values.toList();
    _tasks = _tasksBox!.values.toList();
    notifyListeners();
  }

  /// Returns the project name for [projectId], or a fallback if deleted.
  String getProjectName(String projectId) {
    final match = _projects.firstWhereOrNull((p) => p.id == projectId);
    return match?.name ?? 'Unknown Project';
  }

  /// Returns the task name for [taskId], or a fallback if deleted.
  String getTaskName(String taskId) {
    final match = _tasks.firstWhereOrNull((t) => t.id == taskId);
    return match?.name ?? 'Unknown Task';
  }

  /// Adds a new [TimeEntry] and persists it in Hive.
  Future<void> addTimeEntry(TimeEntry entry) async {
    await _entriesBox!.put(entry.id, entry);
    _syncFromBoxes();
  }

  /// Deletes the [TimeEntry] matching [id] from Hive.
  Future<void> deleteTimeEntry(String id) async {
    await _entriesBox!.delete(id);
    _syncFromBoxes();
  }

  /// Adds a new [Project] and persists it in Hive.
  Future<void> addProject(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final project = Project(
      id: 'proj_${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
    );
    await _projectsBox!.put(project.id, project);
    _syncFromBoxes();
  }

  /// Deletes the [Project] matching [id] from Hive.
  Future<void> deleteProject(String id) async {
    await _projectsBox!.delete(id);
    _syncFromBoxes();
  }

  /// Adds a new [Task] and persists it in Hive.
  Future<void> addTask(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final task = Task(
      id: 'task_${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
    );
    await _tasksBox!.put(task.id, task);
    _syncFromBoxes();
  }

  /// Deletes the [Task] matching [id] from Hive.
  Future<void> deleteTask(String id) async {
    await _tasksBox!.delete(id);
    _syncFromBoxes();
  }
}

