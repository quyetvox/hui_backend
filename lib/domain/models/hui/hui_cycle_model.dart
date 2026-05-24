import 'package:hui_backend/domain/tools/extention_helper.dart';

class MHuiCycle {
  final int id;
  final String name;
  final String type; // 'day', 'month', 'year'
  final int value;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MHuiCycle({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
    this.createdAt,
    this.updatedAt,
  });

  factory MHuiCycle.fromMap(Map<String, dynamic> map) {
    return MHuiCycle(
      id: map['id'].toString().stringToInt(),
      name: map['name']?.toString() ?? '',
      type: map['type']?.toString() ?? 'month',
      value: map['value'].toString().stringToInt(defaultValue: 1),
    );
  }

  Map<String, dynamic> toMapResponse() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'value': value,
    };
  }

  Map<String, dynamic> toMapCreate() {
    final map = <String, dynamic>{
      'name': name,
      'type': type,
      'value': value,
    };
    return map;
  }
}
