import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/project.dart';
import 'models/task.dart';
import 'models/time_entry.dart';
import 'providers/time_entry_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  _registerHiveAdapters();

  final timeEntryProvider = TimeEntryProvider();
  await timeEntryProvider.init();

  runApp(TimeTrackerApp(provider: timeEntryProvider));
}

void _registerHiveAdapters() {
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

/// Root widget for the Time Tracker application.
class TimeTrackerApp extends StatelessWidget {
  final TimeEntryProvider provider;

  const TimeTrackerApp({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TimeEntryProvider>.value(
      value: provider,
      child: MaterialApp(
        title: 'Time Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.tealPrimary),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
