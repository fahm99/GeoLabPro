import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/user_profile_model.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  UserProfileModel? _userProfile;
  bool _loading = false;

  UserModel? get user => _user;
  UserProfileModel? get userProfile => _userProfile;
  bool get loading => _loading;

  Future<void> createUser(String userId, String email, String fullName) async {
    // Input validation
    if (userId.isEmpty) {
      throw ArgumentError('User ID cannot be empty');
    }
    if (email.isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      throw ArgumentError('Valid email is required');
    }
    if (fullName.isEmpty || fullName.length < 2) {
      throw ArgumentError('Full name must be at least 2 characters');
    }

    _loading = true;
    notifyListeners();

    try {
      // First, check if user already exists
      final existingUserResponse = await Supabase.instance.client
          .from('users')
          .select()
          .eq('id', userId);

      if (existingUserResponse.isNotEmpty) {
        // User already exists, just fetch the data
        _user = UserModel.fromJson(existingUserResponse.first);
        await fetchUserProfile(userId);
        return;
      }

      // Create user record with proper data structure
      final userData = {
        'id': userId,
        'email': email.trim().toLowerCase(),
        'full_name': fullName.trim(),
        'role': 'user',
        'is_active': true,
      };

      final response = await Supabase.instance.client
          .from('users')
          .insert(userData)
          .select();

      if (response.isNotEmpty) {
        _user = UserModel.fromJson(response.first);
      }

      // Note: User profile should be automatically created by database trigger
      // We just need to fetch it
      await fetchUserProfile(userId);
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        print('Postgrest error creating user: $e');
      }

      // Handle specific database errors
      if (e.code == '23501' || e.code == '42501') {
        // Row-level security violation or insufficient privileges
        // This might happen if the user record is supposed to be created by auth triggers
        // Try to fetch existing user data instead
        try {
          await fetchUser(userId);
        } catch (fetchError) {
          throw Exception(
              'Failed to access user account. Please contact support.');
        }
      } else if (e.code == '23505') {
        // Unique violation
        throw Exception('User with this email already exists');
      } else {
        throw Exception('Failed to create user account. Please try again.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error creating user: $e');
      }
      throw Exception(
          'An unexpected error occurred while creating your account');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> createUserProfile(String userId) async {
    // First check if user exists
    try {
      final userExists = await Supabase.instance.client
          .from('users')
          .select('id')
          .eq('id', userId)
          .limit(1);

      if (userExists.isEmpty) {
        if (kDebugMode) {
          print('User does not exist, cannot create profile');
        }
        // Instead of just returning, let's try to create the user first
        // This might happen if there's a timing issue between auth and database
        try {
          final authUser = Supabase.instance.client.auth.currentUser;
          if (authUser != null) {
            // Try to create user record first
            await createUser(authUser.id, authUser.email ?? '',
                authUser.userMetadata?['full_name'] ?? 'User');
          }
        } catch (e) {
          if (kDebugMode) {
            print('Failed to create user record: $e');
          }
        }
        return;
      }

      // Check if profile already exists
      final profileExists = await Supabase.instance.client
          .from('user_profiles')
          .select('id')
          .eq('user_id', userId)
          .limit(1);

      if (profileExists.isNotEmpty) {
        // Profile already exists, fetch it
        _userProfile = UserProfileModel.fromJson(profileExists.first);
        return;
      }

      // Create user profile
      final response =
          await Supabase.instance.client.from('user_profiles').insert({
        'user_id': userId,
        'bio': '',
        'preferences': {
          'notifications': true,
          'theme': 'light',
          'language': 'ar'
        },
      }).select();

      if (response.isNotEmpty) {
        _userProfile = UserProfileModel.fromJson(response.first);
      }
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        print('Postgrest error creating user profile: $e');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error creating user profile: $e');
      }
    }
  }

  Future<void> fetchUser(String userId) async {
    if (userId.isEmpty) {
      throw ArgumentError('User ID cannot be empty');
    }

    _loading = true;
    notifyListeners();

    try {
      final response = await Supabase.instance.client
          .from('users')
          .select()
          .eq('id', userId);

      if (response.isNotEmpty) {
        _user = UserModel.fromJson(response.first);
      } else {
        // User not found in database
        _user = null;
        // Don't try to create user here as it might violate RLS policies
      }

      // Fetch user profile
      await fetchUserProfile(userId);
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        print('Postgrest error fetching user: $e');
      }
      // Handle RLS policy violations gracefully
      if (e.code == '42501') {
        // RLS policy violation - user might not have access
        _user = null;
      } else {
        throw Exception('Failed to load user data');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching user: $e');
      }
      throw Exception('An unexpected error occurred while loading your data');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUserProfile(String userId) async {
    if (userId.isEmpty) {
      throw ArgumentError('User ID cannot be empty');
    }

    try {
      final response = await Supabase.instance.client
          .from('user_profiles')
          .select()
          .eq('user_id', userId);

      if (response.isNotEmpty) {
        _userProfile = UserProfileModel.fromJson(response.first);
      } else {
        // If no profile exists, try to create one (fallback in case trigger fails)
        // But don't throw an exception if it fails due to RLS
        await createUserProfile(userId);
      }
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        print('Postgrest error fetching user profile: $e');
      }
      // Don't throw exception for RLS violations
      // Try to create profile as fallback
      await createUserProfile(userId);
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching user profile: $e');
      }
      // Try to create profile as fallback
      await createUserProfile(userId);
    }
  }

  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    if (_user == null) {
      throw Exception('No user session found');
    }

    // Validate data before sending to database
    final validatedData = <String, dynamic>{};

    // Validate user data
    if (data.containsKey('full_name')) {
      final fullName = data['full_name'];
      if (fullName != null && fullName.toString().trim().isNotEmpty) {
        validatedData['full_name'] = fullName.toString().trim();
      }
    }

    if (data.containsKey('email')) {
      final email = data['email'];
      if (email != null && email.toString().trim().isNotEmpty) {
        final emailStr = email.toString().trim().toLowerCase();
        if (RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(emailStr)) {
          validatedData['email'] = emailStr;
        } else {
          throw ArgumentError('Invalid email format');
        }
      }
    }

    if (data.containsKey('phone')) {
      final phone = data['phone'];
      if (phone != null && phone.toString().trim().isNotEmpty) {
        validatedData['phone'] = phone.toString().trim();
      } else {
        validatedData['phone'] = null; // Allow clearing phone number
      }
    }

    if (data.containsKey('bio')) {
      final bio = data['bio'];
      if (bio != null) {
        validatedData['bio'] = bio.toString();
      }
    }

    if (data.containsKey('avatar_url')) {
      final avatarUrl = data['avatar_url'];
      if (avatarUrl != null) {
        validatedData['avatar_url'] = avatarUrl.toString();
      }
    }

    if (data.containsKey('preferences')) {
      final preferences = data['preferences'];
      if (preferences is Map<String, dynamic>) {
        validatedData['preferences'] = preferences;
      }
    }

    _loading = true;
    notifyListeners();

    try {
      // Update user data in users table
      final userData = <String, dynamic>{};
      if (validatedData.containsKey('full_name')) {
        userData['full_name'] = validatedData['full_name'];
      }
      if (validatedData.containsKey('email')) {
        userData['email'] = validatedData['email'];
      }
      if (validatedData.containsKey('phone')) {
        userData['phone'] = validatedData['phone'];
      }

      if (userData.isNotEmpty) {
        await Supabase.instance.client
            .from('users')
            .update(userData)
            .eq('id', _user!.id);
      }

      // Prepare profile data (remove user fields)
      final profileData = Map<String, dynamic>.from(validatedData);
      profileData.remove('full_name');
      profileData.remove('email');
      profileData.remove('phone');

      // Update user profile if there are profile fields
      if (profileData.isNotEmpty && _userProfile != null) {
        final response = await Supabase.instance.client
            .from('user_profiles')
            .update(profileData)
            .eq('user_id', _user!.id)
            .select();

        if (response.isNotEmpty) {
          _userProfile = UserProfileModel.fromJson(response.first);
        }
      }

      // Refresh user data
      await fetchUser(_user!.id);
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        print('Postgrest error updating user profile: $e');
      }

      // Handle specific database errors
      if (e.code == '23505') {
        throw Exception('This email is already in use by another account');
      } else if (e.code == '42501') {
        // RLS policy violation
        throw Exception('Insufficient permissions to update profile');
      } else {
        throw Exception('Failed to update profile. Please try again.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating user profile: $e');
      }
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> updatePreferences(Map<String, dynamic> preferences) async {
    if (_userProfile == null) {
      throw Exception('No user profile found');
    }

    await updateUserProfile({
      'preferences': preferences,
    });
  }
}
