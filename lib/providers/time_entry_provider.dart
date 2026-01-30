import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/time_entry.dart';
import '../models/project.dart';
import '../models/task.dart';

class TimeEntryProvider with ChangeNotifier {
  static const _entriesKey = 'entries';
  static const _projectsKey = 'projects';
  static const _tasksKey = 'tasks';

  List<TimeEntry> _entries = [];
  List<Project> _projects = [];
  List<Task> _tasks = [];

  List<TimeEntry> get entries => _entries;
  List<Project> get projects => _projects;
  List<Task> get tasks => _tasks;

  TimeEntryProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    // Entries
    final entriesJson = prefs.getString(_entriesKey);
    if (entriesJson != null) {
      final List<dynamic> list = jsonDecode(entriesJson);
      _entries = list.map((e) => TimeEntry.fromJson(e)).toList();
    }

    // Projects
    final projectsJson = prefs.getString(_projectsKey);
    if (projectsJson != null) {
      final List<dynamic> list = jsonDecode(projectsJson);
      _projects = list.map((p) => Project.fromJson(p)).toList();
    } else {
      _projects = [
        Project(id: '1', name: 'Work'),
        Project(id: '2', name: 'Personal'),
        Project(id: '3', name: 'Study'),
      ];
      await _saveProjects();
    }

    // Tasks
    final tasksJson = prefs.getString(_tasksKey);
    if (tasksJson != null) {
      final List<dynamic> list = jsonDecode(tasksJson);
      _tasks = list.map((t) => Task.fromJson(t)).toList();
    } else {
      _tasks = [
        Task(id: '1', name: 'Development'),
        Task(id: '2', name: 'Meeting'),
        Task(id: '3', name: 'Research'),
        Task(id: '4', name: 'Documentation'),
        Task(id: '5', name: 'Planning'),
      ];
      await _saveTasks();
    }

    notifyListeners();
  }

  Future<void> _saveEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(_entries.map((e) => e.toJson()).toList());
    await prefs.setString(_entriesKey, jsonStr);
  }

  Future<void> _saveProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(_projects.map((p) => p.toJson()).toList());
    await prefs.setString(_projectsKey, jsonStr);
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_tasksKey, jsonStr);
  }

  Future<void> addTimeEntry(TimeEntry entry) async {
    _entries.add(entry);
    await _saveEntries();
    notifyListeners();
  }

  Future<void> deleteTimeEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
    await _saveEntries();
    notifyListeners();
  }

  Future<void> addProject(Project project) async {
    _projects.add(project);
    await _saveProjects();
    notifyListeners();
  }

  Future<void> deleteProject(String id) async {
    _projects.removeWhere((p) => p.id == id);
    await _saveProjects();
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    _tasks.add(task);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _saveTasks();
    notifyListeners();
  }

  Map<String, List<TimeEntry>> getEntriesGroupedByProject() {
    final Map<String, List<TimeEntry>> grouped = {};
    for (final entry in _entries) {
      grouped.putIfAbsent(entry.projectId, () => []);
      grouped[entry.projectId]!.add(entry);
    }
    return grouped;
  }

  double getTotalTimeForProject(String projectId) {
    return _entries
        .where((e) => e.projectId == projectId)
        .fold(0.0, (sum, e) => sum + e.totalTime);
  }

  String getProjectName(String projectId) {
    return _projects.firstWhere((p) => p.id == projectId,
        orElse: () => Project(id: projectId, name: projectId)).name;
  }

  String getTaskName(String taskId) {
    return _tasks.firstWhere((t) => t.id == taskId,
        orElse: () => Task(id: taskId, name: taskId)).name;
  }
}
