import 'package:flutter/foundation.dart';
import '../models/widget_model.dart';

/// ✨ SelectionManager: Centralized widget selection logic
/// 
/// Responsibilities:
/// - Maintain selected widget state
/// - Highlight/unhighlight widgets
/// - Notify listeners on selection changes
/// - Handle multi-select (optional future feature)
/// - Prevent invalid selections
class WidgetSelectionManager extends ChangeNotifier {
  WidgetModel? _selectedWidget;
  DateTime? _lastSelectionTime;
  final List<WidgetModel> _selectionHistory = [];
  bool _allowMultiSelect = false;

  // ── Getters ───────────────────────────────────────────────────────────────
  WidgetModel? get selectedWidget => _selectedWidget;
  bool get hasSelection => _selectedWidget != null;
  String? get selectedWidgetId => _selectedWidget?.id;
  String? get selectedWidgetType => _selectedWidget?.type;
  DateTime? get lastSelectionTime => _lastSelectionTime;
  List<WidgetModel> get selectionHistory => List.unmodifiable(_selectionHistory);

  /// Select a widget and notify listeners
  void select(WidgetModel? widget) {
    if (_selectedWidget?.id == widget?.id) return; // No change

    _selectedWidget = widget;
    _lastSelectionTime = DateTime.now();

    // Add to history (keep last 20)
    if (widget != null) {
      _selectionHistory.add(widget);
      if (_selectionHistory.length > 20) {
        _selectionHistory.removeAt(0);
      }
    }

    notifyListeners();
  }

  /// Deselect the current widget
  void deselect() {
    if (_selectedWidget == null) return;
    _selectedWidget = null;
    notifyListeners();
  }

  /// Toggle multi-select mode
  void setMultiSelectMode(bool enabled) {
    _allowMultiSelect = enabled;
  }

  /// Check if a widget is selected
  bool isSelected(WidgetModel? widget) => _selectedWidget?.id == widget?.id;

  /// Get selection info for debugging
  Map<String, dynamic> getSelectionInfo() => {
    'selectedId': _selectedWidget?.id,
    'selectedType': _selectedWidget?.type,
    'hasSelection': hasSelection,
    'selectionTime': _lastSelectionTime?.toIso8601String(),
    'historyCount': _selectionHistory.length,
  };

  /// Clear selection history
  void clearHistory() {
    _selectionHistory.clear();
  }
}
