import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditStandardPage extends StatefulWidget {
  final Map<String, dynamic> standard;

  const EditStandardPage({super.key, required this.standard});

  @override
  State<EditStandardPage> createState() => _EditStandardPageState();
}

class _EditStandardPageState extends State<EditStandardPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _explanationController;
  late final TextEditingController _standardTypeController;

  late String _selectedMaterial;
  late bool _isActive;

  late final List<Map<String, dynamic>> _equipment;
  late final List<Map<String, dynamic>> _calculations;
  late final List<String> _videos;
  late final List<String> _images;
  late final List<Map<String, dynamic>> _notes;
  late final List<String> _relatedStandards;

  @override
  void initState() {
    super.initState();

    // Initialize controllers with existing data
    _codeController = TextEditingController(text: widget.standard['code']);
    _nameController = TextEditingController(text: widget.standard['name']);
    _descriptionController =
        TextEditingController(text: widget.standard['description']);
    _explanationController =
        TextEditingController(text: widget.standard['explanation']);
    _standardTypeController =
        TextEditingController(text: widget.standard['standard_type']);

    _selectedMaterial = widget.standard['material'] ?? 'soil';
    // Ensure _isActive is a boolean, even if stored as String in the database
    _isActive = widget.standard['is_active'] != null
        ? (widget.standard['is_active'] is bool
            ? widget.standard['is_active']
            : widget.standard['is_active'] == 'true')
        : true;

    // Initialize lists with existing data
    _equipment =
        List<Map<String, dynamic>>.from(widget.standard['equipment'] ?? []);
    _calculations =
        List<Map<String, dynamic>>.from(widget.standard['calculations'] ?? []);
    _videos = List<String>.from(widget.standard['videos'] ?? []);
    _images = List<String>.from(widget.standard['images'] ?? []);
    _notes = List<Map<String, dynamic>>.from(widget.standard['notes'] ?? []);
    _relatedStandards =
        List<String>.from(widget.standard['related_standards'] ?? []);
  }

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
        title: const Text('تعديل المعيار'),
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
              }).toList(),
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
              }).toList(),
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
              }).toList(),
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
              }).toList(),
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
                    'تحديث المعيار',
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
            const SizedBox(height: 8),
            _buildVariablesSection(index, calculation['variables'] ?? []),
          ],
        ),
      ),
    );
  }

  Widget _buildVariablesSection(int calculationIndex, List<dynamic> variables) {
    // Make sure the variables list exists in our calculation object
    if (_calculations.length > calculationIndex) {
      if (_calculations[calculationIndex]['variables'] == null) {
        _calculations[calculationIndex]['variables'] = [];
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'المتغيرات:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        ...variables.asMap().entries.map((entry) {
          final varIndex = entry.key;
          final variable = entry.value as Map<String, dynamic>;
          final symbolController =
              TextEditingController(text: variable['symbol'] ?? '');
          final meaningController =
              TextEditingController(text: variable['meaning'] ?? '');

          return Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: symbolController,
                    decoration: const InputDecoration(
                      labelText: 'الرمز',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      if (_calculations.length > calculationIndex &&
                          _calculations[calculationIndex]['variables'] !=
                              null &&
                          _calculations[calculationIndex]['variables'].length >
                              varIndex) {
                        _calculations[calculationIndex]['variables'][varIndex]
                            ['symbol'] = value;
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: meaningController,
                    decoration: const InputDecoration(
                      labelText: 'المعنى',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      if (_calculations.length > calculationIndex &&
                          _calculations[calculationIndex]['variables'] !=
                              null &&
                          _calculations[calculationIndex]['variables'].length >
                              varIndex) {
                        _calculations[calculationIndex]['variables'][varIndex]
                            ['meaning'] = value;
                      }
                    },
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      if (_calculations.length > calculationIndex &&
                          _calculations[calculationIndex]['variables'] !=
                              null) {
                        _calculations[calculationIndex]['variables']
                            .removeAt(varIndex);
                      }
                    });
                  },
                  icon: const Icon(Icons.delete, size: 20),
                ),
              ],
            ),
          );
        }).toList(),
        TextButton(
          onPressed: () {
            setState(() {
              if (_calculations.length > calculationIndex) {
                if (_calculations[calculationIndex]['variables'] == null) {
                  _calculations[calculationIndex]['variables'] = [];
                }
                _calculations[calculationIndex]['variables'].add({
                  'symbol': '',
                  'meaning': '',
                });
              }
            });
          },
          child: const Text('+ إضافة متغير'),
        ),
      ],
    );
  }

  Widget _buildNoteItem(int index, Map<String, dynamic> note) {
    final tipController = TextEditingController(text: note['tip'] ?? '');
    // Ensure isWarning is a boolean, even if stored as String in the database
    final isWarning = note['warning'] != null
        ? (note['warning'] is bool
            ? note['warning']
            : note['warning'] == 'true')
        : false;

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
        }).toList(),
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
        }).toList(),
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
          const SnackBar(content: Text('يجب تسجيل الدخول لتحديث المعيار')),
        );
        return;
      }

      await Supabase.instance.client.from('standards').update({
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
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', widget.standard['id']);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث المعيار بنجاح')),
      );

      if (context.mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل في تحديث المعيار: $e')),
      );
    }
  }
}
