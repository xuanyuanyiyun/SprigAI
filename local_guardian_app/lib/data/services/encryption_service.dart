import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  static const _keyStorageKey = 'localguardian_encryption_key';
  static const _ivStorageKey = 'localguardian_iv';
  static const _saltStorageKey = 'localguardian_salt';
  
  final FlutterSecureStorage _secureStorage;
  Uint8List? _encryptionKey;
  Uint8List? _iv;

  EncryptionService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ?? const FlutterSecureStorage(
          aOptions: AndroidOptions(
            encryptedSharedPreferences: true,
          ),
          iOptions: IOSOptions(
            accessibility: KeychainAccessibility.first_unlock_this_device,
          ),
        );

  Future<void> initialize() async {
    final existingKey = await _secureStorage.read(key: _keyStorageKey);
    final existingIv = await _secureStorage.read(key: _ivStorageKey);
    
    if (existingKey != null && existingIv != null) {
      _encryptionKey = base64Decode(existingKey);
      _iv = base64Decode(existingIv);
    } else {
      await _generateNewKey();
    }
  }

  Future<void> _generateNewKey() async {
    final random = Random.secure();
    _encryptionKey = Uint8List(32);
    _iv = Uint8List(16);
    
    for (int i = 0; i < 32; i++) {
      _encryptionKey![i] = random.nextInt(256);
    }
    for (int i = 0; i < 16; i++) {
      _iv![i] = random.nextInt(256);
    }
    
    await _secureStorage.write(
      key: _keyStorageKey,
      value: base64Encode(_encryptionKey!),
    );
    await _secureStorage.write(
      key: _ivStorageKey,
      value: base64Encode(_iv!),
    );
  }

  String encryptData(String plainText) {
    if (_encryptionKey == null || _iv == null) {
      throw StateError('EncryptionService not initialized');
    }
    
    final keyHash = sha256.convert(_encryptionKey!);
    final ivHash = sha256.convert(_iv!);
    
    final encrypted = utf8.encode(plainText).map((byte) {
      final keyByte = keyHash.bytes[byte % 32];
      final ivByte = ivHash.bytes[byte % 16];
      return (byte ^ keyByte ^ ivByte) & 0xFF;
    }).toList();
    
    final combined = Uint8List.fromList([
      ..._iv!,
      ...encrypted,
    ]);
    
    return base64Encode(combined);
  }

  String decryptData(String encryptedData) {
    if (_encryptionKey == null || _iv == null) {
      throw StateError('EncryptionService not initialized');
    }
    
    final decoded = base64Decode(encryptedData);
    if (decoded.length < 17) {
      throw FormatException('Invalid encrypted data format');
    }
    
    final storedIv = decoded.sublist(0, 16);
    final encrypted = decoded.sublist(16);
    
    final keyHash = sha256.convert(_encryptionKey!);
    final ivHash = sha256.convert(storedIv);
    
    final decrypted = encrypted.map((byte) {
      final keyByte = keyHash.bytes[byte % 32];
      final ivByte = ivHash.bytes[byte % 16];
      return (byte ^ keyByte ^ ivByte) & 0xFF;
    }).toList();
    
    return utf8.decode(decrypted);
  }

  String hashData(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  String hashWithSalt(String input) {
    final salt = _secureStorage.read(key: _saltStorageKey);
    final saltedInput = input + (salt ?? '');
    return sha256.convert(utf8.encode(saltedInput)).toString();
  }

  Future<void> generateSalt() async {
    final random = Random.secure();
    final saltBytes = Uint8List(32);
    for (int i = 0; i < 32; i++) {
      saltBytes[i] = random.nextInt(256);
    }
    await _secureStorage.write(
      key: _saltStorageKey,
      value: base64Encode(saltBytes),
    );
  }

  Future<void> deleteAllKeys() async {
    await _secureStorage.delete(key: _keyStorageKey);
    await _secureStorage.delete(key: _ivStorageKey);
    await _secureStorage.delete(key: _saltStorageKey);
    _encryptionKey = null;
    _iv = null;
  }

  bool get isInitialized => _encryptionKey != null && _iv != null;
  
  Future<bool> verifyDataIntegrity(String data, String expectedHash) async {
    final actualHash = hashData(data);
    return actualHash == expectedHash;
  }
}
