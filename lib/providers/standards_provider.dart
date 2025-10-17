import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/standard_model.dart';

class StandardsProvider with ChangeNotifier {
  List<StandardModel> _standards = [];
  bool _loading = false;
  String _errorMessage = '';
  bool _initialized = false;

  List<StandardModel> get standards => _standards;
  bool get loading => _loading;
  String get errorMessage => _errorMessage;
  List<StandardModel> get activeStandards =>
      _standards.where((standard) => standard.isActive).toList();

  Future<void> fetchStandards({bool forceRefresh = false}) async {
    // Prevent multiple simultaneous fetches
    if (_loading && !forceRefresh) return;

    // If already initialized and not forcing refresh, don't fetch again
    if (_initialized && !forceRefresh) return;

    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await Supabase.instance.client
          .from('standards')
          .select()
          .order('created_at', ascending: false);

      _standards =
          response.map((data) => StandardModel.fromJson(data)).toList();
      _initialized = true;
    } catch (e) {
      _errorMessage = 'Failed to fetch standards: $e';
      if (kDebugMode) {
        print('Error fetching standards: $e');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchStandardById(String id) async {
    // Check if we already have this standard
    final existingIndex =
        _standards.indexWhere((standard) => standard.id == id);
    if (existingIndex != -1 && !_loading) {
      return; // Already have this standard
    }

    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await Supabase.instance.client
          .from('standards')
          .select()
          .eq('id', id)
          .single();

      final standard = StandardModel.fromJson(response);
      // Replace or add the standard to the list
      if (existingIndex != -1) {
        _standards[existingIndex] = standard;
      } else {
        _standards.add(standard);
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch standard: $e';
      if (kDebugMode) {
        print('Error fetching standard: $e');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<StandardModel?> createStandard(Map<String, dynamic> data) async {
    // Prevent multiple simultaneous operations
    if (_loading) return null;

    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await Supabase.instance.client
          .from('standards')
          .insert(data)
          .select()
          .single();

      final newStandard = StandardModel.fromJson(response);
      _standards.add(newStandard);
      notifyListeners();
      return newStandard;
    } catch (e) {
      _errorMessage = 'Failed to create standard: $e';
      if (kDebugMode) {
        print('Error creating standard: $e');
      }
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateStandard(String id, Map<String, dynamic> data) async {
    // Prevent multiple simultaneous operations
    if (_loading) return false;

    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      await Supabase.instance.client
          .from('standards')
          .update(data)
          .eq('id', id);

      // Update the standard in the list
      final index = _standards.indexWhere((standard) => standard.id == id);
      if (index != -1) {
        final updatedStandard = _standards[index].copyWith(data);
        _standards[index] = updatedStandard;
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update standard: $e';
      if (kDebugMode) {
        print('Error updating standard: $e');
      }
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteStandard(String id) async {
    // Prevent multiple simultaneous operations
    if (_loading) return false;

    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      await Supabase.instance.client.from('standards').delete().eq('id', id);

      _standards.removeWhere((standard) => standard.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete standard: $e';
      if (kDebugMode) {
        print('Error deleting standard: $e');
      }
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleFavorite(String standardId, bool isFavorite) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return false;

    try {
      if (isFavorite) {
        // Add to favorites
        await Supabase.instance.client.from('standards_favorites').insert({
          'user_id': userId,
          'standard_id': standardId,
        });

        // Update local state
        final index = _standards.indexWhere((s) => s.id == standardId);
        if (index != -1) {
          final updatedStandard = _standards[index].copyWith({
            'is_favorite': true,
          });
          _standards[index] = updatedStandard;
        }
      } else {
        // Remove from favorites
        await Supabase.instance.client
            .from('standards_favorites')
            .delete()
            .eq('user_id', userId)
            .eq('standard_id', standardId);

        // Update local state
        final index = _standards.indexWhere((s) => s.id == standardId);
        if (index != -1) {
          final updatedStandard = _standards[index].copyWith({
            'is_favorite': false,
          });
          _standards[index] = updatedStandard;
        }
      }

      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error toggling favorite: $e');
      }
      return false;
    }
  }

  Future<void> fetchUserFavorites() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    try {
      // Fetch user's favorite standards
      final response = await Supabase.instance.client
          .from('standards_favorites')
          .select('standard_id')
          .eq('user_id', userId);

      final favoriteIds =
          response.map((item) => item['standard_id'] as String).toList();

      // Update standards with favorite status
      for (var i = 0; i < _standards.length; i++) {
        final isFavorite = favoriteIds.contains(_standards[i].id);
        if (_standards[i].isFavorite != isFavorite) {
          final updatedStandard = _standards[i].copyWith({
            'is_favorite': isFavorite,
          });
          _standards[i] = updatedStandard;
        }
      }

      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching user favorites: $e');
      }
    }
  }

  // Method to reset the provider state
  void reset() {
    _standards = [];
    _loading = false;
    _errorMessage = '';
    _initialized = false;
    notifyListeners();
  }
}

// Extension to help with updating standard objects
extension StandardModelCopyWith on StandardModel {
  StandardModel copyWith(Map<String, dynamic> data) {
    return StandardModel(
      id: data['id'] ?? id,
      code: data['code'] ?? code,
      name: data['name'] ?? name,
      standardType: data['standard_type'] ?? standardType,
      material: data['material'] ?? material,
      description: data['description'] ?? description,
      explanation: data['explanation'] ?? explanation,
      equipment: data['equipment'] ?? equipment,
      calculations: data['calculations'] ?? calculations,
      videos: data['videos'] ?? videos,
      images: data['images'] ?? images,
      notes: data['notes'] ?? notes,
      relatedStandards: data['related_standards'] ?? relatedStandards,
      fileUrl: data['file_url'] ?? fileUrl,
      isActive: data['is_active'] ?? isActive,
      isFavorite: data['is_favorite'] ?? isFavorite,
      createdById: data['created_by'] ?? createdById,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
