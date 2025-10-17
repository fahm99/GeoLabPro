import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'standard_card.dart';
import 'add_standard_page.dart';

class StandardsListPage extends StatefulWidget {
  const StandardsListPage({super.key});

  @override
  State<StandardsListPage> createState() => _StandardsListPageState();
}

class _StandardsListPageState extends State<StandardsListPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _standards = [];
  List<Map<String, dynamic>> _filteredStandards = [];
  bool _isLoading = true;
  String _selectedMaterial = 'all';

  final List<String> _materials = [
    'all',
    'soil',
    'concrete',
    'asphalt',
    'aggregate'
  ];

  @override
  void initState() {
    super.initState();
    _fetchStandards();
    _searchController.addListener(_filterStandards);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterStandards);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchStandards() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await Supabase.instance.client
          .from('standards')
          .select('*')
          .eq('is_active', true)
          .order('created_at', ascending: false);

      setState(() {
        _standards = List<Map<String, dynamic>>.from(response);
        _filteredStandards = List.from(_standards);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل في تحميل المعايير: $e')),
      );
    }
  }

  void _filterStandards() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredStandards = _standards.where((standard) {
        final matchesSearch = standard['name']
                .toString()
                .toLowerCase()
                .contains(query) ||
            standard['code'].toString().toLowerCase().contains(query) ||
            standard['description'].toString().toLowerCase().contains(query);

        final matchesMaterial = _selectedMaterial == 'all' ||
            standard['material'] == _selectedMaterial;

        return matchesSearch && matchesMaterial;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'البحث عن معايير...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  if (Supabase.instance.client.auth.currentUser
                          ?.userMetadata?['role'] ==
                      'admin')
                    FloatingActionButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddStandardPage(),
                          ),
                        ).then((_) => _fetchStandards());
                      },
                      backgroundColor: const Color(0xFFe5af24),
                      child: const Icon(Icons.add),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _materials.length,
                  itemBuilder: (context, index) {
                    final material = _materials[index];
                    final isSelected = material == _selectedMaterial;

                    return Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: FilterChip(
                        label: Text(_getMaterialName(material)),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedMaterial = material;
                            _filterStandards();
                          });
                        },
                        backgroundColor: Colors.grey[200],
                        selectedColor: const Color(0xFFe5af24).withOpacity(0.3),
                        checkmarkColor: const Color(0xFFe5af24),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              // Add Standard Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddStandardPage(),
                      ),
                    ).then((_) => _fetchStandards());
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة معيار جديد'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFe5af24),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _filteredStandards.isEmpty
                  ? const Center(
                      child: Text('لا توجد معايير مطابقة للبحث'),
                    )
                  : RefreshIndicator(
                      onRefresh: _fetchStandards,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredStandards.length,
                        itemBuilder: (context, index) {
                          final standard = _filteredStandards[index];
                          return StandardCard(standard: standard);
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  String _getMaterialName(String material) {
    switch (material) {
      case 'all':
        return 'الكل';
      case 'soil':
        return 'التربة';
      case 'concrete':
        return 'الخرسانة';
      case 'asphalt':
        return 'الأسفلت';
      case 'aggregate':
        return 'الركام';
      default:
        return material;
    }
  }
}
