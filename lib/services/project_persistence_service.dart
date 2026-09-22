import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/project_model.dart';

/// ✨ ProjectPersistenceService: Hive-only local storage (no backend sync)
/// 
/// Features:
/// - Debounced auto-saves to Hive (300-500ms)
/// - Email-based per-user isolation: key = "<userEmail>_<projectId>"
/// - No Firebase/backend calls
/// - 100% local persistence
class ProjectPersistenceService {
  final Duration debounceInterval = const Duration(milliseconds: 400);

  Timer? _debounceTimer;
  ProjectModel? _pendingProject;
  Box? _projectsBox;
  bool _isInitialized = false;

  /// Initialize the persistence service
  Future<void> init() async {
    if (_isInitialized) return;
    try {
      _projectsBox = await Hive.openBox('appforge_projects');
      _isInitialized = true;
      debugPrint('✅ Hive initialized for local project storage');
    } catch (e) {
      debugPrint('⚠️ Failed to initialize Hive: $e');
    }
  }

  /// Save project with debouncing
  /// Call this on every change (drag, edit, delete)
  /// Actual save will be debounced to avoid excessive writes
  void debouncedSaveProject(ProjectModel project) {
    _pendingProject = project;

    // Cancel previous timer
    _debounceTimer?.cancel();

    // Set new debounce timer
    _debounceTimer = Timer(debounceInterval, () async {
      if (_pendingProject != null) {
        await _saveProjectNow(_pendingProject!);
      }
    });
  }

  /// Immediately save project without debounce
  /// Use this when user explicitly clicks "save" or before critical operations
  Future<void> saveProjectImmediately(ProjectModel project) async {
    _pendingProject = project;
    _debounceTimer?.cancel();
    await _saveProjectNow(project);
  }

  /// ✨ Internal method: Save the project to local Hive storage
  /// Key format: "<userEmail>_<projectId>"
  Future<void> _saveProjectNow(ProjectModel project) async {
    try {
      await _saveToLocal(project);
      debugPrint('✅ Saved locally: ${project.name}');
    } catch (e) {
      debugPrint('❌ Failed to save project: $e');
    }
  }

  /// ✨ Save project to Hive with email-based key
  Future<void> _saveToLocal(ProjectModel project) async {
    if (_projectsBox == null) await init();
    try {
      // Key format: "<userEmail>_<projectId>"
      final key = '${project.userEmail}_${project.id}';
      
      final data = {
        'userEmail': project.userEmail,
        'projectId': project.id,
        'projectData': project.toJson(),
        'lastUpdated': DateTime.now().toIso8601String(),
      };
      
      _projectsBox?.put(key, jsonEncode(data));
      debugPrint('✅ Local save: $key');
    } catch (e) {
      debugPrint('❌ Local save failed: $e');
      rethrow;
    }
  }

  /// ✨ Load project from Hive (email-based key lookup)
  Future<ProjectModel?> loadProject(String projectId, String userEmail) async {
    return _loadFromLocal(projectId, userEmail);
  }

  /// ✨ Load project from local storage
  ProjectModel? _loadFromLocal(String projectId, String userEmail) {
    if (_projectsBox == null) return null;
    try {
      final key = '${userEmail}_$projectId';
      final data = _projectsBox?.get(key);
      if (data == null) return null;

      final decoded = jsonDecode(data) as Map<String, dynamic>;
      final projectData = decoded['projectData'] as Map<String, dynamic>;
      return ProjectModel.fromJson(projectData);
    } catch (e) {
      debugPrint('❌ Local load failed: $e');
      return null;
    }
  }

  /// ✨ Get all projects for a specific user (filtered by email)
  Future<List<ProjectModel>> getUserProjects(String userEmail) async {
    if (_projectsBox == null) await init();
    try {
      final projects = <ProjectModel>[];
      
      // Iterate through all stored projects
      for (var key in _projectsBox?.keys ?? []) {
        final keyStr = key.toString();
        
        // Only load projects that belong to this email
        if (keyStr.startsWith('${userEmail}_')) {
          final data = _projectsBox?.get(key);
          if (data != null) {
            try {
              final decoded = jsonDecode(data) as Map<String, dynamic>;
              final projectData = decoded['projectData'] as Map<String, dynamic>;
              final project = ProjectModel.fromJson(projectData);
              projects.add(project);
            } catch (e) {
              debugPrint('⚠️ Failed to load project from key $key: $e');
            }
          }
        }
      }
      
      // Sort by last updated
      projects.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return projects;
    } catch (e) {
      debugPrint('❌ Failed to get user projects: $e');
      return [];
    }
  }

  /// Delete project from local storage
  Future<void> deleteProject(String projectId, String userEmail) async {
    try {
      if (_projectsBox != null) {
        final key = '${userEmail}_$projectId';
        await _projectsBox?.delete(key);
        debugPrint('✅ Project deleted: $projectId');
      }
    } catch (e) {
      debugPrint('❌ Delete failed: $e');
    }
  }

  /// Clear pending saves on logout or cleanup
  void cancelPendingSaves() {
    _debounceTimer?.cancel();
    _pendingProject = null;
  }

  /// Dispose the service
  Future<void> dispose() async {
    cancelPendingSaves();
    // Don't close the box here as it might be used elsewhere
  }
}
