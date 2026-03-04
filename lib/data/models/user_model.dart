import 'package:equatable/equatable.dart';
import '../../domain/enums/user_sub_role.dart';

class UserModel extends Equatable {
  final String uid;
  final String email;
  final String name;
  final String role;
  final UserSubRole subRole;

  const UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    required this.subRole,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String,
      email: map['email'] as String,
      name: map['name'] as String,
      role: map['role'] as String,
      subRole: UserSubRole.fromString(map['subRole'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'role': role,
      'subRole': subRole.value,
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    String? role,
    UserSubRole? subRole,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      subRole: subRole ?? this.subRole,
    );
  }

  @override
  List<Object?> get props => [uid, email, name, role, subRole];
}
