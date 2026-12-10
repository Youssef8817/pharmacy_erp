// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pharma_finder_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchInsight _$SearchInsightFromJson(Map<String, dynamic> json) =>
    SearchInsight(
      query: json['query'] as String,
      searchCount: (json['searchCount'] as num).toInt(),
      successfulSearches: (json['successfulSearches'] as num).toInt(),
      successRate: (json['successRate'] as num).toDouble(),
    );

Map<String, dynamic> _$SearchInsightToJson(SearchInsight instance) =>
    <String, dynamic>{
      'query': instance.query,
      'searchCount': instance.searchCount,
      'successfulSearches': instance.successfulSearches,
      'successRate': instance.successRate,
    };

SearchInsightsResponse _$SearchInsightsResponseFromJson(
  Map<String, dynamic> json,
) => SearchInsightsResponse(
  periodDays: (json['periodDays'] as num).toInt(),
  insights: (json['insights'] as List<dynamic>)
      .map((e) => SearchInsight.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$SearchInsightsResponseToJson(
  SearchInsightsResponse instance,
) => <String, dynamic>{
  'periodDays': instance.periodDays,
  'insights': instance.insights,
};

OnboardRequest _$OnboardRequestFromJson(Map<String, dynamic> json) =>
    OnboardRequest(
      pharmacyName: json['pharmacyName'] as String,
      pharmacyEmail: json['pharmacyEmail'] as String,
      pharmacyPhone: json['pharmacyPhone'] as String?,
      pharmacyAddress: json['pharmacyAddress'] as String?,
      ownerName: json['ownerName'] as String,
      ownerEmail: json['ownerEmail'] as String,
      ownerPassword: json['ownerPassword'] as String,
      ownerPasswordConfirmation: json['ownerPasswordConfirmation'] as String,
      branchName: json['branchName'] as String,
      branchAddress: json['branchAddress'] as String?,
      branchLat: (json['branchLat'] as num?)?.toDouble(),
      branchLng: (json['branchLng'] as num?)?.toDouble(),
      branchPhone: json['branchPhone'] as String?,
      branchIs24h: json['branchIs24h'] as bool? ?? false,
      branchWorkingHours: json['branchWorkingHours'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$OnboardRequestToJson(OnboardRequest instance) =>
    <String, dynamic>{
      'pharmacyName': instance.pharmacyName,
      'pharmacyEmail': instance.pharmacyEmail,
      'pharmacyPhone': instance.pharmacyPhone,
      'pharmacyAddress': instance.pharmacyAddress,
      'ownerName': instance.ownerName,
      'ownerEmail': instance.ownerEmail,
      'ownerPassword': instance.ownerPassword,
      'ownerPasswordConfirmation': instance.ownerPasswordConfirmation,
      'branchName': instance.branchName,
      'branchAddress': instance.branchAddress,
      'branchLat': instance.branchLat,
      'branchLng': instance.branchLng,
      'branchPhone': instance.branchPhone,
      'branchIs24h': instance.branchIs24h,
      'branchWorkingHours': instance.branchWorkingHours,
    };

OnboardResponse _$OnboardResponseFromJson(Map<String, dynamic> json) =>
    OnboardResponse(
      pharmacy: PharmacyData.fromJson(json['pharmacy'] as Map<String, dynamic>),
      owner: UserData.fromJson(json['owner'] as Map<String, dynamic>),
      branch: BranchData.fromJson(json['branch'] as Map<String, dynamic>),
      apiKey: json['apiKey'] as String,
    );

Map<String, dynamic> _$OnboardResponseToJson(OnboardResponse instance) =>
    <String, dynamic>{
      'pharmacy': instance.pharmacy,
      'owner': instance.owner,
      'branch': instance.branch,
      'apiKey': instance.apiKey,
    };

PharmacyData _$PharmacyDataFromJson(Map<String, dynamic> json) => PharmacyData(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
  phone: json['phone'] as String?,
  address: json['address'] as String?,
  isPublished: json['isPublished'] as bool? ?? false,
  createdAt: json['createdAt'] as String,
);

Map<String, dynamic> _$PharmacyDataToJson(PharmacyData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'address': instance.address,
      'isPublished': instance.isPublished,
      'createdAt': instance.createdAt,
    };

UserData _$UserDataFromJson(Map<String, dynamic> json) => UserData(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
  role: json['role'] as String,
  pharmacyId: (json['pharmacyId'] as num).toInt(),
  branchId: (json['branchId'] as num?)?.toInt(),
  createdAt: json['createdAt'] as String,
);

Map<String, dynamic> _$UserDataToJson(UserData instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'role': instance.role,
  'pharmacyId': instance.pharmacyId,
  'branchId': instance.branchId,
  'createdAt': instance.createdAt,
};

BranchData _$BranchDataFromJson(Map<String, dynamic> json) => BranchData(
  id: (json['id'] as num).toInt(),
  pharmacyId: (json['pharmacyId'] as num).toInt(),
  name: json['name'] as String,
  address: json['address'] as String?,
  lat: (json['lat'] as num?)?.toDouble(),
  lng: (json['lng'] as num?)?.toDouble(),
  phone: json['phone'] as String?,
  is24h: json['is24h'] as bool? ?? false,
  workingHours: json['workingHours'] as Map<String, dynamic>?,
  isPublished: json['isPublished'] as bool? ?? false,
  createdAt: json['createdAt'] as String,
);

Map<String, dynamic> _$BranchDataToJson(BranchData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'pharmacyId': instance.pharmacyId,
      'name': instance.name,
      'address': instance.address,
      'lat': instance.lat,
      'lng': instance.lng,
      'phone': instance.phone,
      'is24h': instance.is24h,
      'workingHours': instance.workingHours,
      'isPublished': instance.isPublished,
      'createdAt': instance.createdAt,
    };
