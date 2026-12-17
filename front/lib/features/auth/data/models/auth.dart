import 'package:front/core/json_helpers.dart';

/// A pharmacy the signed-in user may operate on (Owner: every pharmacy
/// they own; employees: their single home pharmacy).
class AccessiblePharmacy {
  final int id;
  final String name;

  const AccessiblePharmacy({required this.id, required this.name});

  factory AccessiblePharmacy.fromJson(Map<String, dynamic> json) =>
      AccessiblePharmacy(
        id: asIntOr(json['id'], 0),
        name: asStringOr(json['name'], ''),
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

/// Authenticated user as returned by `POST /v1/login`, `POST /v1/register`
/// and `GET /v1/me` (the latter eager-loads the `pharmacy` relation).
class User {
  final int id;
  final String name;
  final String email;
  final String? role;
  final int? pharmacyId;
  final int? branchId;

  /// Pharmacy display name, resolved from the nested `pharmacy` relation
  /// on `/me` when present.
  final String? pharmacyName;
  final String? branchName;
  final String? createdAt;
  final String? phone;
  final String? status;

  /// Resolved section permissions (role defaults + per-user overrides),
  /// keyed by section: dashboard, pharmacies, pos, products, inventory,
  /// purchases, suppliers, returns, stocktaking, cashbox, financials,
  /// reports, users, settings.
  final Map<String, bool> permissions;

  /// Pharmacies this user may switch between (Owner workspace).
  final List<AccessiblePharmacy> accessiblePharmacies;
  final int? activePharmacyId;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.role,
    this.pharmacyId,
    this.branchId,
    this.pharmacyName,
    this.branchName,
    this.createdAt,
    this.phone,
    this.status,
    this.permissions = const {},
    this.accessiblePharmacies = const [],
    this.activePharmacyId,
  });

  bool hasPermission(String key) {
    if (permissions.isNotEmpty) return permissions[key] ?? false;
    // Fallback for cached profiles issued before permissions existed.
    return switch (role) {
      'owner' => true,
      'pharmacist' => !['pharmacies', 'users', 'settings'].contains(key),
      'cashier' => ['dashboard', 'pos', 'inventory', 'cashbox'].contains(key),
      _ => false,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    final pharmacy = json['pharmacy'];
    final rawPermissions = json['permissions'];
    return User(
      id: asIntOr(json['id'], 0),
      name: asStringOr(json['name'], ''),
      email: asStringOr(json['email'], ''),
      role: asString(json['role']),
      pharmacyId: asInt(json['pharmacy_id']),
      branchId: asInt(json['branch_id']),
      pharmacyName: pharmacy is Map
          ? asString(pharmacy['name']) ?? asString(json['pharmacy_name'])
          : asString(json['pharmacy_name']),
      branchName: asString(json['branch_name']),
      createdAt: asString(json['created_at']),
      phone: asString(json['phone']),
      status: asString(json['status']),
      permissions: rawPermissions is Map
          ? rawPermissions.map(
              (k, v) => MapEntry(k.toString(), v == true || v == 1),
            )
          : const {},
      accessiblePharmacies: asList(
        json['accessible_pharmacies'],
        AccessiblePharmacy.fromJson,
      ),
      activePharmacyId: asInt(json['active_pharmacy_id']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'pharmacy_id': pharmacyId,
    'branch_id': branchId,
    'pharmacy_name': pharmacyName,
    'branch_name': branchName,
    'created_at': createdAt,
    'phone': phone,
    'status': status,
    'permissions': permissions,
    'accessible_pharmacies': accessiblePharmacies
        .map((e) => e.toJson())
        .toList(),
    'active_pharmacy_id': activePharmacyId,
  };

  User copyWith({
    String? name,
    String? email,
    String? role,
    int? pharmacyId,
    int? branchId,
    String? pharmacyName,
    String? branchName,
    String? createdAt,
    String? phone,
    String? status,
    Map<String, bool>? permissions,
    List<AccessiblePharmacy>? accessiblePharmacies,
    int? activePharmacyId,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      pharmacyId: pharmacyId ?? this.pharmacyId,
      branchId: branchId ?? this.branchId,
      pharmacyName: pharmacyName ?? this.pharmacyName,
      branchName: branchName ?? this.branchName,
      createdAt: createdAt ?? this.createdAt,
      phone: phone ?? this.phone,
      status: status ?? this.status,
      permissions: permissions ?? this.permissions,
      accessiblePharmacies: accessiblePharmacies ?? this.accessiblePharmacies,
      activePharmacyId: activePharmacyId ?? this.activePharmacyId,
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
  int get hashCode => Object.hash(
    id,
    name,
    email,
    role,
    pharmacyId,
    branchId,
    pharmacyName,
    branchName,
    createdAt,
  );

  @override
  String toString() => 'User(id: $id, email: $email, role: $role)';
}

class LoginRequest {
  final String email;
  final String password;

  const LoginRequest({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {'email': email, 'password': password};

  @override
  String toString() => 'LoginRequest(email: $email, password: <redacted>)';
}

/// Backend register contract: creates a pharmacy + owner user and returns
/// the same `{token, user}` shape as login.
class RegisterRequest {
  final String pharmacyName;
  final String name;
  final String email;
  final String password;

  const RegisterRequest({
    required this.pharmacyName,
    required this.name,
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
    'pharmacy_name': pharmacyName,
    'name': name,
    'email': email,
    'password': password,
  };

  @override
  String toString() =>
      'RegisterRequest(pharmacyName: $pharmacyName, email: $email, password: <redacted>)';
}

class LoginResponse {
  final String token;
  final User user;

  const LoginResponse({required this.token, required this.user});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: asStringOr(json['token'], ''),
      user: User.fromJson(asMap(json['user'])),
    );
  }

  @override
  String toString() => 'LoginResponse(user: ${user.email}, token: <redacted>)';
}
