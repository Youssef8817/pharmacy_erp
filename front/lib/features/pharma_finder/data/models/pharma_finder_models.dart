import 'package:json_annotation/json_annotation.dart';

part 'pharma_finder_models.g.dart';

@JsonSerializable()
class SearchInsight {
  final String query;
  final int searchCount;
  final int successfulSearches;
  final double successRate;

  const SearchInsight({
    required this.query,
    required this.searchCount,
    required this.successfulSearches,
    required this.successRate,
  });

  factory SearchInsight.fromJson(Map<String, dynamic> json) => _$SearchInsightFromJson(json);
  Map<String, dynamic> toJson() => _$SearchInsightToJson(this);

  SearchInsight copyWith({
    String? query,
    int? searchCount,
    int? successfulSearches,
    double? successRate,
  }) {
    return SearchInsight(
      query: query ?? this.query,
      searchCount: searchCount ?? this.searchCount,
      successfulSearches: successfulSearches ?? this.successfulSearches,
      successRate: successRate ?? this.successRate,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchInsight &&
          runtimeType == other.runtimeType &&
          query == other.query &&
          searchCount == other.searchCount &&
          successfulSearches == other.successfulSearches &&
          successRate == other.successRate;

  @override
  int get hashCode => Object.hash(query, searchCount, successfulSearches, successRate);

  @override
  String toString() => 'SearchInsight(query: $query, searchCount: $searchCount, successfulSearches: $successfulSearches, successRate: $successRate)';
}

@JsonSerializable()
class SearchInsightsResponse {
  final int periodDays;
  final List<SearchInsight> insights;

  const SearchInsightsResponse({
    required this.periodDays,
    required this.insights,
  });

  factory SearchInsightsResponse.fromJson(Map<String, dynamic> json) => _$SearchInsightsResponseFromJson(json);
  Map<String, dynamic> toJson() => _$SearchInsightsResponseToJson(this);

  SearchInsightsResponse copyWith({
    int? periodDays,
    List<SearchInsight>? insights,
  }) {
    return SearchInsightsResponse(
      periodDays: periodDays ?? this.periodDays,
      insights: insights ?? this.insights,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchInsightsResponse &&
          runtimeType == other.runtimeType &&
          periodDays == other.periodDays &&
          insights == other.insights;

  @override
  int get hashCode => Object.hash(periodDays, insights);

  @override
  String toString() => 'SearchInsightsResponse(periodDays: $periodDays, insights: $insights)';
}

@JsonSerializable()
class OnboardRequest {
  final String pharmacyName;
  final String pharmacyEmail;
  final String? pharmacyPhone;
  final String? pharmacyAddress;
  final String ownerName;
  final String ownerEmail;
  final String ownerPassword;
  final String ownerPasswordConfirmation;
  final String branchName;
  final String? branchAddress;
  final double? branchLat;
  final double? branchLng;
  final String? branchPhone;
  final bool branchIs24h;
  final Map<String, dynamic>? branchWorkingHours;

  const OnboardRequest({
    required this.pharmacyName,
    required this.pharmacyEmail,
    this.pharmacyPhone,
    this.pharmacyAddress,
    required this.ownerName,
    required this.ownerEmail,
    required this.ownerPassword,
    required this.ownerPasswordConfirmation,
    required this.branchName,
    this.branchAddress,
    this.branchLat,
    this.branchLng,
    this.branchPhone,
    this.branchIs24h = false,
    this.branchWorkingHours,
  });

  factory OnboardRequest.fromJson(Map<String, dynamic> json) => _$OnboardRequestFromJson(json);
  Map<String, dynamic> toJson() => _$OnboardRequestToJson(this);

  OnboardRequest copyWith({
    String? pharmacyName,
    String? pharmacyEmail,
    String? pharmacyPhone,
    String? pharmacyAddress,
    String? ownerName,
    String? ownerEmail,
    String? ownerPassword,
    String? ownerPasswordConfirmation,
    String? branchName,
    String? branchAddress,
    double? branchLat,
    double? branchLng,
    String? branchPhone,
    bool? branchIs24h,
    Map<String, dynamic>? branchWorkingHours,
  }) {
    return OnboardRequest(
      pharmacyName: pharmacyName ?? this.pharmacyName,
      pharmacyEmail: pharmacyEmail ?? this.pharmacyEmail,
      pharmacyPhone: pharmacyPhone ?? this.pharmacyPhone,
      pharmacyAddress: pharmacyAddress ?? this.pharmacyAddress,
      ownerName: ownerName ?? this.ownerName,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      ownerPassword: ownerPassword ?? this.ownerPassword,
      ownerPasswordConfirmation: ownerPasswordConfirmation ?? this.ownerPasswordConfirmation,
      branchName: branchName ?? this.branchName,
      branchAddress: branchAddress ?? this.branchAddress,
      branchLat: branchLat ?? this.branchLat,
      branchLng: branchLng ?? this.branchLng,
      branchPhone: branchPhone ?? this.branchPhone,
      branchIs24h: branchIs24h ?? this.branchIs24h,
      branchWorkingHours: branchWorkingHours ?? this.branchWorkingHours,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OnboardRequest &&
          runtimeType == other.runtimeType &&
          pharmacyName == other.pharmacyName &&
          pharmacyEmail == other.pharmacyEmail &&
          pharmacyPhone == other.pharmacyPhone &&
          pharmacyAddress == other.pharmacyAddress &&
          ownerName == other.ownerName &&
          ownerEmail == other.ownerEmail &&
          ownerPassword == other.ownerPassword &&
          ownerPasswordConfirmation == other.ownerPasswordConfirmation &&
          branchName == other.branchName &&
          branchAddress == other.branchAddress &&
          branchLat == other.branchLat &&
          branchLng == other.branchLng &&
          branchPhone == other.branchPhone &&
          branchIs24h == other.branchIs24h &&
          branchWorkingHours == other.branchWorkingHours;

  @override
  int get hashCode => Object.hash(pharmacyName, pharmacyEmail, pharmacyPhone, pharmacyAddress, ownerName, ownerEmail, ownerPassword, ownerPasswordConfirmation, branchName, branchAddress, branchLat, branchLng, branchPhone, branchIs24h, branchWorkingHours);

  @override
  String toString() => 'OnboardRequest(pharmacyName: $pharmacyName, pharmacyEmail: $pharmacyEmail, pharmacyPhone: $pharmacyPhone, pharmacyAddress: $pharmacyAddress, ownerName: $ownerName, ownerEmail: $ownerEmail, ownerPassword: $ownerPassword, ownerPasswordConfirmation: $ownerPasswordConfirmation, branchName: $branchName, branchAddress: $branchAddress, branchLat: $branchLat, branchLng: $branchLng, branchPhone: $branchPhone, branchIs24h: $branchIs24h, branchWorkingHours: $branchWorkingHours)';
}

@JsonSerializable()
class OnboardResponse {
  final PharmacyData pharmacy;
  final UserData owner;
  final BranchData branch;
  final String apiKey;

  const OnboardResponse({
    required this.pharmacy,
    required this.owner,
    required this.branch,
    required this.apiKey,
  });

  factory OnboardResponse.fromJson(Map<String, dynamic> json) => _$OnboardResponseFromJson(json);
  Map<String, dynamic> toJson() => _$OnboardResponseToJson(this);

  OnboardResponse copyWith({
    PharmacyData? pharmacy,
    UserData? owner,
    BranchData? branch,
    String? apiKey,
  }) {
    return OnboardResponse(
      pharmacy: pharmacy ?? this.pharmacy,
      owner: owner ?? this.owner,
      branch: branch ?? this.branch,
      apiKey: apiKey ?? this.apiKey,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OnboardResponse &&
          runtimeType == other.runtimeType &&
          pharmacy == other.pharmacy &&
          owner == other.owner &&
          branch == other.branch &&
          apiKey == other.apiKey;

  @override
  int get hashCode => Object.hash(pharmacy, owner, branch, apiKey);

  @override
  String toString() => 'OnboardResponse(pharmacy: $pharmacy, owner: $owner, branch: $branch, apiKey: $apiKey)';
}

@JsonSerializable()
class PharmacyData {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final bool isPublished;
  final String createdAt;

  const PharmacyData({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.isPublished = false,
    required this.createdAt,
  });

  factory PharmacyData.fromJson(Map<String, dynamic> json) => _$PharmacyDataFromJson(json);
  Map<String, dynamic> toJson() => _$PharmacyDataToJson(this);

  PharmacyData copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    bool? isPublished,
    String? createdAt,
  }) {
    return PharmacyData(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      isPublished: isPublished ?? this.isPublished,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PharmacyData &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          email == other.email &&
          phone == other.phone &&
          address == other.address &&
          isPublished == other.isPublished &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(id, name, email, phone, address, isPublished, createdAt);

  @override
  String toString() => 'PharmacyData(id: $id, name: $name, email: $email, phone: $phone, address: $address, isPublished: $isPublished, createdAt: $createdAt)';
}

@JsonSerializable()
class UserData {
  final int id;
  final String name;
  final String email;
  final String role;
  final int pharmacyId;
  final int? branchId;
  final String createdAt;

  const UserData({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.pharmacyId,
    this.branchId,
    required this.createdAt,
  });

  factory UserData.fromJson(Map<String, dynamic> json) => _$UserDataFromJson(json);
  Map<String, dynamic> toJson() => _$UserDataToJson(this);

  UserData copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    int? pharmacyId,
    int? branchId,
    String? createdAt,
  }) {
    return UserData(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      pharmacyId: pharmacyId ?? this.pharmacyId,
      branchId: branchId ?? this.branchId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserData &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          email == other.email &&
          role == other.role &&
          pharmacyId == other.pharmacyId &&
          branchId == other.branchId &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(id, name, email, role, pharmacyId, branchId, createdAt);

  @override
  String toString() => 'UserData(id: $id, name: $name, email: $email, role: $role, pharmacyId: $pharmacyId, branchId: $branchId, createdAt: $createdAt)';
}

@JsonSerializable()
class BranchData {
  final int id;
  final int pharmacyId;
  final String name;
  final String? address;
  final double? lat;
  final double? lng;
  final String? phone;
  final bool is24h;
  final Map<String, dynamic>? workingHours;
  final bool isPublished;
  final String createdAt;

  const BranchData({
    required this.id,
    required this.pharmacyId,
    required this.name,
    this.address,
    this.lat,
    this.lng,
    this.phone,
    this.is24h = false,
    this.workingHours,
    this.isPublished = false,
    required this.createdAt,
  });

  factory BranchData.fromJson(Map<String, dynamic> json) => _$BranchDataFromJson(json);
  Map<String, dynamic> toJson() => _$BranchDataToJson(this);

  BranchData copyWith({
    int? id,
    int? pharmacyId,
    String? name,
    String? address,
    double? lat,
    double? lng,
    String? phone,
    bool? is24h,
    Map<String, dynamic>? workingHours,
    bool? isPublished,
    String? createdAt,
  }) {
    return BranchData(
      id: id ?? this.id,
      pharmacyId: pharmacyId ?? this.pharmacyId,
      name: name ?? this.name,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      phone: phone ?? this.phone,
      is24h: is24h ?? this.is24h,
      workingHours: workingHours ?? this.workingHours,
      isPublished: isPublished ?? this.isPublished,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BranchData &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          pharmacyId == other.pharmacyId &&
          name == other.name &&
          address == other.address &&
          lat == other.lat &&
          lng == other.lng &&
          phone == other.phone &&
          is24h == other.is24h &&
          workingHours == other.workingHours &&
          isPublished == other.isPublished &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(id, pharmacyId, name, address, lat, lng, phone, is24h, workingHours, isPublished, createdAt);

  @override
  String toString() => 'BranchData(id: $id, pharmacyId: $pharmacyId, name: $name, address: $address, lat: $lat, lng: $lng, phone: $phone, is24h: $is24h, workingHours: $workingHours, isPublished: $isPublished, createdAt: $createdAt)';
}