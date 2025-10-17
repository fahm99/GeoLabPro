import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart'; // Add this import for kDebugMode
import '../../../providers/user_provider.dart';
import '../../../models/user_profile_model.dart';
import '../../../widgets/custom_app_bar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';

// شاشة الإعدادات والملف الشخصي
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;

  String _userName = 'مستخدم';
  String _userEmail = 'user@example.com';
  String? _userPhone;
  String? _userBio;
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'ar';
  String _selectedTheme = 'light';
  bool _loading = false;
  File? _selectedImage;
  String? _avatarUrl;

  UserProfileModel? get _userProfile =>
      context.read<UserProvider>().userProfile;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _bioController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _loading = true;
    });

    try {
      final userProvider = context.read<UserProvider>();
      final session = Supabase.instance.client.auth.currentSession;

      if (session != null) {
        await userProvider.fetchUser(session.user.id);
        if (userProvider.user != null) {
          setState(() {
            _userName = userProvider.user!.fullName;
            _userEmail = userProvider.user!.email;
            _userPhone = userProvider.user!.phone;

            _nameController.text = _userName;
            _emailController.text = _userEmail;
            _phoneController.text = _userPhone ?? '';
          });
        } else {
          // If user is null, use data from auth session as fallback
          setState(() {
            _userName =
                session.user.userMetadata?['full_name']?.toString() ?? 'مستخدم';
            _userEmail = session.user.email ?? '';
            _userPhone = null;

            _nameController.text = _userName;
            _emailController.text = _userEmail;
            _phoneController.text = '';
          });
        }

        if (userProvider.userProfile != null) {
          setState(() {
            _userBio = userProvider.userProfile!.bio;
            _avatarUrl = userProvider.userProfile!.avatarUrl;
            _bioController.text = _userBio ?? '';

            // Load preferences
            final preferences = userProvider.userProfile!.preferences;
            if (preferences != null) {
              _notificationsEnabled = preferences['notifications'] ?? true;
              // Handle both old and new language codes
              final lang = preferences['language'] ?? 'ar';
              _selectedLanguage = lang == 'العربية'
                  ? 'ar'
                  : lang == 'English'
                      ? 'en'
                      : lang is String && ['ar', 'en'].contains(lang)
                          ? lang
                          : 'ar';

              // Handle both old and new theme codes
              final theme = preferences['theme'] ?? 'light';
              _selectedTheme = theme == 'فاتح'
                  ? 'light'
                  : theme == 'داكن'
                      ? 'dark'
                      : theme is String && ['light', 'dark'].contains(theme)
                          ? theme
                          : 'light';
            }
          });
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user data: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء تحميل بيانات المستخدم'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error picking image: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء اختيار الصورة'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<String?> _uploadImage(File imageFile) async {
    try {
      final userProvider = context.read<UserProvider>();
      final userId = userProvider.user?.id;

      if (userId == null) return null;

      // Upload image to Supabase storage
      final fileName =
          '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final response = await Supabase.instance.client.storage
          .from('avatars')
          .uploadBinary(fileName, await imageFile.readAsBytes());

      if (response.isEmpty) return null;

      // Get public URL
      final url = Supabase.instance.client.storage
          .from('avatars')
          .getPublicUrl(fileName);

      return url;
    } catch (e) {
      if (kDebugMode) {
        print('Error uploading image: $e');
      }
      return null;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
    });

    try {
      final userProvider = context.read<UserProvider>();
      final session = Supabase.instance.client.auth.currentSession;

      if (session != null) {
        String? avatarUrl = _avatarUrl;

        // Upload new image if selected
        if (_selectedImage != null) {
          avatarUrl = await _uploadImage(_selectedImage!);
        }

        // Check if user exists in database
        if (userProvider.user != null) {
          // Update user data
          await Supabase.instance.client.from('users').update({
            'full_name': _nameController.text,
            'email': _emailController.text,
            'phone':
                _phoneController.text.isEmpty ? null : _phoneController.text,
          }).eq('id', session.user.id);

          // Update user profile
          await userProvider.updateUserProfile({
            'bio': _bioController.text,
            'avatar_url': avatarUrl,
            'preferences': {
              'notifications': _notificationsEnabled,
              'language': _selectedLanguage,
              'theme': _selectedTheme,
            },
          });
        } else {
          // User doesn't exist in database yet, create record
          try {
            await userProvider.createUser(
              session.user.id,
              _emailController.text,
              _nameController.text,
            );

            // Then update the profile
            await userProvider.updateUserProfile({
              'bio': _bioController.text,
              'avatar_url': avatarUrl,
              'preferences': {
                'notifications': _notificationsEnabled,
                'language': _selectedLanguage,
                'theme': _selectedTheme,
              },
            });
          } catch (e) {
            // If we can't create the user record, show a warning
            if (kDebugMode) {
              print('Could not create user record: $e');
            }
            rethrow;
          }
        }

        // Refresh user data
        await userProvider.fetchUser(session.user.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم حفظ الملف الشخصي بنجاح'),
              backgroundColor: Colors.green,
            ),
          );

          // Clear selected image
          setState(() {
            _selectedImage = null;
          });
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving profile: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء حفظ الملف الشخصي'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تسجيل الخروج'),
            content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: const Text('تسجيل الخروج'),
              ),
            ],
          ),
        );
      },
    );

    if (confirmed == true) {
      try {
        await Supabase.instance.client.auth.signOut();
        Navigator.pushReplacementNamed(context, '/login');
      } catch (e) {
        if (kDebugMode) {
          print('Error during logout: $e');
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('حدث خطأ أثناء تسجيل الخروج'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'الملف الشخصي',
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // بطاقة البروفايل في الأعلى
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'الملف الشخصي',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              CustomButton(
                                text: 'تعديل',
                                backgroundColor: const Color(0xFFE5AF24),
                                textColor: Colors.white,
                                onPressed: () {
                                  _showEditProfileDialog();
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Profile picture section
                          Center(
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 50,
                                  backgroundImage: _selectedImage != null
                                      ? FileImage(_selectedImage!)
                                      : (_avatarUrl != null
                                              ? NetworkImage(_avatarUrl!)
                                              : const AssetImage(
                                                  'assets/images/default_avatar.png'))
                                          as ImageProvider,
                                  backgroundColor: const Color(0xFFE5E7EB),
                                  child: _selectedImage == null &&
                                          _avatarUrl == null
                                      ? const Icon(
                                          Icons.person,
                                          size: 50,
                                          color: Color(0xFF9CA3AF),
                                        )
                                      : null,
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFE5AF24),
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      onPressed: _pickImage,
                                      icon: const Icon(
                                        Icons.camera_alt,
                                        size: 20,
                                        color: Colors.white,
                                      ),
                                      padding: const EdgeInsets.all(4),
                                      constraints: const BoxConstraints(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // User information
                          _buildUserInfoRow('الاسم', _userName),
                          const SizedBox(height: 12),
                          _buildUserInfoRow('البريد الإلكتروني', _userEmail),
                          if (_userPhone != null && _userPhone!.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _buildUserInfoRow('رقم الهاتف', _userPhone!),
                          ],
                          if (_userBio != null && _userBio!.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _buildUserInfoRow('نبذة', _userBio!),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // الإشعارات
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الإشعارات',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'إشعارات التطبيق',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1F2937),
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'تلقي إشعارات حول الفحوصات والتقارير',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: _notificationsEnabled,
                                  onChanged: (value) {
                                    setState(() {
                                      _notificationsEnabled = value;
                                    });
                                  },
                                  activeColor: const Color(0xFFE5AF24),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // اللغة والمظهر
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'اللغة والمظهر',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'اللغة',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1F2937),
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'اختر لغة التطبيق',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                DropdownButton<String>(
                                  value: _selectedLanguage,
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'ar',
                                      child: Text('العربية'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'en',
                                      child: Text('English'),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        _selectedLanguage = value;
                                      });
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'المظهر',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1F2937),
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'اختر مظهر التطبيق',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                DropdownButton<String>(
                                  value: _selectedTheme,
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'light',
                                      child: Text('فاتح'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'dark',
                                      child: Text('داكن'),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        _selectedTheme = value;
                                      });
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // حول التطبيق
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'حول التطبيق',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'إصدار التطبيق',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1F2937),
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'الإصدار 1.0.0',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    // Show about dialog
                                    _showAboutDialog();
                                  },
                                  icon: const Icon(Icons.info_outline),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // زر حفظ التغييرات
                    CustomButton(
                      text: 'حفظ التغييرات',
                      backgroundColor: const Color(0xFFE5AF24),
                      textColor: Colors.white,
                      onPressed: _saveProfile,
                    ),
                    const SizedBox(height: 16),
                    // زر تسجيل الخروج
                    CustomButton(
                      text: 'تسجيل الخروج',
                      backgroundColor: Colors.red,
                      textColor: Colors.white,
                      icon: Icons.logout,
                      onPressed: _logout,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
      // شريط التنقل السفلي
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 10,
        currentIndex: 3,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/home');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/lab');
              break;
            case 2:
              Navigator.pushReplacementNamed(context, '/assistant');
              break;
            case 3:
              Navigator.pushReplacementNamed(context, '/settings');
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.science),
            label: 'المعمل',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.smart_toy),
            label: 'المساعد',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'الإعدادات',
          ),
        ],
        selectedItemColor: const Color(0xFFE5AF24),
        unselectedItemColor: const Color(0xFF6B7280),
      ),
    );
  }

  Widget _buildUserInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF6B7280),
            ),
          ),
        ),
      ],
    );
  }

  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: _userName);
    final emailController = TextEditingController(text: _userEmail);
    final phoneController = TextEditingController(text: _userPhone ?? '');
    final bioController = TextEditingController(text: _userBio ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تعديل الملف الشخصي'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomTextField(
                      label: 'الاسم الكامل',
                      controller: nameController,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'البريد الإلكتروني',
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'رقم الهاتف (اختياري)',
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: bioController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'نبذة عنك (اختياري)',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                      textInputAction: TextInputAction.newline,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _userName = nameController.text;
                    _userEmail = emailController.text;
                    _userPhone = phoneController.text;
                    _userBio = bioController.text;

                    _nameController.text = _userName;
                    _emailController.text = _userEmail;
                    _phoneController.text = _userPhone ?? '';
                    _bioController.text = _userBio ?? '';
                  });
                  Navigator.pop(context);
                  _saveProfile();
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('حول GeoLabPro'),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GeoLabPro - المعمل الجيوتقني الذكي',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'الإصدار: 1.0.0',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'الوصف: تطبيق متكامل لإدارة المختبرات الجيوتقنية',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  '© 2024 GeoLabPro. جميع الحقوق محفوظة',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('إغلاق'),
              ),
            ],
          ),
        );
      },
    );
  }
}
