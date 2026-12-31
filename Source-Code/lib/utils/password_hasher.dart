import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';

/// Salted HMAC-SHA256 password hasher using the official `crypto` package
/// and `Random.secure()` for per-account salts and verification codes.
abstract final class PasswordHasher {
  static const int defaultIterations = 12000;
  static const int _saltBytes = 16;

  static String generateSalt() {
    final random = math.Random.secure();
    final bytes = List<int>.generate(_saltBytes, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String generateOtpCode() {
    final random = math.Random.secure();
    return (100000 + random.nextInt(900000)).toString();
  }

  static String generateSessionToken() {
    final random = math.Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hashPassword(
    String password, {
    required String salt,
    int iterations = defaultIterations,
  }) {
    final key = utf8.encode(password);
    final saltBytes = utf8.encode(salt);
    final hmac = Hmac(sha256, key);

    var digest = hmac.convert(saltBytes).bytes;
    for (var i = 1; i < iterations; i++) {
      digest = hmac.convert([...digest, ...saltBytes]).bytes;
    }
    return base64UrlEncode(digest);
  }

  static bool verifyPassword({
    required String password,
    required String salt,
    required String expectedHash,
    int iterations = defaultIterations,
  }) {
    final actual = hashPassword(
      password,
      salt: salt,
      iterations: iterations,
    );
    return _constantTimeEquals(actual, expectedHash);
  }

  static bool _constantTimeEquals(String a, String b) {
    final bytesA = utf8.encode(a);
    final bytesB = utf8.encode(b);
    if (bytesA.length != bytesB.length) return false;
    var diff = 0;
    for (var i = 0; i < bytesA.length; i++) {
      diff |= bytesA[i] ^ bytesB[i];
    }
    return diff == 0;
  }
}
