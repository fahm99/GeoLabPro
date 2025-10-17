import 'package:flutter/material.dart';
import 'package:GeoLabPro/admin/components/standard_card.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'admin_settings_page.dart';
import 'standards_list_page.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool isSidebarCollapsed = false;
  String currentPage = 'dashboard'; // Changed default to dashboard
  String userRole =
      'admin'; // Set to admin since this screen is only accessible to admins

  final List<Map<String, dynamic>> sidebarItems = [
    {'icon': Icons.home, 'title': 'الرئيسية', 'page': 'dashboard'},
    {'icon': Icons.book, 'title': 'المعايير', 'page': 'standards'},
    {'icon': Icons.settings, 'title': 'الإعدادات', 'page': 'settings'},
  ];

  // Remove the static statCards and replace with dynamic data
  Map<String, dynamic> statsData = {
    'totalStandards': 0,
    'totalTests': 0,
    'totalUsers': 0,
    'totalReports': 0,
  };

  bool statsLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStatsData();
  }

  Future<void> _fetchStatsData() async {
    setState(() {
      statsLoading = true;
    });

    try {
      // Fetch total standards count
      final List<Map<String, dynamic>> standardsCountResponse =
          await Supabase.instance.client.from('standards').select('id');

      // Fetch total tests count
      final List<Map<String, dynamic>> testsCountResponse =
          await Supabase.instance.client.from('tests').select('id');

      // Fetch total users count
      final List<Map<String, dynamic>> usersCountResponse =
          await Supabase.instance.client.from('users').select('id');

      // Fetch total reports count
      final List<Map<String, dynamic>> reportsCountResponse =
          await Supabase.instance.client.from('reports').select('id');

      setState(() {
        statsData = {
          'totalStandards': standardsCountResponse.length,
          'totalTests': testsCountResponse.length,
          'totalUsers': usersCountResponse.length,
          'totalReports': reportsCountResponse.length,
        };
        statsLoading = false;
      });
    } catch (e) {
      print('Error fetching stats: $e');
      setState(() {
        statsLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _buildCurrentPage(),
            ),
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        gradient:
            LinearGradient(colors: [Color(0xFF211d11), Color(0xFF3a3422)]),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              setState(() {
                isSidebarCollapsed = !isSidebarCollapsed;
              });
            },
            icon: const Icon(
              Icons.menu,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              _getPageTitle(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 16),
          Stack(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.notifications,
                  color: Colors.white,
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      '3',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF211d11),
      ),
      child: BottomNavigationBar(
        backgroundColor: const Color(0xFF211d11),
        selectedItemColor: const Color(0xFFe5af24),
        unselectedItemColor: Colors.white,
        currentIndex: _getCurrentIndex(),
        onTap: (index) {
          setState(() {
            currentPage = sidebarItems[index]['page'];
          });
        },
        items: sidebarItems.map((item) {
          return BottomNavigationBarItem(
            icon: Icon(item['icon']),
            label: item['title'],
          );
        }).toList(),
      ),
    );
  }

  int _getCurrentIndex() {
    for (int i = 0; i < sidebarItems.length; i++) {
      if (sidebarItems[i]['page'] == currentPage) {
        return i;
      }
    }
    return 0;
  }

  String _getPageTitle() {
    switch (currentPage) {
      case 'dashboard':
        return 'لوحة التحكم';
      case 'standards':
        return 'المعايير الفنية';
      case 'settings':
        return 'الإعدادات';
      default:
        return 'GeoLabPro';
    }
  }

  Widget _buildCurrentPage() {
    switch (currentPage) {
      case 'dashboard':
        return _buildDashboardPage();
      case 'standards':
        return _buildStandardsPage();
      case 'settings':
        return _buildSettingsPage();
      default:
        return _buildStandardsPage();
    }
  }

  Widget _buildDashboardPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(
              'مرحباً بك في لوحة التحكم', 'إدارة نظام GeoLabPro من مكان واحد'),
          const SizedBox(height: 24),
          _buildStatsCard(),
          const SizedBox(height: 24),
          _buildRecentStandards(),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE5AF24),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'الإحصائيات',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          statsLoading
              ? const Center(child: CircularProgressIndicator())
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      title: 'المعايير',
                      value: statsData['totalStandards'].toString(),
                      icon: Icons.book,
                      color: const Color(0xFF5b21b6),
                    ),
                    _buildStatItem(
                      title: 'الاختبارات',
                      value: statsData['totalTests'].toString(),
                      icon: Icons.science,
                      color: const Color(0xFF0d9488),
                    ),
                    _buildStatItem(
                      title: 'المستخدمون',
                      value: statsData['totalUsers'].toString(),
                      icon: Icons.group,
                      color: const Color(0xFFe5af24),
                    ),
                    _buildStatItem(
                      title: 'التقارير',
                      value: statsData['totalReports'].toString(),
                      icon: Icons.description,
                      color: const Color(0xFFc026d3),
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildStandardsPage() {
    return const StandardsListPage();
  }

  Widget _buildSettingsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader('إعدادات النظام', 'تكوين إعدادات النظام والتطبيقات'),
          const SizedBox(height: 24),
          _buildSettingsContent(),
        ],
      ),
    );
  }

  Widget _buildPageHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentStandards() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'المعايير الحديثة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    currentPage = 'standards';
                  });
                },
                child: const Text(
                  'عرض الكل',
                  style: TextStyle(
                    color: Color(0xFF3B82F6),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _fetchRecentStandards(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Text('لا توجد معايير متاحة');
              } else {
                return Column(
                  children: snapshot.data!.map((standard) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: StandardCard(standard: standard),
                    );
                  }).toList(),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchRecentStandards() async {
    try {
      final response = await Supabase.instance.client
          .from('standards')
          .select('*')
          .order('created_at', ascending: false)
          .limit(5);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to load standards: $e');
    }
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSettingsContent() {
    return _buildCard(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('الملف الشخصي'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Navigate to admin profile page
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminSettingsPage(),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('الإشعارات'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Navigate to notifications
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('اللغة'),
            trailing: const Text('العربية'),
            onTap: () {
              // Change language
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('حول التطبيق'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Show about
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title:
                const Text('تسجيل الخروج', style: TextStyle(color: Colors.red)),
            onTap: () async {
              // Show logout confirmation dialog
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
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                        context, '/login', (route) => false);
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('حدث خطأ أثناء تسجيل الخروج'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
