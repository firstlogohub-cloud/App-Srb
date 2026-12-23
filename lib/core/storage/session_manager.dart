import 'package:flutter/foundation.dart';

import 'secure_storage_service.dart';

class AuthTokens {
  const AuthTokens({required this.access, required this.refresh});

  final String access;
  final String refresh;
}

class SessionManager {
  SessionManager(this._storage);

  final KeyValueStorage _storage;
  Future<void> _pendingWrite = Future.value();

  AuthTokens? _tokens;
  AuthTokens? get tokens => _tokens;

  VoidCallback? onExpired;
  VoidCallback? onSaveFailed;

  Future<bool> restore() async {
    final access = await _storage.read(StorageKeys.accessToken);
    final refresh = await _storage.read(StorageKeys.refreshToken);
    if (access == null || refresh == null) return false;
    if (access.isEmpty || refresh.isEmpty) return false;
    _tokens = AuthTokens(access: access, refresh: refresh);
    return true;
  }

  Future<bool> save(AuthTokens tokens) {
    _tokens = tokens;
    return _enqueue(() async {
      if (await _write(tokens) || await _write(tokens)) return true;
      await _eraseAll();
      onSaveFailed?.call();
      return false;
    });
  }

  Future<bool> clear() {
    _tokens = null;
    return _enqueue(_eraseAll);
  }

  Future<bool> _write(AuthTokens tokens) async {
    try {
      await _storage.write(StorageKeys.refreshToken, tokens.refresh);
      await _storage.write(StorageKeys.accessToken, tokens.access);
      return true;
    } on Exception {
      return false;
    }
  }

  Future<bool> _eraseAll() async {
    final access = await _erase(StorageKeys.accessToken);
    final refresh = await _erase(StorageKeys.refreshToken);
    return access && refresh;
  }

  Future<bool> _erase(String key) async {
    try {
      await _storage.delete(key);
      return true;
    } on Exception {
      try {
        await _storage.write(key, '');
        return true;
      } on Exception {
        return false;
      }
    }
  }

  Future<void> expire() async {
    if (_tokens == null) return;
    final cleared = clear();
    onExpired?.call();
    await cleared;
  }

  Future<bool> _enqueue(Future<bool> Function() write) {
    final next = _pendingWrite.then((_) => write());
    _pendingWrite = next.then((_) {}, onError: (Object _) {});
    return next;
  }
}
