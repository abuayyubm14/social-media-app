import 'dart:async';
import 'package:social_media_app/core/error/error_handler.dart';

enum TaskPriority { high, medium, low }

enum TaskStatus { pending, running, completed, failed }

class BackgroundTask<T> {
  final String id;
  final Future<T> Function() task;
  final TaskPriority priority;
  final Duration timeout;
  final bool retryOnFailure;
  final int maxRetries;
  TaskStatus status;
  T? result;
  dynamic error;
  int retryCount = 0;

  BackgroundTask({
    required this.id,
    required this.task,
    this.priority = TaskPriority.medium,
    this.timeout = const Duration(minutes: 5),
    this.retryOnFailure = true,
    this.maxRetries = 3,
  }) : status = TaskStatus.pending;
}

class BackgroundTaskManager {
  static final BackgroundTaskManager _instance =
      BackgroundTaskManager._internal();
  factory BackgroundTaskManager() => _instance;
  BackgroundTaskManager._internal();

  final Map<String, BackgroundTask> _tasks = {};
  final _taskController = StreamController<BackgroundTask>.broadcast();
  final ErrorHandler _errorHandler = ErrorHandler();

  Stream<BackgroundTask> get taskUpdates => _taskController.stream;

  Future<T> scheduleTask<T>({
    required String id,
    required Future<T> Function() task,
    TaskPriority priority = TaskPriority.medium,
    Duration timeout = const Duration(minutes: 5),
    bool retryOnFailure = true,
    int maxRetries = 3,
  }) async {
    final backgroundTask = BackgroundTask<T>(
      id: id,
      task: task,
      priority: priority,
      timeout: timeout,
      retryOnFailure: retryOnFailure,
      maxRetries: maxRetries,
    );

    _tasks[id] = backgroundTask;
    _taskController.add(backgroundTask);

    try {
      return await _executeTask(backgroundTask);
    } finally {
      _tasks.remove(id);
      _taskController.add(backgroundTask);
    }
  }

  Future<T> _executeTask<T>(BackgroundTask<T> task) async {
    task.status = TaskStatus.running;
    _taskController.add(task);

    try {
      final result = await _errorHandler.guard(
        () => task.task().timeout(task.timeout),
        context: 'BackgroundTask: ${task.id}',
        extras: {'priority': task.priority.toString()},
      );

      task.result = result;
      task.status = TaskStatus.completed;
      return result;
    } catch (e) {
      if (task.retryOnFailure && task.retryCount < task.maxRetries) {
        task.retryCount++;
        return _executeTask(task);
      }

      task.error = e;
      task.status = TaskStatus.failed;
      rethrow;
    }
  }

  void cancelTask(String id) {
    _tasks.remove(id);
  }

  List<BackgroundTask> getRunningTasks() {
    return _tasks.values
        .where((task) => task.status == TaskStatus.running)
        .toList();
  }

  List<BackgroundTask> getTasksByPriority(TaskPriority priority) {
    return _tasks.values.where((task) => task.priority == priority).toList();
  }

  bool isTaskRunning(String id) {
    return _tasks[id]?.status == TaskStatus.running;
  }

  void dispose() {
    _taskController.close();
    _tasks.clear();
  }
}

// Example usage of task scheduling
class BackgroundTaskExample {
  final BackgroundTaskManager _taskManager = BackgroundTaskManager();

  Future<void> scheduleDataSync() async {
    try {
      await _taskManager.scheduleTask(
        id: 'data_sync_${DateTime.now().millisecondsSinceEpoch}',
        task: () async {
          // Perform sync operation
          await Future.delayed(const Duration(seconds: 2));
          return 'Sync completed';
        },
        priority: TaskPriority.low,
        retryOnFailure: true,
      );
    } catch (e) {
      print('Data sync failed: $e');
    }
  }

  Future<void> scheduleImageUpload(List<String> imagePaths) async {
    for (final path in imagePaths) {
      try {
        await _taskManager.scheduleTask(
          id: 'image_upload_$path',
          task: () async {
            // Perform image upload
            await Future.delayed(const Duration(seconds: 1));
            return 'Upload completed for $path';
          },
          priority: TaskPriority.medium,
        );
      } catch (e) {
        print('Image upload failed for $path: $e');
      }
    }
  }

  Stream<BackgroundTask> get taskUpdates => _taskManager.taskUpdates;
}
