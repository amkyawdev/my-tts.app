import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// API key storage. Production uses the platform secure store; tests and
/// headless hosts can swap in [KeyStore.memory].
abstract class KeyStore {
  factory KeyStore.secure({FlutterSecureStorage? storage}) = SecureKeyStore;

  factory KeyStore.memory() = MemoryKeyStore;

  Future<String?> read(String providerId);

  Future<void> write(String providerId, String value);

  Future<void> delete(String providerId);

  bool has(String providerId);
}

class SecureKeyStore implements KeyStore {
  SecureKeyStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  final Map<String, String> _memory = {};

  /// Secure storage can stall on hosts without a keyring, so calls are bounded
  /// and failures degrade to in-memory only.
  static const _opTimeout = Duration(seconds: 1);

  String _slot(String providerId) => 'tts.apiKey.$providerId';

  @override
  Future<String?> read(String providerId) async {
    final cached = _memory[providerId];
    if (cached != null && cached.isNotEmpty) return cached;
    try {
      final value = await _storage.read(key: _slot(providerId)).timeout(_opTimeout);
      if (value != null && value.isNotEmpty) {
        _memory[providerId] = value;
        return value;
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<void> write(String providerId, String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return delete(providerId);
    _memory[providerId] = trimmed;
    try {
      await _storage.write(key: _slot(providerId), value: trimmed).timeout(_opTimeout);
    } catch (_) {}
  }

  @override
  Future<void> delete(String providerId) async {
    _memory.remove(providerId);
    try {
      await _storage.delete(key: _slot(providerId)).timeout(_opTimeout);
    } catch (_) {}
  }

  @override
  bool has(String providerId) => (_memory[providerId] ?? '').isNotEmpty;
}

class MemoryKeyStore implements KeyStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String providerId) async {
    final value = _values[providerId];
    return (value == null || value.isEmpty) ? null : value;
  }

  @override
  Future<void> write(String providerId, String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _values.remove(providerId);
    } else {
      _values[providerId] = trimmed;
    }
  }

  @override
  Future<void> delete(String providerId) async => _values.remove(providerId);

  @override
  bool has(String providerId) => (_values[providerId] ?? '').isNotEmpty;
}
