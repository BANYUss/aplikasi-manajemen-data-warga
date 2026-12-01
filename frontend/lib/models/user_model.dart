import '../core/utils/json_parsers.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  final int id;
  final String name;
  final String email;
  final String role;

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isPetugas => role.toLowerCase() == 'petugas';

  String get roleLabel => isAdmin ? 'Admin' : 'Petugas';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: JsonParsers.parseInt(json['id']),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'petugas',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
    };
  }
}
