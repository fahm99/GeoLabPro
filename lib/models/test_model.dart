// Test model for GeoLabPro application

class TestModel {
  final String id;
  final String name;
  final String code;
  final String material;
  final String? description;
  final List<TestStep> steps;
  final List<TestInput> inputs;
  final String status;
  final String? createdById;
  final DateTime createdAt;
  final DateTime updatedAt;

  TestModel({
    required this.id,
    required this.name,
    required this.code,
    required this.material,
    this.description,
    required this.steps,
    required this.inputs,
    required this.status,
    this.createdById,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TestModel.fromJson(Map<String, dynamic> json) {
    List<TestStep> stepsList = [];
    if (json['steps'] != null) {
      stepsList = (json['steps'] as List)
          .map((step) => TestStep.fromJson(step))
          .toList();
    }

    List<TestInput> inputsList = [];
    if (json['inputs'] != null) {
      inputsList = (json['inputs'] as List)
          .map((input) => TestInput.fromJson(input))
          .toList();
    }

    return TestModel(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      material: json['material'],
      description: json['description'],
      steps: stepsList,
      inputs: inputsList,
      status: json['status'],
      createdById: json['created_by'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'material': material,
      'description': description,
      'steps': steps.map((step) => step.toJson()).toList(),
      'inputs': inputs.map((input) => input.toJson()).toList(),
      'status': status,
      'created_by': createdById,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class TestStep {
  final int step;
  final String description;

  TestStep({
    required this.step,
    required this.description,
  });

  factory TestStep.fromJson(Map<String, dynamic> json) {
    return TestStep(
      step: json['step'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'step': step,
      'description': description,
    };
  }
}

class TestInput {
  final String name;
  final String identifier;
  final String unit;

  TestInput({
    required this.name,
    required this.identifier,
    required this.unit,
  });

  factory TestInput.fromJson(Map<String, dynamic> json) {
    return TestInput(
      name: json['name'],
      identifier: json['identifier'],
      unit: json['unit'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'identifier': identifier,
      'unit': unit,
    };
  }
}
