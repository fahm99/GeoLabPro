// Standard model for GeoLabPro application

class StandardModel {
  final String id;
  final String code;
  final String name;
  final String standardType;
  final String material;
  final String? description;
  final String? explanation;
  final List<EquipmentItem>? equipment;
  final List<CalculationItem>? calculations;
  final List<String>? videos;
  final List<String>? images;
  final List<NoteItem>? notes;
  final List<String>? relatedStandards;
  final String? fileUrl;
  final bool isActive;
  final bool isFavorite;
  final String? createdById;
  final DateTime createdAt;
  final DateTime updatedAt;

  StandardModel({
    required this.id,
    required this.code,
    required this.name,
    required this.standardType,
    required this.material,
    this.description,
    this.explanation,
    this.equipment,
    this.calculations,
    this.videos,
    this.images,
    this.notes,
    this.relatedStandards,
    this.fileUrl,
    required this.isActive,
    required this.isFavorite,
    this.createdById,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StandardModel.fromJson(Map<String, dynamic> json) {
    // Parse equipment list
    List<EquipmentItem>? equipmentList;
    if (json['equipment'] != null) {
      try {
        final equipmentData = json['equipment'] as List;
        equipmentList = equipmentData
            .map((item) => EquipmentItem.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (e) {
        equipmentList = [];
      }
    }

    // Parse calculations list
    List<CalculationItem>? calculationsList;
    if (json['calculations'] != null) {
      try {
        final calculationsData = json['calculations'] as List;
        calculationsList = calculationsData
            .map((item) =>
                CalculationItem.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (e) {
        calculationsList = [];
      }
    }

    // Parse notes list
    List<NoteItem>? notesList;
    if (json['notes'] != null) {
      try {
        final notesData = json['notes'] as List;
        notesList = notesData
            .map((item) => NoteItem.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (e) {
        notesList = [];
      }
    }

    // Parse videos list
    List<String>? videosList;
    if (json['videos'] != null) {
      try {
        final videosData = json['videos'] as List;
        videosList = videosData.map((item) => item as String).toList();
      } catch (e) {
        videosList = [];
      }
    }

    // Parse images list
    List<String>? imagesList;
    if (json['images'] != null) {
      try {
        final imagesData = json['images'] as List;
        imagesList = imagesData.map((item) => item as String).toList();
      } catch (e) {
        imagesList = [];
      }
    }

    // Parse related standards list
    List<String>? relatedStandardsList;
    if (json['related_standards'] != null) {
      try {
        final relatedData = json['related_standards'] as List;
        relatedStandardsList =
            relatedData.map((item) => item as String).toList();
      } catch (e) {
        relatedStandardsList = [];
      }
    }

    return StandardModel(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      standardType: json['standard_type'],
      material: json['material'],
      description: json['description'],
      explanation: json['explanation'],
      equipment: equipmentList,
      calculations: calculationsList,
      videos: videosList,
      images: imagesList,
      notes: notesList,
      relatedStandards: relatedStandardsList,
      fileUrl: json['file_url'],
      isActive: json['is_active'],
      isFavorite: json['is_favorite'] ?? false,
      createdById: json['created_by'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'standard_type': standardType,
      'material': material,
      'description': description,
      'explanation': explanation,
      'equipment': equipment?.map((item) => item.toJson()).toList(),
      'calculations': calculations?.map((item) => item.toJson()).toList(),
      'videos': videos,
      'images': images,
      'notes': notes?.map((item) => item.toJson()).toList(),
      'related_standards': relatedStandards,
      'file_url': fileUrl,
      'is_active': isActive,
      'is_favorite': isFavorite,
      'created_by': createdById,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

// Equipment item model
class EquipmentItem {
  final String name;
  final String description;
  final String specifications;

  EquipmentItem({
    required this.name,
    required this.description,
    required this.specifications,
  });

  factory EquipmentItem.fromJson(Map<String, dynamic> json) {
    return EquipmentItem(
      name: json['name'],
      description: json['description'],
      specifications: json['specifications'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'specifications': specifications,
    };
  }
}

// Calculation item model
class CalculationItem {
  final String name;
  final String equation;
  final String description;
  final List<VariableItem> variables;

  CalculationItem({
    required this.name,
    required this.equation,
    required this.description,
    required this.variables,
  });

  factory CalculationItem.fromJson(Map<String, dynamic> json) {
    List<VariableItem> vars = [];
    if (json['variables'] != null) {
      try {
        final varsData = json['variables'] as List;
        vars = varsData
            .map((item) => VariableItem.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (e) {
        vars = [];
      }
    }

    return CalculationItem(
      name: json['name'],
      equation: json['equation'],
      description: json['description'],
      variables: vars,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'equation': equation,
      'description': description,
      'variables': variables.map((item) => item.toJson()).toList(),
    };
  }
}

// Variable item model
class VariableItem {
  final String symbol;
  final String meaning;

  VariableItem({
    required this.symbol,
    required this.meaning,
  });

  factory VariableItem.fromJson(Map<String, dynamic> json) {
    return VariableItem(
      symbol: json['symbol'],
      meaning: json['meaning'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'meaning': meaning,
    };
  }
}

// Note item model
class NoteItem {
  final String? tip;
  final String? warning;

  NoteItem({
    this.tip,
    this.warning,
  });

  factory NoteItem.fromJson(Map<String, dynamic> json) {
    return NoteItem(
      tip: json['tip'],
      warning: json['warning'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tip': tip,
      'warning': warning,
    };
  }
}
