import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../providers/user_provider.dart';
import '../../../models/user_profile_model.dart';
import '../../../widgets/custom_app_bar.dart';
import '../../repository/user_activity_repository.dart';
import '../../../widgets/test_card.dart';

// الشاشة الرئيسية
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _userName = 'مستخدم';
  bool _loading = true;
  Map<String, dynamic>? _lastActivity;
  Map<String, dynamic>? _lastReport;
  Map<String, int> _testCounts = <String, int>{};

  late UserActivityRepository _userActivityRepository;

  UserProfileModel? get _userProfile =>
      context.read<UserProvider>().userProfile;

  @override
  void initState() {
    super.initState();
    _userActivityRepository = UserActivityRepository(Supabase.instance.client);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
    });
  }

  Future<void> _loadUserData() async {
    try {
      final userProvider = context.read<UserProvider>();
      final session = Supabase.instance.client.auth.currentSession;

      if (session != null) {
        await userProvider.fetchUser(session.user.id);
        if (userProvider.user != null) {
          setState(() {
            _userName = userProvider.user!.fullName;
          });

          // Fetch user activity data
          await _fetchUserActivityData(session.user.id);
        }
      } else {
        setState(() {
          _userName = 'زائر';
        });
      }
    } catch (e) {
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

  String _getTestCountText(String material) {
    final count = _testCounts[material] ?? 0;

    if (count == 0) {
      return 'لا توجد فحوصات';
    } else if (count == 1) {
      return 'فحص واحد';
    } else if (count == 2) {
      return 'فحوصات';
    } else {
      return '$count فحص';
    }
  }

  Future<void> _fetchUserActivityData(String userId) async {
    try {
      // Fetch last activity
      _lastActivity = await _userActivityRepository.getUserLastActivity(userId);

      // Fetch last report
      _lastReport = await _userActivityRepository.getUserLastReport(userId);

      // Fetch test counts by material
      _testCounts =
          (await _userActivityRepository.getTestCountsByMaterial(userId))
              .cast<String, int>();

      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء تحميل بيانات النشاط'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getLastActivityText() {
    if (_lastActivity == null) {
      return 'لا توجد أنشطة حتى الآن';
    }

    // Calculate time difference
    final createdAt = DateTime.parse(_lastActivity!['created_at']);
    final difference = DateTime.now().difference(createdAt);

    String timeAgo;
    if (difference.inHours < 1) {
      timeAgo = 'قبل ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      timeAgo = 'قبل ${difference.inHours} ساعة';
    } else {
      timeAgo = 'قبل ${difference.inDays} يوم';
    }

    // Get test name if available
    String testName = 'فحص';
    if (_lastActivity!['test'] != null &&
        _lastActivity!['test']['name'] != null) {
      testName = _lastActivity!['test']['name'];
    }

    return 'آخر نشاط: $testName $timeAgo';
  }

  Widget _buildTestCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String count,
  }) {
    return TestCard(
      icon: icon,
      iconColor: iconColor,
      title: title,
      count: count,
    );
  }

  Widget _buildLastReportContent() {
    if (_lastReport == null) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'لا توجد تقارير حتى الآن',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: 4),
          Text(
            'ابدأ بإجراء فحص جديد',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      );
    }

    // Get report data
    final title = _lastReport!['title'] ?? 'تقرير غير مسمى';
    final projectName = _lastReport!['project_name'] ?? 'مشروع غير محدد';

    // Calculate time difference
    final createdAt = DateTime.parse(_lastReport!['created_at']);
    final difference = DateTime.now().difference(createdAt);

    String timeAgo;
    if (difference.inHours < 1) {
      timeAgo = 'قبل ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      timeAgo = 'قبل ${difference.inHours} ساعة';
    } else {
      timeAgo = 'قبل ${difference.inDays} يوم';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'الموقع: $projectName',
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          timeAgo,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF9CA3AF),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'الرئيسية',
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/notifications');
                },
                icon: const Icon(Icons.notifications),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      '3',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
            icon: CircleAvatar(
              backgroundImage: _userProfile?.avatarUrl != null
                  ? NetworkImage(_userProfile!.avatarUrl!)
                  : const AssetImage('assets/images/default_avatar.png')
                      as ImageProvider,
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // بطاقة الترحيب
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE5AF24), Color(0xFFF4D03F)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'مرحباً بك، $_userName',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _getLastActivityText(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFFFFF9E6),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        CircleAvatar(
                          radius: 40,
                          backgroundImage: _userProfile?.avatarUrl != null
                              ? NetworkImage(_userProfile!.avatarUrl!)
                              : const AssetImage(
                                      'assets/images/default_avatar.png')
                                  as ImageProvider,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // آخر تقرير
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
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
                          'آخر تقرير',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: const Color(0xFFDBEAFE),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.terrain,
                                color: Color(0xFF2563EB),
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildLastReportContent(),
                            ),
                            const Icon(
                              Icons.arrow_back_ios,
                              color: Color(0xFF2563EB),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // أحدث الفحوصات
                  const Text(
                    'أحدث الفحوصات',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildTestCard(
                        icon: Icons.cable,
                        iconColor: Colors.green,
                        title: 'خرسانة',
                        count: _getTestCountText('concrete'),
                      ),
                      _buildTestCard(
                        icon: Icons.add_road,
                        iconColor: Colors.yellow.shade700,
                        title: 'أسفلت',
                        count: _getTestCountText('asphalt'),
                      ),
                      _buildTestCard(
                        icon: Icons.diamond,
                        iconColor: Colors.orange,
                        title: 'ركام',
                        count: _getTestCountText('aggregate'),
                      ),
                      _buildTestCard(
                        icon: Icons.layers,
                        iconColor: Colors.red,
                        title: 'تربة',
                        count: _getTestCountText('soil'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // أحدث المعايير والأدوات

                  const SizedBox(height: 24),
                  // معيار مميز اليوم

                  const SizedBox(height: 100),
                ],
              ),
            ),
      // زر المساعد الذكي العائم
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/assistant');
        },
        backgroundColor: const Color(0xFFE5AF24),
        child: const Icon(Icons.smart_toy),
      ),
      // شريط التنقل السفلي
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 10,
        currentIndex: 0,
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
}
