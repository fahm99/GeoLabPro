import 'package:flutter/material.dart';

class StandardDetailPage extends StatelessWidget {
  final Map<String, dynamic> standard;

  const StandardDetailPage({super.key, required this.standard});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(standard['name']),
        backgroundColor: const Color(0xFF211d11),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              // Edit functionality would go here
            },
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderSection(),
            const SizedBox(height: 24),
            _buildDescriptionSection(),
            const SizedBox(height: 24),
            _buildExplanationSection(),
            const SizedBox(height: 24),
            _buildEquipmentSection(),
            const SizedBox(height: 24),
            _buildCalculationsSection(),
            const SizedBox(height: 24),
            _buildMediaSection(),
            const SizedBox(height: 24),
            _buildNotesSection(),
            const SizedBox(height: 24),
            _buildRelatedStandardsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                standard['name'],
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: standard['is_active']
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                standard['is_active'] ? 'نشط' : 'غير نشط',
                style: TextStyle(
                  color: standard['is_active'] ? Colors.green : Colors.red,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          standard['code'],
          style: const TextStyle(
            fontSize: 18,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getMaterialColor(standard['material']).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _getMaterialName(standard['material']),
                style: TextStyle(
                  color: _getMaterialColor(standard['material']),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                standard['standard_type'],
                style: const TextStyle(
                  color: Color(0xFF3B82F6),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDescriptionSection() {
    return _buildSection('الوصف', standard['description'] ?? 'لا يوجد وصف');
  }

  Widget _buildExplanationSection() {
    return _buildSection(
        'الشرح المفصل', standard['explanation'] ?? 'لا يوجد شرح مفصل');
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF4B5563),
          ),
        ),
      ],
    );
  }

  Widget _buildEquipmentSection() {
    final List<dynamic> equipment = standard['equipment'] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'المعدات والأدوات',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        equipment.isEmpty
            ? const Text('لا توجد معدات محددة')
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: equipment.length,
                itemBuilder: (context, index) {
                  final item = equipment[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name'] ?? '',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item['description'] ?? '',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          if (item['specifications'] != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'المواصفات: ${item['specifications']}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
      ],
    );
  }

  Widget _buildCalculationsSection() {
    final List<dynamic> calculations = standard['calculations'] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'الحسابات والمعادلات',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        calculations.isEmpty
            ? const Text('لا توجد حسابات محددة')
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: calculations.length,
                itemBuilder: (context, index) {
                  final item = calculations[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name'] ?? '',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item['equation'] ?? '',
                              style: const TextStyle(
                                fontSize: 14,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item['description'] ?? '',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          if (item['variables'] != null) ...[
                            const SizedBox(height: 8),
                            const Text(
                              'المتغيرات:',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ...item['variables'].map<Widget>((variable) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: Text(
                                  '${variable['symbol']}: ${variable['meaning']}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              );
                            }).toList(),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
      ],
    );
  }

  Widget _buildMediaSection() {
    final List<dynamic> media = standard['media'] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'الصور والفيديوهات',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        media.isEmpty
            ? const Text('لا توجد وسائط متاحة')
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: media.length,
                itemBuilder: (context, index) {
                  final item = media[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name'] ?? '',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (item['type'] == 'image') ...[
                            Image.network(
                              item['url'],
                              width: double.infinity,
                              height: 200,
                              fit: BoxFit.cover,
                            ),
                          ] else if (item['type'] == 'video') ...[
                            AspectRatio(
                              aspectRatio: 16 / 9,
                              child: Image.network(
                                item['thumbnail_url'],
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                          const SizedBox(height: 4),
                          Text(
                            item['description'] ?? '',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ],
    );
  }

  Widget _buildNotesSection() {
    final List<dynamic> notes = standard['notes'] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ملاحظات ونصائح',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        notes.isEmpty
            ? const Text('لا توجد ملاحظات محددة')
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final item = notes[index];
                  final isWarning = item['warning'] == true;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    color: isWarning
                        ? Colors.red.withOpacity(0.1)
                        : Colors.amber.withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Icon(
                            isWarning ? Icons.warning : Icons.lightbulb,
                            color: isWarning ? Colors.red : Colors.amber,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item['tip'] ?? '',
                              style: TextStyle(
                                fontSize: 14,
                                color:
                                    isWarning ? Colors.red : Colors.amber[800],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ],
    );
  }

  Widget _buildRelatedStandardsSection() {
    final List<dynamic> relatedStandards = standard['related_standards'] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'معايير ذات صلة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        relatedStandards.isEmpty
            ? const Text('لا توجد معايير مرتبطة')
            : Wrap(
                spacing: 8,
                runSpacing: 8,
                children: relatedStandards.map<Widget>((relatedStandard) {
                  return Chip(
                    label: Text(relatedStandard),
                    backgroundColor: const Color(0xFF3B82F6).withOpacity(0.1),
                  );
                }).toList(),
              ),
      ],
    );
  }

  Color _getMaterialColor(String material) {
    switch (material) {
      case 'soil':
        return const Color(0xFF8B4513);
      case 'concrete':
        return const Color(0xFF6B7280);
      case 'asphalt':
        return const Color(0xFF1F2937);
      case 'aggregate':
        return const Color(0xFF92400E);
      default:
        return Colors.grey;
    }
  }

  String _getMaterialName(String material) {
    switch (material) {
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
