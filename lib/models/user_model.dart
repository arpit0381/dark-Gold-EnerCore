import '../core/constants/app_constants.dart';

class UserModel {
  final String id;
  final String name;
  final String department;
  final bool isPresent;
  final String? markedTime;

  const UserModel({
    required this.id,
    required this.name,
    required this.department,
    this.isPresent = false,
    this.markedTime,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? department,
    bool? isPresent,
    String? markedTime,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      department: department ?? this.department,
      isPresent: isPresent ?? this.isPresent,
      markedTime: markedTime ?? this.markedTime,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppConstants.colId: id,
      AppConstants.colName: name,
      AppConstants.colDepartment: department,
      AppConstants.colIsPresent: isPresent ? 1 : 0,
      AppConstants.colMarkedTime: markedTime,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map[AppConstants.colId] as String,
      name: map[AppConstants.colName] as String,
      department: map[AppConstants.colDepartment] as String,
      isPresent: (map[AppConstants.colIsPresent] as int?) == 1,
      markedTime: map[AppConstants.colMarkedTime] as String?,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, department: $department, '
        'isPresent: $isPresent, markedTime: $markedTime)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
