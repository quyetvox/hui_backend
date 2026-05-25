import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';
import 'package:hui_backend/domain/core/configs/env.dart';

class SecurityService {
  static String secret = API_SECRET_KEY;

  static Key get _key {
    if (secret.isEmpty) {
      secret = 'default_secret_key_32_chars_long'; // 32 chars
    } else if (secret.length < 32) {
      secret = secret.padRight(32, '0');
    } else if (secret.length > 32) {
      secret = secret.substring(0, 32);
    }
    return Key.fromUtf8(secret);
  }

  /// Encrypts the [text] using AES-256 (CBC).
  static String encrypt(String text) {
    final iv = IV.fromSecureRandom(16);
    final encrypter = Encrypter(AES(_key, mode: AESMode.cbc));
    final encrypted = encrypter.encrypt(text, iv: iv);
    return '${iv.base64}.${encrypted.base64}';
  }

  /// Decrypts the [base64Text] using AES-256 (CBC).
  static String decrypt(String base64Text) {
    final parts = base64Text.split('.');
    if (parts.length != 2) return base64Text;
    
    final iv = IV.fromBase64(parts[0]);
    final encrypter = Encrypter(AES(_key, mode: AESMode.cbc));
    final decrypted = encrypter.decrypt64(parts[1], iv: iv);
    return decrypted;
  }

  /// Generates an HMAC-SHA256 signature for the given [message].
  static String generateSignature(String message) {
    final key = utf8.encode(secret);
    final bytes = utf8.encode(message);
    final hmacSha256 = Hmac(sha256, key);
    final digest = hmacSha256.convert(bytes);
    return digest.toString();
  }

  /// Validates if the [signature] is valid for the given [message] and [secret].
  static bool validateSignature(
      String message, String signature) {
    final expectedSignature = generateSignature(message);
    return expectedSignature == signature;
  }
}
