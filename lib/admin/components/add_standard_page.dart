import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddStandardPage extends StatefulWidget {
  const AddStandardPage({super.key});

  @override
  State<AddStandardPage> createState() => _AddStandardPageState();
}

class _AddStandardPageState extends State<AddStandardPage> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _explanationController = TextEditingController();
  final _standardTypeController = TextEditingController();

  String _selectedMaterial = 'soil';
  bool _isActive = true;

  final List<Map<String, dynamic>> _equipment = [];
  final List<Map<String, dynamic>> _calculations = [];
  final List<String> _videos = [];
  final List<String> _images = [];
  final List<Map<String, dynamic>> _notes = [];
  final List<String> _relatedStandards = [];

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _explanationController.dispose();
    _standardTypeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة معيار جديد'),
        backgroundColor: const Color(0xFF211d11),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _saveStandard,
            icon: const Icon(Icons.save),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(
                controller: _codeController,
                label: 'رمز المعيار',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال رمز المعيار';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _nameController,
                label: 'اسم المعيار',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال اسم المعيار';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _standardTypeController,
                label: 'نوع المعيار (ASTM, ACI, etc.)',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال نوع المعيار';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildDropdownField(
                label: 'نوع المادة',
                value: _selectedMaterial,
                items: const [
                  DropdownMenuItem(value: 'soil', child: Text('التربة')),
                  DropdownMenuItem(value: 'concrete', child: Text('الخرسانة')),
                  DropdownMenuItem(value: 'asphalt', child: Text('الأسفلت')),
                  DropdownMenuItem(value: 'aggregate', child: Text('الركام')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedMaterial = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _descriptionController,
                label: 'الوصف',
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _explanationController,
                label: 'الشرح المفصل',
                maxLines: 5,
              ),
              const SizedBox(height: 16),
              _buildSectionHeader('المعدات والأدوات'),
              const SizedBox(height: 8),
              ..._equipment.asMap().entries.map((entry) {
                final index = entry.key;
                final equipment = entry.value;
                return _buildEquipmentItem(index, equipment);
              }),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _addEquipment,
                child: const Text('+ إضافة معدات'),
              ),
              const SizedBox(height: 16),
              _buildSectionHeader('الحسابات والمعادلات'),
              const SizedBox(height: 8),
              ..._calculations.asMap().entries.map((entry) {
                final index = entry.key;
                final calculation = entry.value;
                return _buildCalculationItem(index, calculation);
              }),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _addCalculation,
                child: const Text('+ إضافة حساب'),
              ),
              const SizedBox(height: 16),
              _buildSectionHeader('الوسائط'),
              const SizedBox(height: 8),
              _buildMediaSection(),
              const SizedBox(height: 16),
              _buildSectionHeader('ملاحظات ونصائح'),
              const SizedBox(height: 8),
              ..._notes.asMap().entries.map((entry) {
                final index = entry.key;
                final note = entry.value;
                return _buildNoteItem(index, note);
              }),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _addNote,
                child: const Text('+ إضافة ملاحظة'),
              ),
              const SizedBox(height: 16),
              _buildSectionHeader('معايير ذات صلة'),
              const SizedBox(height: 8),
              ..._relatedStandards.asMap().entries.map((entry) {
                final index = entry.key;
                final standard = entry.value;
                return _buildRelatedStandardItem(index, standard);
              }),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _addRelatedStandard,
                child: const Text('+ إضافة معيار ذو صلة'),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('نشط'),
                value: _isActive,
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveStandard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFe5af24),
                    foregroundColor: const Color(0xFF1F2937),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'حفظ المعيار',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      maxLines: maxLines,
      validator: validator,
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: items,
      onChanged: onChanged,
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1F2937),
      ),
    );
  }

  Widget _buildEquipmentItem(int index, Map<String, dynamic> equipment) {
    final nameController = TextEditingController(text: equipment['name'] ?? '');
    final descriptionController =
        TextEditingController(text: equipment['description'] ?? '');
    final specificationsController =
        TextEditingController(text: equipment['specifications'] ?? '');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _equipment.removeAt(index);
                    });
                  },
                  icon: const Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم المعدات',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                _equipment[index]['name'] = value;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'الوصف',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                _equipment[index]['description'] = value;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: specificationsController,
              decoration: const InputDecoration(
                labelText: 'المواصفات',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                _equipment[index]['specifications'] = value;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalculationItem(int index, Map<String, dynamic> calculation) {
    final nameController =
        TextEditingController(text: calculation['name'] ?? '');
    final equationController =
        TextEditingController(text: calculation['equation'] ?? '');
    final descriptionController =
        TextEditingController(text: calculation['description'] ?? '');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _calculations.removeAt(index);
                    });
                  },
                  icon: const Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الحساب',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                _calculations[index]['name'] = value;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: equationController,
              decoration: const InputDecoration(
                labelText: 'المعادلة',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                _calculations[index]['equation'] = value;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'الوصف',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                _calculations[index]['description'] = value;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteItem(int index, Map<String, dynamic> note) {
    final tipController = TextEditingController(text: note['tip'] ?? '');
    final isWarning = note['warning'] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isWarning
          ? Colors.red.withOpacity(0.1)
          : Colors.amber.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _notes.removeAt(index);
                    });
                  },
                  icon: const Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
            Row(
              children: [
                Switch(
                  value: isWarning,
                  onChanged: (value) {
                    setState(() {
                      _notes[index]['warning'] = value;
                    });
                  },
                ),
                const Text('تحذير'),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: tipController,
              decoration: const InputDecoration(
                labelText: 'الملاحظة',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                _notes[index]['tip'] = value;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRelatedStandardItem(int index, String standard) {
    final controller = TextEditingController(text: standard);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'المعيار ذو الصلة',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  _relatedStandards[index] = value;
                },
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                setState(() {
                  _relatedStandards.removeAt(index);
                });
              },
              icon: const Icon(Icons.delete, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaSection() {
    return Column(
      children: [
        const Text(
          'الفيديوهات:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ..._videos.asMap().entries.map((entry) {
          final index = entry.key;
          final video = entry.value;
          final controller = TextEditingController(text: video);

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: controller,
                      decoration: const InputDecoration(
                        labelText: 'رابط الفيديو',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        _videos[index] = value;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _videos.removeAt(index);
                      });
                    },
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _addVideo,
          child: const Text('+ إضافة فيديو'),
        ),
        const SizedBox(height: 16),
        const Text(
          'الصور:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ..._images.asMap().entries.map((entry) {
          final index = entry.key;
          final image = entry.value;
          final controller = TextEditingController(text: image);

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: controller,
                      decoration: const InputDecoration(
                        labelText: 'رابط الصورة',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        _images[index] = value;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _images.removeAt(index);
                      });
                    },
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _addImage,
          child: const Text('+ إضافة صورة'),
        ),
      ],
    );
  }

  void _addEquipment() {
    setState(() {
      _equipment.add({
        'name': '',
        'description': '',
        'specifications': '',
      });
    });
  }

  void _addCalculation() {
    setState(() {
      _calculations.add({
        'name': '',
        'equation': '',
        'description': '',
        'variables': [],
      });
    });
  }

  void _addNote() {
    setState(() {
      _notes.add({
        'tip': '',
        'warning': false,
      });
    });
  }

  void _addVideo() {
    setState(() {
      _videos.add('');
    });
  }

  void _addImage() {
    setState(() {
      _images.add('');
    });
  }

  void _addRelatedStandard() {
    setState(() {
      _relatedStandards.add('');
    });
  }

  Future<void> _saveStandard() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('يجب تسجيل الدخول لإضافة المعيار')),
        );
        return;
      }

      await Supabase.instance.client.from('standards').insert({
        'code': _codeController.text,
        'name': _nameController.text,
        'standard_type': _standardTypeController.text,
        'material': _selectedMaterial,
        'description': _descriptionController.text,
        'explanation': _explanationController.text,
        'equipment': _equipment,
        'calculations': _calculations,
        'videos': _videos,
        'images': _images,
        'notes': _notes,
        'related_standards': _relatedStandards,
        'is_active': _isActive,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إضافة المعيار بنجاح')),
      );

      if (context.mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل في إضافة المعيار: $e')),
      );
    }
  }
}
