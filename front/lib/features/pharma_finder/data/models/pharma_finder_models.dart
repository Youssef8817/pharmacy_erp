import 'package:collection/collection.dart';
import 'package:front/core/json_helpers.dart';

/// One aggregated search-log row from `GET /v1/search-insights`.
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

  factory SearchInsight.fromJson(Map<String, dynamic> json) {
    return SearchInsight(
      query: asStringOr(json['query'], ''),
      searchCount: asIntOr(json['search_count'], 0),
      successfulSearches: asIntOr(json['successful_searches'], 0),
      successRate: asDoubleOr(json['success_rate'], 0),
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
  int get hashCode =>
      Object.hash(query, searchCount, successfulSearches, successRate);
}

class SearchInsightsResponse {
  final int periodDays;
  final List<SearchInsight> insights;

  const SearchInsightsResponse({
    required this.periodDays,
    required this.insights,
  });

  factory SearchInsightsResponse.fromJson(Map<String, dynamic> json) {
    return SearchInsightsResponse(
      periodDays: asIntOr(json['period_days'], 0),
      insights: asList(json['insights'], SearchInsight.fromJson),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchInsightsResponse &&
          runtimeType == other.runtimeType &&
          periodDays == other.periodDays &&
          const ListEquality<SearchInsight>().equals(insights, other.insights);

  @override
  int get hashCode => Object.hash(periodDays, Object.hashAll(insights));
}

/// Onboarding payload for `POST /v1/onboarding` (pharmacy + owner + branch).
class OnboardRequest {
  final String pharmacyName;
  final String pharmacyEmail;
  final String? pharmacyPhone;
  final String? pharmacyAddress;
  final String ownerName;
  final String ownerEmail;
  final String ownerPassword;
  final String branchName;

  const OnboardRequest({
    required this.pharmacyName,
    required this.pharmacyEmail,
    this.pharmacyPhone,
    this.pharmacyAddress,
    required this.ownerName,
    required this.ownerEmail,
    required this.ownerPassword,
    required this.branchName,
  });

  Map<String, dynamic> toJson() => {
    'pharmacy_name': pharmacyName,
    'pharmacy_email': pharmacyEmail,
    if (pharmacyPhone != null) 'pharmacy_phone': pharmacyPhone,
    if (pharmacyAddress != null) 'pharmacy_address': pharmacyAddress,
    'owner_name': ownerName,
    'owner_email': ownerEmail,
    'owner_password': ownerPassword,
    'owner_password_confirmation': ownerPassword,
    'branch_name': branchName,
  };

  @override
  String toString() =>
      'OnboardRequest(pharmacy: $pharmacyName, owner: $ownerEmail)';
}
