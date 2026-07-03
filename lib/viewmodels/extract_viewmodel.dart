import 'package:flutter/material.dart';
import 'package:LuminaLense/models/extract_model.dart';
import 'package:LuminaLense/services/supabase_service.dart';

class ExtractViewModel extends ChangeNotifier {
  final _supabaseService = SupabaseService();

  List<ExtractModel> _extracts = [];
  ExtractModel? _currentExtract;
  bool _isLoading = false;
  String? _error;

  List<ExtractModel> get extracts => _extracts;
  ExtractModel? get currentExtract => _currentExtract;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get Current Active Extract
  Future<void> getCurrentExtract({required String userId}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _supabaseService.getCurrentExtract(userId: userId);
      _currentExtract = data != null ? ExtractModel.fromJson(data) : null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create New Extract
  Future<bool> createExtract({
    required String userId,
    required String title,
    required Map<String, dynamic> content,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _supabaseService.createExtract(
        userId: userId,
        title: title,
        content: content,
      );
      _currentExtract = ExtractModel.fromJson(data);
      _extracts.insert(0, _currentExtract!);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Get All Extracts for User
  Future<void> getUserExtracts({required String userId}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _supabaseService.getUserExtracts(userId: userId);
      _extracts = data.map((item) => ExtractModel.fromJson(item)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update Extract
  Future<bool> updateExtract({
    required String extractId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      await _supabaseService.updateExtract(
        extractId: extractId,
        updates: updates,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Complete Extract
  Future<bool> completeExtract({required String extractId}) async {
    try {
      await _supabaseService.completeExtract(extractId: extractId);
      if (_currentExtract?.id == extractId) {
        _currentExtract = null;
      }
      _extracts.removeWhere((item) => item.id == extractId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete Extract
  Future<bool> deleteExtract({required String extractId}) async {
    try {
      await _supabaseService.deleteExtract(extractId: extractId);
      _extracts.removeWhere((item) => item.id == extractId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
