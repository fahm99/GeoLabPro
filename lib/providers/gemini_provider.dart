import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/gemini_config_model.dart'; // Updated import
import '../models/chat_message_model.dart';
import 'supabase_provider.dart';

class GeminiProvider with ChangeNotifier {
  String? _apiKey;
  String _modelName = 'gemini-pro'; // Updated model name for Gemini
  List<ChatMessageModel> _chatHistory = [];
  bool _loading = false;
  String _errorMessage = '';

  String? get apiKey => _apiKey;
  String get modelName => _modelName;
  List<ChatMessageModel> get chatHistory => _chatHistory;
  bool get loading => _loading;
  String get errorMessage => _errorMessage;

  Future<void> initialize() async {
    await fetchGeminiConfig();
  }

  Future<void> fetchGeminiConfig() async {
    try {
      final response = await Supabase.instance.client
          .from('gemini_config') // Updated table name
          .select()
          .eq('is_active', true)
          .limit(1)
          .single();

      final config = GeminiConfigModel.fromJson(response); // Updated model name
      _apiKey = config.apiKey;
      _modelName = config.modelName;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error setting Gemini config: $e');
      }
    }
  }

  Future<bool> updateGeminiConfig(Map<String, dynamic> data) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Check if config exists
      final existingConfig =
          await Supabase.instance.client.from('gemini_config').select().limit(1); // Updated table name

      if (existingConfig.isNotEmpty) {
        // Update existing config
        await Supabase.instance.client
            .from('gemini_config') // Updated table name
            .update(data)
            .eq('id', existingConfig.first['id']);
      } else {
        // Create new config
        await Supabase.instance.client.from('gemini_config').insert(data); // Updated table name
      }

      // For Gemini, we'll just update our local variables
      if (data.containsKey('api_key')) {
        _apiKey = data['api_key'] as String?;
      }
      if (data.containsKey('model_name')) {
        _modelName = data['model_name'] as String;
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update Gemini config: $e';
      if (kDebugMode) {
        print('Error updating Gemini config: $e');
      }
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> setDefaultApiKey() async {
    // Set the provided API key as default if no key is configured
    if (_apiKey == null) {
      await updateGeminiConfig({
        'api_key': 'AIzaSyBnojYoHmLYwKakmTCEMjdhbC6vdlmpUIs',
        'model_name': 'gemini-pro',
        'is_active': true,
      });
    }
  }

  Future<String?> sendMessage(String message, {String? imageUrl}) async {
    if (_apiKey == null) {
      _errorMessage = 'Gemini API key not configured';
      notifyListeners();
      return null;
    }

    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Add user message to chat history
      final userMessage = ChatMessageModel(
        id: '',
        userId: Supabase.instance.client.auth.currentSession?.user.id,
        message: message,
        isUser: true,
        imageUrl: imageUrl,
        createdAt: DateTime.now(),
      );
      _chatHistory.add(userMessage);

      // Prepend instruction to ensure responses are only about geotechnical engineering
      final prefixedMessage =
          "أجب فقط عن الأسئلة المتعلقة بالهندسة الجيوتقنية. إذا كان السؤال خارج هذا المجال، قل للمستخدم: السؤال خارج نطاق الهندسة الجيوتقنية.\n\nالسؤال: $message";

      // Prepare the request body for Gemini API
      final requestBody = {
        'contents': [
          {
            'parts': [
              {'text': prefixedMessage}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.7,
          'maxOutputTokens': 1000,
        }
      };

      // Make the API request to Gemini
      final response = await http.post(
        Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$_modelName:generateContent?key=$_apiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // Check if we have a valid response
        if (responseData['candidates'] != null &&
            responseData['candidates'].isNotEmpty &&
            responseData['candidates'][0]['content'] != null) {
          final aiResponse = responseData['candidates'][0]['content']['parts'][0]['text'];

          // Add AI response to chat history
          final aiMessage = ChatMessageModel(
            id: '',
            userId: null,
            message: aiResponse,
            isUser: false,
            createdAt: DateTime.now(),
          );
          _chatHistory.add(aiMessage);

          notifyListeners();
          return aiResponse;
        } else {
          _errorMessage = 'Invalid response from Gemini API: ${response.body}';
          return null;
        }
      } else {
        _errorMessage =
            'Failed to get response from Gemini: ${response.statusCode} - ${response.body}';
        if (kDebugMode) {
          print('Gemini API error: ${response.statusCode} - ${response.body}');
        }
        return null;
      }
    } catch (e) {
      _errorMessage = 'Failed to send message to Gemini: $e';
      if (kDebugMode) {
        print('Error sending message to Gemini: $e');
        // Print stack trace for better debugging
        print('Stack trace: ${StackTrace.current}');
      }
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchChatHistory({String? userId}) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Check if Supabase is initialized
      if (!SupabaseProvider().hasSupabase) {
        return;
      }

      var query = Supabase.instance.client
          .from('chat_messages')
          .select()
          .order('created_at', ascending: true);

      if (userId != null) {
        final response = await Supabase.instance.client
            .from('chat_messages')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: true);

        _chatHistory =
            response.map((data) => ChatMessageModel.fromJson(data)).toList();
      } else {
        final response = await query;
        _chatHistory =
            response.map((data) => ChatMessageModel.fromJson(data)).toList();
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch chat history: $e';
      if (kDebugMode) {
        print('Error fetching chat history: $e');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> saveChatMessage(ChatMessageModel message) async {
    try {
      // Check if Supabase is initialized
      if (!SupabaseProvider().hasSupabase) {
        return false;
      }

      final data = {
        'user_id': message.userId,
        'message': message.message,
        'is_user': message.isUser,
        'image_url': message.imageUrl,
      };

      await Supabase.instance.client.from('chat_messages').insert(data);

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error saving chat message: $e');
      }
      return false;
    }
  }

  void clearChatHistory() {
    _chatHistory.clear();
    notifyListeners();
  }
}