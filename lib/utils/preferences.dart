import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Preferences {
  static const _preferencesBox = '_ordaRidesPreferences-06.09.2025';
  final Box<Object> _box;

  Preferences._(this._box);

  static Future<Preferences> getInstance() async {
    const secureStorage = FlutterSecureStorage(
      aOptions: AndroidOptions(
        encryptedSharedPreferences: true,
      ),
    );
    String? encryptionKeyString = await secureStorage.read(key: 'key');

    if (encryptionKeyString == null) {
      final key = Hive.generateSecureKey();
      await secureStorage.write(
        key: 'key',
        value: base64UrlEncode(key),
      );
      encryptionKeyString = await secureStorage.read(key: 'key');
    }

    final encryptionKey = base64Url.decode(encryptionKeyString!);
    final box = await Hive.openBox<Object>(
      _preferencesBox,
      encryptionCipher: HiveAesCipher(encryptionKey),
    );
    return Preferences._(box);
  }

  T getValue<T>(Object key, {T? defaultValue}) =>
      _box.get(key, defaultValue: defaultValue) as T;

  Future<void> setValue<T>(Object key, T value) => _box.put(key, value!);

  Future<void> removeValue(Object key) => _box.delete(key);

  bool containsKey(Object key) => _box.containsKey(key);

  Future<void> clear() => _box.clear();
}