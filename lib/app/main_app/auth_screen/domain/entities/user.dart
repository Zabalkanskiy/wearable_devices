class User {
  final String id;
  final String email;
  final String name;
  final DateTime lastLogin;
  final bool biometricEnabled;

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.lastLogin,
    required this.biometricEnabled,
  });

  User copyWith({
    String? id,
    String? email,
    String? name,
    DateTime? lastLogin,
    bool? biometricEnabled,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      lastLogin: lastLogin ?? this.lastLogin,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User &&
        other.id == id &&
        other.email == email &&
        other.name == name &&
        other.lastLogin == lastLogin &&
        other.biometricEnabled == biometricEnabled;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        email.hashCode ^
        name.hashCode ^
        lastLogin.hashCode ^
        biometricEnabled.hashCode;
  }

  @override
  String toString() {
    return 'User(id: $id, email: $email, name: $name, lastLogin: $lastLogin, biometricEnabled: $biometricEnabled)';
  }
}