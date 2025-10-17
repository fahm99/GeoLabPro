import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../widgets/custom_app_bar.dart';
import '../../../widgets/custom_button.dart';
import '../widgets/user_widgets.dart';

// شاشة المساعد الذكي
class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [
    {
      'text':
          'مرحباً! أنا المساعد الذكي لـ GeoLabPro. \n\nأجب فقط عن الأسئلة المتعلقة بالهندسة الجيوتقنية. إذا كان السؤال خارج هذا المجال، قل للمستخدم: السؤال خارج نطاق الهندسة الجيوتقنية.\n\nكيف يمكنني مساعدتك اليوم؟',
      'isUser': false,
    },
  ];
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;
  bool _isSending = false;

  // Gemini API key
  final String _apiKey = 'AIzaSyBnojYoHmLYwKakmTCEMjdhbC6vdlmpUIs';
  final String _apiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'المساعد الذكي',
        actions: [
          IconButton(
            onPressed: () {
              _showClearChatDialog();
            },
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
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
              margin: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final message = _messages[index];
                        if (message['isImage'] == true) {
                          return _buildImageMessage(message['isUser']);
                        }
                        return _buildMessageBubble(
                          text: message['text'],
                          isUser: message['isUser'],
                        );
                      },
                    ),
                  ),
                  if (_isSending)
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFFE5AF24)),
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'المساعد يكتب...',
                            style: TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_selectedImage != null)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F9FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFBAE6FD)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.image,
                            color: Color(0xFF0EA5E9),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'صورة محددة للإرسال',
                              style: TextStyle(
                                color: Color(0xFF0EA5E9),
                                fontSize: 14,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _selectedImage = null;
                              });
                            },
                            icon: const Icon(
                              Icons.close,
                              color: Color(0xFF0EA5E9),
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: _showFilePickerOptions,
                              icon: const Icon(Icons.attach_file),
                              style: IconButton.styleFrom(
                                backgroundColor: const Color(0xFFF3F4F6),
                                foregroundColor: const Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                      color: const Color(0xFFE5E7EB)),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _messageController,
                                        decoration: const InputDecoration(
                                          hintText: 'اكتب سؤالك هنا...',
                                          border: InputBorder.none,
                                          contentPadding: EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 12),
                                        ),
                                        maxLines: null,
                                        textInputAction:
                                            TextInputAction.newline,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: _sendMessage,
                                      icon: const Icon(Icons.send),
                                      style: IconButton.styleFrom(
                                        foregroundColor:
                                            const Color(0xFFE5AF24),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildQuickReply('شرح فحص التربة'),
                              const SizedBox(width: 8),
                              _buildQuickReply('حساب قدرة التحمل'),
                              const SizedBox(width: 8),
                              _buildQuickReply('معايير الخرسانة'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      // شريط التنقل السفلي
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 10,
        currentIndex: 2,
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

  Widget _buildMessageBubble({
    required String text,
    required bool isUser,
  }) {
    return MessageBubble(
      text: text,
      isUser: isUser,
    );
  }

  Widget _buildImageMessage(bool isUser) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFFDBEAFE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.smart_toy,
                color: Color(0xFF2563EB),
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color:
                    isUser ? const Color(0xFFE5AF24) : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(16).copyWith(
                  bottomRight: isUser
                      ? const Radius.circular(4)
                      : const Radius.circular(16),
                  bottomLeft: isUser
                      ? const Radius.circular(4)
                      : const Radius.circular(16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                      image: _selectedImage != null
                          ? DecorationImage(
                              image: FileImage(File(_selectedImage!.path)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _selectedImage == null
                        ? const Icon(
                            Icons.image,
                            color: Colors.grey,
                            size: 50,
                          )
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isUser ? 'الصورة المرفوعة' : 'الصورة المُحلَّلة',
                    style: TextStyle(
                      color: isUser
                          ? const Color(0xFF211D11)
                          : const Color(0xFF1F2937),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFFFDE68A),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person,
                color: Color(0xFFB45309),
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickReply(String text) {
    return QuickReply(
      text: text,
      onPressed: () {
        _messageController.text = text;
        _sendMessage();
      },
    );
  }

  void _showFilePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'اختر نوع الملف',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildFileOption(
                      icon: Icons.image,
                      label: 'صورة',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage();
                      },
                    ),
                    _buildFileOption(
                      icon: Icons.picture_as_pdf,
                      label: 'PDF',
                      onTap: () {
                        Navigator.pop(context);
                        _showNotImplementedDialog('PDF');
                      },
                    ),
                    _buildFileOption(
                      icon: Icons.description,
                      label: 'مستند',
                      onTap: () {
                        Navigator.pop(context);
                        _showNotImplementedDialog('مستند');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                CustomButton(
                  text: 'إلغاء',
                  backgroundColor: Colors.transparent,
                  textColor: const Color(0xFF6B7280),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFileOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF6B7280),
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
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

  void _showNotImplementedDialog(String fileType) {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('قيد التطوير'),
            content:
                Text('دعم ملفات $fileType قيد التطوير وسيكون متاحاً قريباً'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('موافق'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<String?> _encodeImageToBase64(String imagePath) async {
    try {
      final bytes = await File(imagePath).readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      if (kDebugMode) {
        print('Error encoding image: $e');
      }
      return null;
    }
  }

  // دالة للاتصال بـ Gemini API
  Future<Map<String, dynamic>?> _callGeminiAPI(String message,
      {String? imageBase64}) async {
    try {
      // إعداد الرسائل للـ API
      final List<Map<String, dynamic>> contents = [
        {
          "parts": [
            {
              "text":
                  "أنت مساعد ذكي متخصص في الهندسة الجيوتقنية. أجب فقط عن الأسئلة المتعلقة بالهندسة الجيوتقنية. إذا كان السؤال خارج هذا المجال، قل للمستخدم: السؤال خارج نطاق الهندسة الجيوتقنية.\n\nالسؤال: $message"
            }
          ]
        }
      ];

      // إعداد جسم الطلب
      final Map<String, dynamic> requestBody = {
        "contents": contents,
        "generationConfig": {
          "temperature": 0.7,
          "maxOutputTokens": 1000,
        }
      };

      // إرسال الطلب إلى Gemini API
      final response = await http.post(
        Uri.parse('$_apiUrl?key=$_apiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      // التحقق من الاستجابة
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData;
      } else {
        if (kDebugMode) {
          print('Gemini API Error: ${response.statusCode} - ${response.body}');
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Exception calling Gemini API: $e');
      }
      return null;
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty && _selectedImage == null) return;

    setState(() {
      _isSending = true;
    });

    // Add user message to UI
    setState(() {
      if (_selectedImage != null) {
        _messages.add({
          'text': 'صورة مرفوعة',
          'isUser': true,
          'isImage': true,
        });
      }

      if (text.isNotEmpty) {
        _messages.add({
          'text': text,
          'isUser': true,
        });
      }

      _messageController.clear();
    });

    _scrollToBottom();

    try {
      String? imageBase64;
      if (_selectedImage != null) {
        imageBase64 = await _encodeImageToBase64(_selectedImage!.path);
      }

      // استدعاء Gemini API
      final response = await _callGeminiAPI(
        text.isNotEmpty ? text : 'تحليل الصورة المرفوعة',
        imageBase64: imageBase64,
      );

      if (response != null &&
          response['candidates'] != null &&
          response['candidates'].isNotEmpty) {
        final content =
            response['candidates'][0]['content']['parts'][0]['text'];
        setState(() {
          _messages.add({
            'text': content,
            'isUser': false,
          });
        });
      } else {
        setState(() {
          _messages.add({
            'text': 'عذراً، لم أتمكن من معالجة طلبك. حاول مرة أخرى لاحقاً.',
            'isUser': false,
          });
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({
          'text':
              'حدث خطأ أثناء التواصل مع المساعد الذكي. حاول مرة أخرى لاحقاً.',
          'isUser': false,
        });
      });
    } finally {
      setState(() {
        _isSending = false;
        _selectedImage = null;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showClearChatDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('مسح المحادثة'),
            content: const Text('هل أنت متأكد من مسح المحادثة؟'),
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
                    _messages.clear();
                    _messages.add({
                      'text':
                          'مرحباً! أنا المساعد الذكي لـ GeoLabPro. \n\nأجب فقط عن الأسئلة المتعلقة بالهندسة الجيوتقنية. إذا كان السؤال خارج هذا المجال، قل للمستخدم: السؤال خارج نطاق الهندسة الجيوتقنية.\n\nكيف يمكنني مساعدتك اليوم؟',
                      'isUser': false,
                    });
                  });
                  Navigator.pop(context);
                },
                child: const Text('مسح'),
              ),
            ],
          ),
        );
      },
    );
  }
}
