import 'package:json_annotation/json_annotation.dart';

part 'auth.g.dart';

@JsonSerializable()
class User {
  final int id;
  final String name;
  final String email;
  final String role;
  final int pharmacyId;
  final int? branchId;
  final String? pharmacyName;
  final String? branchName;
  final String createdAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.pharmacyId,
    this.branchId,
    this.pharmacyName,
    this.branchName,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    int? pharmacyId,
    int? branchId,
    String? pharmacyName,
    String? branchName,
    String? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      pharmacyId: pharmacyId ?? this.pharmacyId,
      branchId: branchId ?? this.branchId,
      pharmacyName: pharmacyName ?? this.pharmacyName,
      branchName: branchName ?? this.branchName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          email == other.email &&
          role == other.role &&
          pharmacyId == other.pharmacyId &&
          branchId == other.branchId &&
          pharmacyName == other.pharmacyName &&
          branchName == other.branchName &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(id, name, email, role, pharmacyId, branchId, pharmacyName, branchName, createdAt);

  @override
  String toString() => 'User(id: $id, name: $name, email: $email, role: $role, pharmacyId: $pharmacyId, branchId: $branchId, pharmacyName: $pharmacyName, branchName: $branchName, createdAt: $createdAt)';
}

@JsonSerializable()
class LoginRequest {
  final String email;
  final String password;

  const LoginRequest({
    required this.email,
    required this.password,
  });

  factory LoginRequest.fromJson(Map<String, dynamic> json) => _$LoginRequestFromJson(json);
  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);

  LoginRequest copyWith({
    String? email,
    String? password,
  }) {
    return LoginRequest(
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoginRequest &&
          runtimeType == other.runtimeType &&
          email == other.email &&
          password == other.password;

  @override
  int get hashCode => Object.hash(email, password);

  @override
  String toString() => 'LoginRequest(email: $email, password: $password)';
}

@JsonSerializable()
class LoginResponse {
  final String token;
  final User user;

  const LoginResponse({
    required this.token,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => _$LoginResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);

  LoginResponse copyWith({
    String? token,
    User? user,
  }) {
    return LoginResponse(
      token: token ?? this.token,
      user: user ?? this.user,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoginResponse &&
          runtimeType == other.runtimeType &&
          token == other.token &&
          user == other.user;

  @override
  int get hashCode => Object.hash(token, user);

  @override
  String toString() => 'LoginResponse(token: $token, user: $user)';
}

@JsonSerializable()
class RegisterRequest {
  final String name;
  final String email;
  final String password;
  final String passwordConfirmation;
  final int pharmacyId;
  final String role;

  const RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
    required this.pharmacyId,
    required this.role,
  });

  factory RegisterRequest.fromJson(Map<String, dynamic> json) => _$RegisterRequestFromJson(json);
  Map<String, dynamic> toJson() => _$RegisterRequestToJson(this);

  RegisterRequest copyWith({
    String? name,
    String? email,
    String? password,
    String? passwordConfirmation,
    int? pharmacyId,
    String? role,
  }) {
    return RegisterRequest(
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      passwordConfirmation: passwordConfirmation ?? this.passwordConfirmation,
      pharmacyId: pharmacyId ?? this.pharmacyId,
      role: role ?? this.role,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RegisterRequest &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          email == other.email &&
          password == other.password &&
          passwordConfirmation == other.passwordConfirmation &&
          pharmacyId == other.pharmacyId &&
          role == other.role;

  @override
  int get hashCode => Object.hash(name, email, password, passwordConfirmation, pharmacyId, role);

  @override
  String toString() => 'RegisterRequest(name: $name, email: $email, password: $password, passwordConfirmation: $passwordConfirmation, pharmacyId: $pharmacyId, role: $role)';
}