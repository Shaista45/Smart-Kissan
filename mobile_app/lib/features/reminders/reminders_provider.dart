import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/api_service.dart';

class ReminderTask {
  final String id;
  final String title;
  final String subtitle;
  final String time;
  final String dayGroup;
  final String taskType;
  bool isCompleted;

  ReminderTask({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.dayGroup,
    this.taskType = 'General',
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'time': time,
    'dayGroup': dayGroup,
    'taskType': taskType,
    'isCompleted': isCompleted,
  };

  factory ReminderTask.fromJson(Map<String, dynamic> json) => ReminderTask(
    id: (json['id'] ?? '').toString(),
    title: (json['title'] ?? 'Scheduled Task').toString(),
    subtitle: (json['subtitle'] ?? '').toString(),
    time: (json['time'] ?? '08:30 AM').toString(),
    dayGroup: (json['dayGroup'] ?? json['day_group'] ?? 'TODAY').toString(),
    taskType: (json['taskType'] ?? json['task_type'] ?? 'General').toString(),
    isCompleted:
        (json['isCompleted'] as bool?) ??
        (json['is_completed'] as bool?) ??
        false,
  );
}

class RemindersProvider extends ChangeNotifier {
  static const String _storageKey = 'reminders_v1';

  final ApiService _apiService;

  RemindersProvider({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  static List<ReminderTask> _buildDefaults() => [
    ReminderTask(
      id: 'rem_1',
      title: 'Apply Mancozeb Fungicide',
      subtitle: 'Spray 2g/L across Maize Field A-2',
      time: '08:30 AM',
      dayGroup: 'TODAY',
      taskType: 'Fertilizer',
      isCompleted: true,
    ),
    ReminderTask(
      id: 'rem_2',
      title: 'Inspect Sorghum Irrigation',
      subtitle: 'Check moisture levels in East Patch',
      time: '04:00 PM',
      dayGroup: 'TODAY',
      taskType: 'Irrigation',
    ),
    ReminderTask(
      id: 'rem_3',
      title: 'Scout Lower Leaf Lesions',
      subtitle: 'Re-check Section B for blight spread',
      time: '07:00 AM',
      dayGroup: 'TOMORROW',
      taskType: 'Pest Scouting',
    ),
  ];

  final List<ReminderTask> _tasks = _buildDefaults();

  List<ReminderTask> get tasks => List.unmodifiable(_tasks);

  List<ReminderTask> get todayTasks =>
      _tasks.where((t) => t.dayGroup == 'TODAY').toList();

  List<ReminderTask> get tomorrowTasks =>
      _tasks.where((t) => t.dayGroup != 'TODAY').toList();

  Future<void> loadReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _tasks
        ..clear()
        ..addAll(
          decoded.map(
            (item) => ReminderTask.fromJson(item as Map<String, dynamic>),
          ),
        );
      notifyListeners();
    }

    final userId = await _apiService.getSavedUserId();
    final isAuthed = await _apiService.hasAuthenticatedSession();
    if (isAuthed && userId != null) {
      final remote = await _apiService.fetchReminders(userId: userId);
      if (remote != null && remote.isNotEmpty) {
        _tasks
          ..clear()
          ..addAll(remote.map(ReminderTask.fromJson));
        notifyListeners();
        await _persist();
      }
    }
  }

  Future<void> toggleReminder(String id, bool completed) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    _tasks[idx].isCompleted = completed;
    notifyListeners();
    await _persist();

    if (await _apiService.hasAuthenticatedSession() &&
        !id.startsWith('rem_')) {
      await _apiService.toggleReminder(
        reminderId: id,
        isCompleted: completed,
      );
    }
  }

  Future<void> addReminder({
    required String title,
    required String subtitle,
    required String time,
    required String dayGroup,
    required String taskType,
  }) async {
    final normalizedGroup = dayGroup == 'TODAY' ? 'TODAY' : 'TOMORROW';
    final resolvedTitle = title.trim().isEmpty
        ? '$taskType Task'
        : title.trim();
    final resolvedSubtitle = subtitle.trim().isEmpty
        ? '$taskType scheduled reminder'
        : subtitle.trim();

    final task = ReminderTask(
      id: 'rem_${DateTime.now().microsecondsSinceEpoch}',
      title: resolvedTitle,
      subtitle: resolvedSubtitle,
      time: time,
      dayGroup: normalizedGroup,
      taskType: taskType,
    );
    _tasks.insert(0, task);
    notifyListeners();
    await _persist();

    final userId = await _apiService.getSavedUserId();
    final isAuthed = await _apiService.hasAuthenticatedSession();
    if (isAuthed && userId != null) {
      final remoteTask = await _apiService.createReminder(
        userId: userId,
        title: resolvedTitle,
        subtitle: resolvedSubtitle,
        time: time,
        dayGroup: normalizedGroup,
        taskType: taskType,
      );
      if (remoteTask != null) {
        final idx = _tasks.indexWhere((t) => t.id == task.id);
        if (idx != -1) {
          _tasks[idx] = ReminderTask.fromJson(remoteTask);
          notifyListeners();
          await _persist();
        }
      }
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
