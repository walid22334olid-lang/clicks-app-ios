import 'dart:convert';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';
import 'package:pointycastle/export.dart';
import 'dart:math';

class EncryptionService {
  static final EncryptionService instance = EncryptionService._internal();
  factory EncryptionService() => instance;
  EncryptionService._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  encrypt.Key? _encryptionKey;
  bool _isInitialized = false;

  // Storage keys
  static const String _keyStorageKey = 'user_encryption_key';
  static const String _ivStorageKey = 'user_encryption_iv';

  // Initialize encryption service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Try to load existing key
      final storedKey = await _secureStorage.read(key: _keyStorageKey);
      
      if (storedKey != null) {
        _encryptionKey = encrypt.Key.fromBase64(storedKey);
      } else {
        // Generate new key if none exists
        await generateNewKey();
      }

      _isInitialized = true;
    } catch (e) {
      print('Error initializing encryption service: $e');
      // Generate new key on error
      await generateNewKey();
      _isInitialized = true;
    }
  }

  // Generate new encryption key
  Future<void> generateNewKey() async {
    try {
      // Generate secure random 256-bit key
      final key = encrypt.Key.fromSecureRandom(32); // 32 bytes = 256 bits
      _encryptionKey = key;

      // Store key securely
      await _secureStorage.write(
        key: _keyStorageKey,
        value: key.base64,
      );
    } catch (e) {
      print('Error generating encryption key: $e');
      rethrow;
    }
  }

  // Encrypt text message
  Future<String> encryptMessage(String plainText) async {
    if (!_isInitialized || _encryptionKey == null) {
      await initialize();
    }

    try {
      // Generate random IV for each message
      final iv = encrypt.IV.fromSecureRandom(16); // 16 bytes = 128 bits
      
      // Create encrypter with AES-256-GCM mode
      final encrypter = encrypt.Encrypter(
        encrypt.AES(_encryptionKey!, mode: encrypt.AESMode.gcm),
      );

      // Encrypt the message
      final encrypted = encrypter.encrypt(plainText, iv: iv);

      // Combine IV and encrypted data
      final combined = {
        'iv': iv.base64,
        'data': encrypted.base64,
      };

      return jsonEncode(combined);
    } catch (e) {
      print('Error encrypting message: $e');
      rethrow;
    }
  }

  // Decrypt text message
  Future<String> decryptMessage(String encryptedText) async {
    if (!_isInitialized || _encryptionKey == null) {
      await initialize();
    }

    try {
      // Parse the combined data
      final combined = jsonDecode(encryptedText) as Map<String, dynamic>;
      final iv = encrypt.IV.fromBase64(combined['iv'] as String);
      final encryptedData = encrypt.Encrypted.fromBase64(combined['data'] as String);

      // Create encrypter with AES-256-GCM mode
      final encrypter = encrypt.Encrypter(
        encrypt.AES(_encryptionKey!, mode: encrypt.AESMode.gcm),
      );

      // Decrypt the message
      final decrypted = encrypter.decrypt(encryptedData, iv: iv);

      return decrypted;
    } catch (e) {
      print('Error decrypting message: $e');
      return '[Encrypted Message]';
    }
  }

  // Encrypt file data
  Future<Uint8List> encryptFileData(Uint8List fileData) async {
    if (!_isInitialized || _encryptionKey == null) {
      await initialize();
    }

    try {
      // Generate random IV
      final iv = encrypt.IV.fromSecureRandom(16);
      
      // Create encrypter
      final encrypter = encrypt.Encrypter(
        encrypt.AES(_encryptionKey!, mode: encrypt.AESMode.cbc),
      );

      // Encrypt file data
      final encrypted = encrypter.encryptBytes(fileData, iv: iv);

      // Combine IV and encrypted data
      final combined = Uint8List.fromList([...iv.bytes, ...encrypted.bytes]);

      return combined;
    } catch (e) {
      print('Error encrypting file data: $e');
      rethrow;
    }
  }

  // Decrypt file data
  Future<Uint8List> decryptFileData(Uint8List encryptedData) async {
    if (!_isInitialized || _encryptionKey == null) {
      await initialize();
    }

    try {
      // Extract IV (first 16 bytes)
      final iv = encrypt.IV(Uint8List.fromList(encryptedData.sublist(0, 16)));
      
      // Extract encrypted data (remaining bytes)
      final encrypted = encrypt.Encrypted(
        Uint8List.fromList(encryptedData.sublist(16)),
      );

      // Create encrypter
      final encrypter = encrypt.Encrypter(
        encrypt.AES(_encryptionKey!, mode: encrypt.AESMode.cbc),
      );

      // Decrypt file data
      final decrypted = encrypter.decryptBytes(encrypted, iv: iv);

      return Uint8List.fromList(decrypted);
    } catch (e) {
      print('Error decrypting file data: $e');
      rethrow;
    }
  }

  // Generate hash for data integrity
  String generateHash(String data) {
    final bytes = utf8.encode(data);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Verify hash
  bool verifyHash(String data, String hash) {
    final computedHash = generateHash(data);
    return computedHash == hash;
  }

  // Generate RSA key pair for user (for future end-to-end encryption between users)
  Future<Map<String, String>> generateRSAKeyPair() async {
    try {
      final keyGen = RSAKeyGenerator();
      final secureRandom = FortunaRandom();

      // Seed the random number generator
      final random = Random.secure();
      final seeds = List<int>.generate(32, (_) => random.nextInt(256));
      secureRandom.seed(KeyParameter(Uint8List.fromList(seeds)));

      // Generate key pair
      final params = RSAKeyGeneratorParameters(
        BigInt.parse('65537'), // public exponent
        2048, // key size
        64, // certainty
      );

      keyGen.init(ParametersWithRandom(params, secureRandom));
      final pair = keyGen.generateKeyPair();

      // Extract keys
      final publicKey = pair.publicKey as RSAPublicKey;
      final privateKey = pair.privateKey as RSAPrivateKey;

      // Convert to PEM format
      final publicKeyPem = _encodePublicKeyToPem(publicKey);
      final privateKeyPem = _encodePrivateKeyToPem(privateKey);

      // Store private key securely
      await _secureStorage.write(
        key: 'rsa_private_key',
        value: privateKeyPem,
      );

      return {
        'publicKey': publicKeyPem,
        'privateKey': privateKeyPem,
      };
    } catch (e) {
      print('Error generating RSA key pair: $e');
      rethrow;
    }
  }

  // Encode RSA public key to PEM format
  String _encodePublicKeyToPem(RSAPublicKey publicKey) {
    final modulus = publicKey.modulus!;
    final exponent = publicKey.exponent!;
    
    final modulusBytes = _encodeBigInt(modulus);
    final exponentBytes = _encodeBigInt(exponent);
    
    final encoded = base64.encode([...modulusBytes, ...exponentBytes]);
    return '-----BEGIN PUBLIC KEY-----\n$encoded\n-----END PUBLIC KEY-----';
  }

  // Encode RSA private key to PEM format
  String _encodePrivateKeyToPem(RSAPrivateKey privateKey) {
    final modulus = privateKey.modulus!;
    final privateExponent = privateKey.privateExponent!;
    
    final modulusBytes = _encodeBigInt(modulus);
    final exponentBytes = _encodeBigInt(privateExponent);
    
    final encoded = base64.encode([...modulusBytes, ...exponentBytes]);
    return '-----BEGIN PRIVATE KEY-----\n$encoded\n-----END PRIVATE KEY-----';
  }

  // Encode BigInt to bytes
  List<int> _encodeBigInt(BigInt number) {
    final bytes = <int>[];
    var n = number;
    while (n > BigInt.zero) {
      bytes.insert(0, (n & BigInt.from(0xff)).toInt());
      n = n >> 8;
    }
    return bytes;
  }

  // Clear all encryption keys (for logout or account deletion)
  Future<void> clearKeys() async {
    try {
      await _secureStorage.delete(key: _keyStorageKey);
      await _secureStorage.delete(key: _ivStorageKey);
      await _secureStorage.delete(key: 'rsa_private_key');
      _encryptionKey = null;
      _isInitialized = false;
    } catch (e) {
      print('Error clearing encryption keys: $e');
    }
  }

  // Check if encryption is initialized
  bool get isInitialized => _isInitialized;

  // Get current encryption key (for backup purposes only)
  Future<String?> getEncryptionKeyBackup() async {
    return await _secureStorage.read(key: _keyStorageKey);
  }

  // Restore encryption key from backup
  Future<void> restoreEncryptionKey(String keyBackup) async {
    try {
      _encryptionKey = encrypt.Key.fromBase64(keyBackup);
      await _secureStorage.write(
        key: _keyStorageKey,
        value: keyBackup,
      );
      _isInitialized = true;
    } catch (e) {
      print('Error restoring encryption key: $e');
      rethrow;
    }
  }
}
