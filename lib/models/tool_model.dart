// Tool model for GeoLabPro application

import 'package:flutter/material.dart';

class ToolModel {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color iconColor;
  final List<ToolInput> inputs;
  final List<ToolOutput> outputs;

  ToolModel({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.inputs,
    required this.outputs,
  });

  factory ToolModel.fromJson(Map<String, dynamic> json) {
    List<ToolInput> inputsList = [];
    if (json['inputs'] != null) {
      inputsList = (json['inputs'] as List)
          .map((input) => ToolInput.fromJson(input))
          .toList();
    }

    List<ToolOutput> outputsList = [];
    if (json['outputs'] != null) {
      outputsList = (json['outputs'] as List)
          .map((output) => ToolOutput.fromJson(output))
          .toList();
    }

    return ToolModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      icon: _getIconFromString(json['icon'] ?? 'science'),
      iconColor: _getColorFromString(json['icon_color'] ?? 'blue'),
      inputs: inputsList,
      outputs: outputsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': _getIconString(icon),
      'icon_color': _getColorString(iconColor),
      'inputs': inputs.map((input) => input.toJson()).toList(),
      'outputs': outputs.map((output) => output.toJson()).toList(),
    };
  }

  static IconData _getIconFromString(String iconString) {
    switch (iconString) {
      case 'scale':
        return Icons.scale;
      case 'height':
        return Icons.height;
      case 'calculate':
        return Icons.calculate;
      default:
        return Icons.science;
    }
  }

  static String _getIconString(IconData icon) {
    if (icon == Icons.scale) {
      return 'scale';
    } else if (icon == Icons.height) {
      return 'height';
    } else if (icon == Icons.calculate) {
      return 'calculate';
    } else {
      return 'science';
    }
  }

  static Color _getColorFromString(String colorString) {
    switch (colorString) {
      case 'purple':
        return Colors.purple;
      case 'indigo':
        return Colors.indigo;
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  static String _getColorString(Color color) {
    if (color == Colors.purple) {
      return 'purple';
    } else if (color == Colors.indigo) {
      return 'indigo';
    } else if (color == Colors.blue) {
      return 'blue';
    } else if (color == Colors.green) {
      return 'green';
    } else {
      return 'blue';
    }
  }
}

class ToolInput {
  final String id;
  final String label;
  final String unit;
  final String type; // number, text, etc.

  ToolInput({
    required this.id,
    required this.label,
    required this.unit,
    required this.type,
  });

  factory ToolInput.fromJson(Map<String, dynamic> json) {
    return ToolInput(
      id: json['id'],
      label: json['label'],
      unit: json['unit'],
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'unit': unit,
      'type': type,
    };
  }
}

class ToolOutput {
  final String id;
  final String label;
  final String unit;
  final String description;

  ToolOutput({
    required this.id,
    required this.label,
    required this.unit,
    required this.description,
  });

  factory ToolOutput.fromJson(Map<String, dynamic> json) {
    return ToolOutput(
      id: json['id'],
      label: json['label'],
      unit: json['unit'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'unit': unit,
      'description': description,
    };
  }
}