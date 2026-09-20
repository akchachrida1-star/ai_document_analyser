
/// Dart models mirroring the Python Pydantic schemas:
/// UserBase / UserCreate / UserUpdate / UserOut

/// ---------- Output model (what the API returns, e.g. GET/POST/PUT /users) ----------
class User {
  final int id;
  final String username;
  final String email;
  final String? fullName;
  final bool isActive;
  final bool isVerified;
  final bool isAdmin;
  final DateTime createdAt;
  final DateTime updatedAt;

  const User({
    required this.id,
    required this.username,
    required this.email,
    this.fullName,
    required this.isActive,
    required this.isVerified,
    required this.isAdmin,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      isActive: json['is_active'] as bool,
      isVerified: json['is_verified'] as bool,
      isAdmin: json['is_admin'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'full_name': fullName,
      'is_active': isActive,
      'is_verified': isVerified,
      'is_admin': isAdmin,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  User copyWith({
    int? id,
    String? username,
    String? email,
    String? fullName,
    bool? isActive,
    bool? isVerified,
    bool? isAdmin,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
      isAdmin: isAdmin ?? this.isAdmin,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// ---------- Request model for POST /users (create) ----------
class UserCreateRequest {
  final String username;
  final String email;
  final String? fullName;
  final String password;

  const UserCreateRequest({
    required this.username,
    required this.email,
    this.fullName,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      if (fullName != null) 'full_name': fullName,
      'password': password,
    };
  }
}

/// ---------- Request model for PUT /users/{id} (partial update) ----------
/// Only non-null fields are included in the JSON payload, mirroring the
/// Pydantic UserUpdate's "all optional -> partial update" behavior.
class UserUpdateRequest {
  final String? username;
  final String? email;
  final String? fullName;
  final String? password;


  const UserUpdateRequest({
    this.username,
    this.email,
    this.fullName,
    this.password,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (username != null) json['username'] = username;
    if (email != null) json['email'] = email;
    if (fullName != null) json['full_name'] = fullName;
    if (password != null) json['password'] = password;
    return json;
  }
}

///for admin
class AdminUserUpdateRequest {
  final String? username;
  final String? email;
  final String? fullName;
  final String? password;
  final bool? isActive;
  final bool? isVerified;
  final bool? isAdmin;

  const AdminUserUpdateRequest({
    this.username,
    this.email,
    this.fullName,
    this.password,
    this.isActive,
    this.isVerified,
    this.isAdmin,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (username != null) json['username'] = username;
    if (email != null) json['email'] = email;
    if (fullName != null) json['full_name'] = fullName;
    if (password != null) json['password'] = password;
    if (isActive != null) json['is_active'] = isActive;
    if (isVerified != null) json['is_verified'] = isVerified;
    if (isAdmin != null) json['is_admin'] = isAdmin;
    return json;
  }
}