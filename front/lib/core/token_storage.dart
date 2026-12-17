import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Single owner of auth-token persistence.
///
/// The backend (Laravel Sanctum) issues one opaque bearer token at
/// login/register; there is no refresh-token pair. The token is kept in
/// secure storage for persistence across app restarts.
class TokenStorage {
  static const String accessTokenKey = 'token';
  static const String _userCacheKey = 'user_cache';
  static const String activePharmacyKey = 'active_pharmacy_id';

  final FlutterSecureStorage _storage;

  String? _sessionToken;

  TokenStorage(this._storage);

  Future<String?> readAccessToken() async {
    if (_sessionToken != null) return _sessionToken;
    return _storage.read(key: accessTokenKey);
  }

  Future<void> writeAccessToken(String token) async {
    _sessionToken = token;
    await _storage.write(key: accessTokenKey, value: token);
  }

  /// Last known profile JSON, used to restore the session while offline.
  Future<String?> readCachedUserJson() => _storage.read(key: _userCacheKey);

  Future<void> writeCachedUserJson(String json) =>
      _storage.write(key: _userCacheKey, value: json);

  /// Owner's selected pharmacy (sent as X-Pharmacy-Id by ApiClient).
  Future<int?> readActivePharmacyId() async {
    final raw = await _storage.read(key: activePharmacyKey);
    return raw == null ? null : int.tryParse(raw);
  }

  Future<void> writeActivePharmacyId(int id) =>
      _storage.write(key: activePharmacyKey, value: id.toString());

  /// Deletes the session token and cached profile (logout / expiry).
  Future<void> clear() async {
    _sessionToken = null;
    await _storage.delete(key: accessTokenKey);
    await _storage.delete(key: _userCacheKey);
    await _storage.delete(key: activePharmacyKey);
  }
}