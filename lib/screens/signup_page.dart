import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Add this import
import 'package:flutter/foundation.dart'; // Add this import for kDebugMode
// Add this import
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';

// شاشة إنشاء حساب جديد
class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final bool _obscurePassword = true;
  final bool _obscureConfirmPassword = true;
  bool _loading = false;
  String _errorMessage = '';

  Future<void> _signup() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _loading = true;
        _errorMessage = '';
      });

      try {
        final supabase = Supabase.instance.client;

        // Check if passwords match
        if (_passwordController.text != _confirmPasswordController.text) {
          setState(() {
            _errorMessage = 'كلمات المرور غير متطابقة';
          });
          return;
        }

        final response = await supabase.auth.signUp(
          email: _emailController.text,
          password: _passwordController.text,
          data: {
            'full_name': _nameController.text,
          },
        );

        if (response.user != null) {
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'تم إنشاء الحساب بنجاح. يرجى التحقق من بريدك الإلكتروني.'),
              backgroundColor: Colors.green,
            ),
          );

          // Navigate to verification page with email parameter
          Navigator.pushReplacementNamed(
            context,
            '/verification',
            arguments: _emailController.text,
          );
        } else if (response.session == null) {
          // User already exists or other auth issue
          setState(() {
            _errorMessage = 'هذا الحساب موجود بالفعل أو هناك مشكلة في التسجيل';
          });
        }
      } on AuthException catch (e) {
        String userMessage = 'حدث خطأ أثناء إنشاء الحساب';

        // Provide more user-friendly error messages
        if (e.message.contains('email')) {
          userMessage = 'البريد الإلكتروني غير صحيح';
        } else if (e.message.contains('password')) {
          userMessage = 'كلمة المرور ضعيفة جداً';
        } else if (e.message.contains('exists')) {
          userMessage = 'هذا الحساب موجود بالفعل';
        } else {
          userMessage = e.message;
        }

        setState(() {
          _errorMessage = userMessage;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userMessage),
            backgroundColor: Colors.red,
          ),
        );
      } catch (e) {
        String userMessage = 'حدث خطأ غير متوقع أثناء إنشاء الحساب';

        // Log the actual error for debugging
        if (kDebugMode) {
          print('Signup error: $e');
        }

        setState(() {
          _errorMessage = userMessage;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userMessage),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF211D11), Color(0xFF3A3422)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 400),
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
              padding: const EdgeInsets.all(32),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFE5AF24), Color(0xFFF4D03F)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_add,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'إنشاء حساب جديد',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'مرحباً بك في GeoLabPro',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    if (_errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _errorMessage,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                    CustomTextField(
                      label: 'الاسم الكامل',
                      controller: _nameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى إدخال الاسم الكامل';
                        }
                        if (value.length < 3) {
                          return 'الاسم يجب أن يكون 3 أحرف على الأقل';
                        }
                        // Additional validation for name format
                        if (!RegExp(r'^[\u0600-\u06FFa-zA-Z\s]+$')
                            .hasMatch(value)) {
                          return 'الاسم يجب أن يحتوي على أحرف فقط';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'البريد الإلكتروني',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى إدخال البريد الإلكتروني';
                        }
                        if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                          return 'يرجى إدخال بريد إلكتروني صحيح';
                        }
                        // Check for reasonable email length
                        if (value.length > 254) {
                          return 'البريد الإلكتروني طويل جداً';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'كلمة المرور',
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى إدخال كلمة المرور';
                        }
                        if (value.length < 6) {
                          return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                        }
                        // Additional password strength validation
                        if (!RegExp(r'^(?=.*[a-zA-Z])(?=.*\d)')
                            .hasMatch(value)) {
                          return 'كلمة المرور يجب أن تحتوي على أحرف وأرقام';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'تأكيد كلمة المرور',
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirmPassword,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى تأكيد كلمة المرور';
                        }
                        if (value != _passwordController.text) {
                          return 'كلمات المرور غير متطابقة';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'إنشاء الحساب',
                      onPressed: _signup,
                      loading: _loading,
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: 'لدي حساب بالفعل',
                      backgroundColor: Colors.transparent,
                      textColor: const Color(0xFFE5AF24),
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
