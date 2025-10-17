import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../providers/reports_provider.dart';
import '../../providers/tests_provider.dart';
import '../../providers/standards_provider.dart';
import '../../providers/tools_provider.dart';
import '../../models/report_model.dart';
import '../../models/test_model.dart';
import '../../models/tool_model.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_button.dart';
import '../widgets/user_widgets.dart';

// شاشة المعمل
class LabPage extends StatefulWidget {
  const LabPage({super.key});

  @override
  State<LabPage> createState() => _LabPageState();
}

class _LabPageState extends State<LabPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'المعمل',
        actions: [
          IconButton(
            onPressed: () {
              _showFilterDialog();
            },
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: Column(
        children: [
          // تبويبات المعمل
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              indicatorColor: const Color(0xFFE5AF24),
              labelColor: const Color(0xFFE5AF24),
              unselectedLabelColor: const Color(0xFF6B7280),
              tabs: const [
                Tab(text: 'الفحوصات المعملية'),
                Tab(text: 'المعايير الفنية'),
                Tab(text: 'الأدوات الذكية'),
                Tab(text: 'التقارير المحفوظة'),
              ],
            ),
          ),
          // محتوى التبويبات
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // تبويب الفحوصات المعملية
                _buildTestsTab(),
                // تبويب المعايير الفنية
                _buildStandardsTab(),
                // تبويب الأدوات الذكية
                _buildToolsTab(),
                // تبويب التقارير المحفوظة
                _buildReportsTab(),
              ],
            ),
          ),
        ],
      ),
      // شريط التنقل السفلي
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 10,
        currentIndex: 1,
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

  Widget _buildTestsTab() {
    return Consumer<TestsProvider>(
      builder: (context, testsProvider, child) {
        // Fetch tests when the tab is built
        if (testsProvider.tests.isEmpty && !testsProvider.loading) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            testsProvider.fetchTests();
          });
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'اختر مادة للفحص',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 16),
              if (testsProvider.loading)
                const Center(child: CircularProgressIndicator())
              else
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: _buildMaterialCards(testsProvider.tests),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildMaterialCards(List<TestModel> tests) {
    // Group tests by material
    final materialGroups = <String, List<TestModel>>{};

    for (var test in tests) {
      if (test.status == 'active') {
        // Only show active tests
        final material = test.material;
        if (!materialGroups.containsKey(material)) {
          materialGroups[material] = [];
        }
        materialGroups[material]!.add(test);
      }
    }

    // Define material display info
    final materialInfo = {
      'soil': {'title': 'تربة', 'icon': Icons.layers, 'color': Colors.red},
      'aggregate': {
        'title': 'ركام',
        'icon': Icons.diamond,
        'color': Colors.orange
      },
      'asphalt': {
        'title': 'أسفلت',
        'icon': Icons.add_road,
        'color': Colors.yellow.shade700
      },
      'concrete': {
        'title': 'خرسانة',
        'icon': Icons.cable,
        'color': Colors.green
      },
    };

    // Create material cards
    final cards = <Widget>[];

    materialInfo.forEach((material, info) {
      if (materialGroups.containsKey(material)) {
        final testCount = materialGroups[material]!.length;
        final countText =
            testCount == 1 ? 'فحص واحد متاح' : '$testCount فحص متاح';

        cards.add(
          _buildMaterialCard(
            icon: info['icon'] as IconData,
            iconColor: info['color'] as Color,
            title: info['title'] as String,
            count: countText,
            onTap: () {
              _showMaterialTestsDialog(
                  info['title'] as String, materialGroups[material]!);
            },
          ),
        );
      }
    });

    return cards;
  }

  Widget _buildMaterialCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String count,
    required VoidCallback onTap,
  }) {
    return MaterialCard(
      icon: icon,
      iconColor: iconColor,
      title: title,
      count: count,
      onTap: onTap,
    );
  }

  void _showMaterialTestsDialog(String material, List<TestModel> tests) {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(
              'فحوصات $material',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView(
                shrinkWrap: true,
                children: [
                  ...tests.map((test) {
                    return Column(
                      children: [
                        _buildTestItem(
                          title: test.name,
                          icon: _getTestIcon(test.name),
                          iconColor: Colors.red,
                          steps: test.steps.length,
                          onTap: () {
                            Navigator.pop(context);
                            _showTestDetailsDialog(test);
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                    );
                  }),
                ],
              ),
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

  IconData _getTestIcon(String testName) {
    // Map test names to appropriate icons
    if (testName.contains('تحمل') || testName.contains('_strength')) {
      return Icons.scale;
    } else if (testName.contains('ترديد') || testName.contains('gradation')) {
      return Icons.grain;
    } else if (testName.contains('رطوبة') || testName.contains('moisture')) {
      return Icons.water_drop;
    } else if (testName.contains('ضغط') || testName.contains('compression')) {
      return Icons.compress;
    } else {
      return Icons.science;
    }
  }

  Widget _buildTestItem({
    required String title,
    required IconData icon,
    required Color iconColor,
    required int steps,
    required VoidCallback onTap,
  }) {
    return TestItem(
      title: title,
      icon: icon,
      iconColor: iconColor,
      steps: steps,
      onTap: onTap,
    );
  }

  void _showTestDetailsDialog(TestModel test) {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(
              test.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView(
                shrinkWrap: true,
                children: [
                  const Text(
                    'خطوات الفحص:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...test.steps.map((step) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFDE68A),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${step.step}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFB45309),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              step.description,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF4B5563),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                  const Text(
                    'أدخل القيم:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...test.inputs.map((input) {
                    return Column(
                      children: [
                        _buildInputField('${input.name} (${input.unit})'),
                        const SizedBox(height: 12),
                      ],
                    );
                  }),
                  CustomButton(
                    text: 'تحليل النتائج',
                    onPressed: () {
                      Navigator.pop(context);
                      _showTestResultsDialog(test.name, test);
                    },
                  ),
                ],
              ),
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

  Widget _buildInputField(String label) {
    return InputField(
      label: label,
      keyboardType: TextInputType.number,
    );
  }

  void _showTestResultsDialog(String testTitle, TestModel test) {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(
              'نتائج $testTitle',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Container(
              width: double.maxFinite,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1F2937), Color(0xFF111827)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'نتائج التحليل:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFDE68A),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // In a real implementation, these would be calculated based on the test inputs
                  _buildResultItem('الكثافة (جم/سم³)', '1.85'),
                  const SizedBox(height: 12),
                  _buildResultItem('الرطوبة (%)', '12.5'),
                  const SizedBox(height: 12),
                  _buildResultItem('قدرة التحمل (كجم/سم³)', '1.48'),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'حفظ',
                          backgroundColor: Colors.blue,
                          textColor: Colors.white,
                          onPressed: () {
                            Navigator.pop(context);
                            _saveTestReport(context, testTitle, test);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomButton(
                          text: 'تصدير PDF',
                          backgroundColor: Colors.grey.shade200,
                          textColor: Colors.grey.shade700,
                          onPressed: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'قيد التطوير - سيتم إضافة ميزة التصدير قريباً'),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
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

  void _saveTestReport(
      BuildContext context, String testTitle, TestModel test) async {
    // Show dialog to collect project and location data
    final result = await _showProjectLocationDialog(context);

    if (result == null) return; // User cancelled

    final projectName = result['projectName'];
    final location = result['location'];

    try {
      // Get current user
      final userId = Supabase.instance.client.auth.currentSession?.user.id;
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('يجب تسجيل الدخول أولاً'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Get reports provider
      final reportsProvider =
          Provider.of<ReportsProvider>(context, listen: false);

      // In a real implementation, we would collect the actual input values from the form
      // For now, we'll use placeholder values

      // Create report data
      final reportData = {
        'title': 'تقرير $testTitle',
        'test_id': test.id,
        'user_id': userId,
        'project_name': projectName,
        'location': location,
        'data': {
          'density': 1.85, // This should be calculated from user inputs
          'moisture': 12.5, // This should be calculated from user inputs
          'bearing_capacity':
              1.48, // This should be calculated from user inputs
        },
        'status': 'completed',
      };

      // Create report
      final report = await reportsProvider.createReport(reportData);

      if (report != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ التقرير بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('فشل في حفظ التقرير'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<Map<String, String>?> _showProjectLocationDialog(
      BuildContext context) async {
    final projectNameController = TextEditingController();
    final locationController = TextEditingController();

    return showDialog<Map<String, String>>(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text(
              'معلومات المشروع',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: projectNameController,
                    decoration: const InputDecoration(
                      labelText: 'اسم المشروع',
                      hintText: 'أدخل اسم المشروع',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(
                      labelText: 'الموقع',
                      hintText: 'أدخل موقع المشروع',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Cancel
                },
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context, {
                    'projectName': projectNameController.text,
                    'location': locationController.text,
                  }); // Save
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResultItem(String label, String value) {
    return ResultItem(
      label: label,
      value: value,
    );
  }

  Widget _buildStandardsTab() {
    return Consumer<StandardsProvider>(
      builder: (context, standardsProvider, child) {
        // Fetch standards when the tab is built
        if (standardsProvider.standards.isEmpty && !standardsProvider.loading) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            standardsProvider.fetchStandards();
            // Fetch user favorites
            standardsProvider.fetchUserFavorites();
          });
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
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
                    const Icon(Icons.search, color: Color(0xFF9CA3AF)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          hintText: 'ابحث عن معيار...',
                          border: InputBorder.none,
                        ),
                        onChanged: (value) {
                          // In a real implementation, this would filter the standards list
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'المعايير الفنية',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 16),
              if (standardsProvider.loading)
                const Center(child: CircularProgressIndicator())
              else if (standardsProvider.standards.isEmpty)
                const Center(
                  child: Text(
                    'لا توجد معايير متاحة',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                )
              else
                ListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    ...standardsProvider.activeStandards.map((standard) {
                      return Column(
                        children: [
                          StandardItem(
                            standard: standard,
                            onFavoriteTap: () {
                              // Toggle favorite status
                              standardsProvider.toggleFavorite(
                                standard.id,
                                !standard.isFavorite,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    !standard.isFavorite
                                        ? 'تمت إضافة المعيار إلى المفضلة'
                                        : 'تمت إزالة المعيار من المفضلة',
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                        ],
                      );
                    }),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildToolsTab() {
    return Consumer<ToolsProvider>(
      builder: (context, toolsProvider, child) {
        // Initialize tools when the tab is built
        if (toolsProvider.tools.isEmpty && !toolsProvider.loading) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            toolsProvider.initializeTools();
          });
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'الأدوات الحسابية',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 16),
              if (toolsProvider.loading)
                const Center(child: CircularProgressIndicator())
              else if (toolsProvider.tools.isEmpty)
                const Center(
                  child: Text(
                    'لا توجد أدوات متاحة',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                )
              else
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    ...toolsProvider.tools.map((tool) {
                      return _buildToolCard(
                        icon: tool.icon,
                        iconColor: tool.iconColor,
                        title: tool.name,
                        onTap: () {
                          _showToolDialog(tool as String);
                        },
                      );
                    }),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildToolCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return ToolCard(
      icon: icon,
      iconColor: iconColor,
      title: title,
      onTap: onTap,
    );
  }

  void _showToolDialog(String toolTitle) {
    // This is for backward compatibility with hardcoded tools
    // In a real implementation, we would look up the tool by title
    final toolsProvider = Provider.of<ToolsProvider>(context, listen: false);
    ToolModel? tool;

    // Try to find the tool by name
    try {
      tool = toolsProvider.tools.firstWhere((t) => t.name == toolTitle);
    } catch (e) {
      // If not found, create a basic tool model
      tool = ToolModel(
        id: toolTitle.replaceAll(' ', '_').toLowerCase(),
        name: toolTitle,
        description: 'أداة حسابية',
        icon: Icons.calculate,
        iconColor: Colors.blue,
        inputs: [
          ToolInput(id: 'input1', label: 'مدخل 1', unit: '', type: 'number'),
          ToolInput(id: 'input2', label: 'مدخل 2', unit: '', type: 'number'),
        ],
        outputs: [
          ToolOutput(
              id: 'output1',
              label: 'النتيجة 1',
              unit: '',
              description: 'نتيجة الحساب'),
        ],
      );
    }

    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(
              toolTitle,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView(
                shrinkWrap: true,
                children: [
                  ...tool!.inputs.map((input) {
                    return Column(
                      children: [
                        _buildInputField('${input.label} (${input.unit})'),
                        const SizedBox(height: 12),
                      ],
                    );
                  }).toList(),
                  CustomButton(
                    text: 'احسب النتيجة',
                    onPressed: () {
                      Navigator.pop(context);
                      _showToolResultsDialog(tool!);
                    },
                  ),
                ],
              ),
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

  void _showToolResultsDialog(ToolModel tool) {
    // In a real implementation, we would calculate the actual results
    // For now, we'll use placeholder values
    final toolsProvider = Provider.of<ToolsProvider>(context, listen: false);
    final results = toolsProvider.calculateToolResult(tool, {});

    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(
              'نتائج ${tool.name}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Container(
              width: double.maxFinite,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1F2937), Color(0xFF111827)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'النتائج:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFDE68A),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...tool.outputs.map((output) {
                    final value = results[output.id]?.toString() ?? 'غير محسوب';
                    return Column(
                      children: [
                        _buildResultItem(
                            '${output.label} (${output.unit})', value),
                        const SizedBox(height: 12),
                      ],
                    );
                  }).toList(),
                ],
              ),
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

  Widget _buildReportsTab() {
    return Consumer<ReportsProvider>(
      builder: (context, reportsProvider, child) {
        // Fetch reports for the current user when the tab is built
        if (reportsProvider.reports.isEmpty && !reportsProvider.loading) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            // Get current user ID from Supabase session
            final userId =
                Supabase.instance.client.auth.currentSession?.user.id;
            if (userId != null) {
              reportsProvider.fetchReports(userId: userId);
            }
          });
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'التقارير المحفوظة',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      _showFilterDialog();
                    },
                    child: const Row(
                      children: [
                        Icon(Icons.filter_list),
                        SizedBox(width: 4),
                        Text('تصفية'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (reportsProvider.loading)
                const Center(child: CircularProgressIndicator())
              else if (reportsProvider.reports.isEmpty)
                const Center(
                  child: Text(
                    'لا توجد تقارير محفوظة',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: reportsProvider.reports.length,
                  itemBuilder: (context, index) {
                    final report = reportsProvider.reports[index];
                    return Column(
                      children: [
                        _buildReportItem(
                          report: report,
                          onDeleteTap: () {
                            _confirmDeleteReport(
                                context, reportsProvider, report.id);
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReportItem({
    required ReportModel report,
    required VoidCallback onDeleteTap,
  }) {
    return ReportItem(
      title: report.title,
      date:
          '${report.createdAt.year}/${report.createdAt.month}/${report.createdAt.day}',
      status: _getStatusText(report.status),
      statusColor: _getStatusColor(report.status),
      onViewTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('عرض التقرير'),
          ),
        );
      },
      onExportTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تصدير التقرير'),
          ),
        );
      },
      onDeleteTap: onDeleteTap,
    );
  }

  void _confirmDeleteReport(
      BuildContext context, ReportsProvider reportsProvider, String reportId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: const Text('هل أنت متأكد من حذف هذا التقرير؟'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                reportsProvider.deleteReport(reportId);
                Navigator.pop(context);
              },
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'in_progress':
        return Colors.yellow;
      case 'failed':
        return Colors.red;
      case 'review_pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'completed':
        return 'مكتمل';
      case 'in_progress':
        return 'قيد المعالجة';
      case 'failed':
        return 'فشل';
      case 'review_pending':
        return 'بانتظار المراجعة';
      default:
        return status;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('فلترة النتائج'),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('خيارات الفلترة'),
                // Add filter options here
              ],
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
                  // Apply filters
                  Navigator.pop(context);
                },
                child: const Text('تطبيق'),
              ),
            ],
          ),
        );
      },
    );
  }
}
