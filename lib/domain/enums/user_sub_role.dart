enum UserSubRole {
  athlete,
  hemodialysis,
  heart,
  admin;

  String get label {
    switch (this) {
      case UserSubRole.athlete:
        return 'Atlet';
      case UserSubRole.hemodialysis:
        return 'Hemodialisa';
      case UserSubRole.heart:
        return 'Penyakit Jantung';
      case UserSubRole.admin:
        return 'Admin';
    }
  }

  String get value {
    return name; // 'athlete', 'hemodialysis', 'heart'
  }

  static UserSubRole fromString(String value) {
    return UserSubRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => UserSubRole.athlete,
    );
  }
}
