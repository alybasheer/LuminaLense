import 'package:flutter/material.dart';
import 'package:LuminaLense/models/history_model.dart';
import 'package:LuminaLense/services/supabase_service.dart';

class HistoryViewModel extends ChangeNotifier {
  final _supabaseService = SupabaseService();

  List<HistoryModel> _history = [];
  bool _isLoading = false;
  String? _error;

  List<HistoryModel> get history => _history;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get User History
  Future<void> getHistory({required String userId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _supabaseService.getHistory(userId: userId);
      _history = data.map((item) => HistoryModel.fromJson(item)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add to History
  Future<bool> addToHistory({
    required String userId,
    required String action,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _supabaseService.addToHistory(
        userId: userId,
        action: action,
        data: data,
      );
      // Refresh history after adding
      await getHistory(userId: userId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete History Entry
  Future<bool> deleteHistoryEntry({required String id}) async {
    try {
      await _supabaseService.deleteHistoryEntry(id: id);
      _history.removeWhere((item) => item.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Clear All History
  Future<bool> clearHistory({required String userId}) async {
    try {
      await _supabaseService.clearHistory(userId: userId);
      _history.clear();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
