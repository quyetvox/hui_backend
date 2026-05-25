import 'dart:convert';
import 'dart:math';

import 'package:bcrypt/bcrypt.dart';
import 'package:crypto/crypto.dart';

class HasherService {
  const HasherService();

  static String hashPassword(String password) {
    return BCrypt.hashpw(password, BCrypt.gensalt());
  }

  static bool checkPassword(String password, String hashedPassword) {
    return BCrypt.checkpw(password, hashedPassword);
  }

  static String generatePassword(int length) {
    if (length < 3) {
      throw ArgumentError(
        'Password length must be at least 3 characters',
      );
    }

    const lowercase = 'abcdefghijklmnopqrstuvwxyz';
    const uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const numbers = '0123456789';
    const specials = r'!@#$%^&*()-_=+[]{}<>?';

    final random = Random.secure();
    final chars = <String>[];

    // BẮT BUỘC: ít nhất 1 chữ thường + 1 số
    chars.add(lowercase[random.nextInt(lowercase.length)]);
    chars.add(numbers[random.nextInt(numbers.length)]);

    // TÙY CHỌN: tối đa 1 chữ hoa
    if (length >= 4 && random.nextBool()) {
      chars.add(uppercase[random.nextInt(uppercase.length)]);
    }

    // TÙY CHỌN: tối đa 1 ký tự đặc biệt
    if (length >= 5 && random.nextBool()) {
      chars.add(specials[random.nextInt(specials.length)]);
    }

    // Các ký tự còn lại CHỈ lấy từ lowercase + numbers
    const baseChars = lowercase + numbers;

    while (chars.length < length) {
      chars.add(baseChars[random.nextInt(baseChars.length)]);
    }

    // Shuffle để tránh pattern
    chars.shuffle(random);

    return chars.join();
  }

  static String generateToken([int length = 32]) {
    final random = Random.secure();
    final bytes = List<int>.generate(
      length,
      (_) => random.nextInt(256),
    );

    return base64Url.encode(bytes);
  }

  static String hashToken(String token) {
    return sha256.convert(utf8.encode(token)).toString();
  }
}
