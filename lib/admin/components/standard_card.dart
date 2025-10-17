import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'standard_detail_page.dart';
import 'edit_standard_page.dart';
import 'dashboard_screen.dart';

class StandardCard extends StatefulWidget {
  final Map<String, dynamic> standard;

  const StandardCard({
    super.key,
    required this.standard,
  });

  @override
  State<StandardCard> createState() => _StandardCardState();
}

class _StandardCardState extends State<StandardCard> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.standard['is_favorite'] ?? false;
  }

  Future<void> _toggleFavorite() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;

      if (_isFavorite) {
        // Remove from favorites
        await Supabase.instance.client
            .from('standards_favorites')
            .delete()
            .eq('user_id', userId)
            .eq('standard_id', widget.standard['id']);
      } else {
        // Add to favorites
        await Supabase.instance.client.from('standards_favorites').insert({
          'user_id': userId,
          'standard_id': widget.standard['id'],
        });
      }

      setState(() {
        _isFavorite = !_isFavorite;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل في تحديث المفضلة: $e')),
      );
    }
  }

  Future<void> _deleteStandard() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: const Text('هل أنت متأكد من حذف هذا المعيار؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        await Supabase.instance.client
            .from('standards')
            .delete()
            .eq('id', widget.standard['id']);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف المعيار بنجاح')),
        );

        // Refresh the parent page
        if (context.mounted) {
          // We need to refresh the standards list
          Navigator.pop(context);
          // Navigate to admin dashboard to refresh the list
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const DashboardScreen(),
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل في حذف المعيار: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  StandardDetailPage(standard: widget.standard),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.standard['name'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.standard['code'],
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  EditStandardPage(standard: widget.standard),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit),
                      ),
                      IconButton(
                        onPressed: _deleteStandard,
                        icon: const Icon(Icons.delete, color: Colors.red),
                      ),
                      IconButton(
                        onPressed: _toggleFavorite,
                        icon: Icon(
                          _isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorite ? Colors.red : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getMaterialColor(widget.standard['material'])
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getMaterialName(widget.standard['material']),
                      style: TextStyle(
                        color: _getMaterialColor(widget.standard['material']),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.standard['standard_type'],
                      style: const TextStyle(
                        color: Color(0xFF3B82F6),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: widget.standard['is_active']
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.standard['is_active'] ? 'نشط' : 'غير نشط',
                      style: TextStyle(
                        color: widget.standard['is_active']
                            ? Colors.green
                            : Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.standard['description'] ?? '',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF4B5563),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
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
