import 'package:hive/hive.dart';

/// Represents a logged time entry associated with a project and task.
class TimeEntry {
  final String id;
  final String projectId;
  final String taskId;
  final double totalTime;
  final DateTime date;
  final String notes;

  const TimeEntry({
    required this.id,
    required this.projectId,
    required this.taskId,
    required this.totalTime,
    required this.date,
    required this.notes,
  });

  factory TimeEntry.fromMap(Map<dynamic, dynamic> map) {
    return TimeEntry(
      id: map['id'] as String,
      projectId: map['projectId'] as String,
      taskId: map['taskId'] as String,
      totalTime: (map['totalTime'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      notes: map['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'projectId': projectId,
      'taskId': taskId,
      'totalTime': totalTime,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }
}

/// Manual Hive [TypeAdapter] for [TimeEntry] to avoid code-generation overhead.
class TimeEntryAdapter extends TypeAdapter<TimeEntry> {
  @override
  final int typeId = 2;

  @override
  TimeEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TimeEntry(
      id: fields[0] as String,
      projectId: fields[1] as String,
      taskId: fields[2] as String,
      totalTime: (fields[3] as num).toDouble(),
      date: DateTime.fromMillisecondsSinceEpoch(fields[4] as int),
      notes: fields[5] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, TimeEntry obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.projectId)
      ..writeByte(2)
      ..write(obj.taskId)
      ..writeByte(3)
      ..write(obj.totalTime)
      ..writeByte(4)
      ..write(obj.date.millisecondsSinceEpoch)
      ..writeByte(5)
      ..write(obj.notes);
  }
}

