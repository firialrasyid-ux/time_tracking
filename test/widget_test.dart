import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:tugas_5_pm/main.dart';
import 'package:tugas_5_pm/models/project.dart';
import 'package:tugas_5_pm/models/task.dart';
import 'package:tugas_5_pm/models/time_entry.dart';
import 'package:tugas_5_pm/providers/time_entry_provider.dart';

void _registerAdapters() {
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(ProjectAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(TaskAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(TimeEntryAdapter());
  }
}

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('time_tracker_test_');
    Hive.init(tempDir.path);
    _registerAdapters();
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('TimeEntryProvider persists entries, projects, and tasks in Hive', () async {
    final provider = TimeEntryProvider();
    await provider.init();

    // Default projects and tasks are seeded on first launch
    expect(provider.projects.map((p) => p.name), [
      'Project Alpha',
      'Project Beta',
      'Project Gamma',
    ]);
    expect(provider.tasks.map((t) => t.name), ['Task A', 'Task B', 'Task C']);
    expect(provider.entries, isEmpty);

    await provider.addProject('Project 123');
    await provider.addTask('Task 1');
    await provider.addTimeEntry(
      TimeEntry(
        id: 'entry_1',
        projectId: 'proj_gamma',
        taskId: 'task_a',
        totalTime: 2.5,
        date: DateTime(2024, 11, 23),
        notes: 'new work',
      ),
    );

    expect(provider.entriesGroupedByProject['proj_gamma']?.length, 1);

    // Simulate closing and reopening the app
    await Hive.close();
    Hive.init(tempDir.path);
    _registerAdapters();

    final restartedProvider = TimeEntryProvider();
    await restartedProvider.init();

    expect(restartedProvider.projects.any((p) => p.name == 'Project 123'), isTrue);
    expect(restartedProvider.tasks.any((t) => t.name == 'Task 1'), isTrue);
    expect(restartedProvider.entries.length, 1);
    expect(restartedProvider.entries.first.notes, 'new work');
    expect(restartedProvider.entries.first.totalTime, 2.5);

    await restartedProvider.deleteTimeEntry('entry_1');
    expect(restartedProvider.entries, isEmpty);
  });

  testWidgets(
    'UI renders empty state, adds & groups time entries, and manages projects/tasks',
    (WidgetTester tester) async {
      final entriesBox = await Hive.openBox<TimeEntry>(
        'widget_entries',
        bytes: Uint8List(0),
      );
      final projectsBox = await Hive.openBox<Project>(
        'widget_projects',
        bytes: Uint8List(0),
      );
      final tasksBox = await Hive.openBox<Task>(
        'widget_tasks',
        bytes: Uint8List(0),
      );
      final settingsBox = await Hive.openBox<dynamic>(
        'widget_settings',
        bytes: Uint8List(0),
      );

      final provider = TimeEntryProvider();
      await provider.init(
        entriesBox: entriesBox,
        projectsBox: projectsBox,
        tasksBox: tasksBox,
        settingsBox: settingsBox,
      );

      await tester.pumpWidget(TimeTrackerApp(provider: provider));
      await tester.pumpAndSettle();

      // Empty state on HomeScreen matches UI design
      expect(find.text('Time Tracking'), findsOneWidget);
      expect(find.text('All Entries'), findsOneWidget);
      expect(find.text('Grouped by Projects'), findsOneWidget);
      expect(find.text('No time entries yet!'), findsOneWidget);
      expect(
        find.text('Tap the + button to add your first entry.'),
        findsOneWidget,
      );

      // Navigate to AddTimeEntryScreen via FAB
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      expect(find.text('Add Time Entry'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), '2.5');
      await tester.enterText(find.byType(TextFormField).at(1), 'new work');
      await tester.tap(find.text('Save Time Entry'));
      await tester.pumpAndSettle();

      // Entry appears in All Entries
      expect(find.text('No time entries yet!'), findsNothing);
      expect(find.text('Project Alpha - Task A'), findsOneWidget);
      expect(find.text('Total Time: 2.5 hours'), findsOneWidget);
      expect(find.text('Note: new work'), findsOneWidget);

      // Switch to Grouped by Projects tab
      await tester.tap(find.text('Grouped by Projects'));
      await tester.pumpAndSettle();
      expect(find.text('Project Alpha'), findsOneWidget);
      expect(find.text('2.5 hrs'), findsOneWidget);

      // Delete entry from All Entries
      await tester.tap(find.text('All Entries'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete).first);
      await tester.pumpAndSettle();
      expect(find.text('No time entries yet!'), findsOneWidget);

      // Open Drawer -> Manage Projects -> Add Project
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      expect(find.text('Menu'), findsOneWidget);
      await tester.tap(find.text('Projects'));
      await tester.pumpAndSettle();
      expect(find.text('Manage Projects'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      expect(find.text('Add Project'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Project 123');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Project 123'), findsOneWidget);

      // Back -> Open Drawer -> Manage Tasks -> Add Task
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tasks'));
      await tester.pumpAndSettle();
      expect(find.text('Manage Tasks'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      expect(find.text('Add Task'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Task 1');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Task 1'), findsOneWidget);
    },
  );
}
