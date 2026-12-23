import 'secure_storage_service.dart';

class NamespacedStorage implements KeyValueStorage {
  const NamespacedStorage(this._storage, this._namespace);

  final KeyValueStorage _storage;
  final String _namespace;

  @override
  Future<String?> read(String key) => _storage.read('$_namespace$key');

  @override
  Future<String?> readOrThrow(String key) =>
      _storage.readOrThrow('$_namespace$key');

  @override
  Future<void> write(String key, String value) =>
      _storage.write('$_namespace$key', value);

  @override
  Future<void> delete(String key) => _storage.delete('$_namespace$key');
}
