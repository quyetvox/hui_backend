import 'package:hui_backend/domain/core/configs/env.dart';
import 'package:hui_backend/domain/tools/diacritic.dart';

extension ExtentionDateTime on DateTime {
  int get dateTimeToInt => millisecondsSinceEpoch;
  String get dateTimeToString => toIso8601String();
  String get dateToString =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}

extension ExtentionInt on int {
  DateTime get intToDateTime => DateTime.fromMillisecondsSinceEpoch(this);
}

extension ExtentionNum on num {
  DateTime get numToDateTime => DateTime.fromMillisecondsSinceEpoch(toInt());
}

extension ExtentionString on String? {
  String get sku => Diacritic.toSlugFast(this ?? '');
  String get formatPath =>
      Diacritic.toSlug(this ?? '', separator: '_', preserve: '/');
  String get formatFileName => Diacritic.toSlug(this ?? '', preserve: '.');

  /// convert string to DateTime, check is number then convert to datetime
  int get stringToTimeStamp {
    try {
      if (this == null) return DateTime.now().millisecondsSinceEpoch;
      if (!isValidNumber) return DateTime.now().millisecondsSinceEpoch;
      return stringToInt();
    } catch (e) {
      return DateTime.now().millisecondsSinceEpoch;
    }
  }

  /// convert string to DateTime, return current time if conversion fails
  DateTime get stringToDateTime {
    try {
      if (this == null) return DateTime.now();
      if (!isValidDateTime) return DateTime.now();
      final dateTime = DateTime.parse(this!);
      return dateTime;
    } catch (e) {
      return DateTime.now();
    }
  }

  /// convert string to date utc
  DateTime get stringToDateLocal {
    final utcOffset = Duration(hours: int.parse(UTC));
    try {
      if (this == null) return DateTime.now().add(utcOffset);
      if (!isValidDateTime) return DateTime.now().add(utcOffset);
      final dateTime = DateTime.parse(this!);
      return dateTime.add(utcOffset);
    } catch (e) {
      return DateTime.now().add(utcOffset);
    }
  }

  /// validate if a string is a valid number
  bool get isValidNumber {
    final numValue = num.tryParse(this ?? '0');
    return numValue != null && numValue >= 0;
  }

  bool get isEmail {
    if (this == null) return false;
    if (this!.isEmpty) return false;
    return this!.contains('@');
  }

  ///validate if a string is a valid datetime
  bool get isValidDateTime {
    try {
      DateTime.parse(this ?? '');
      return true;
    } catch (e) {
      return false;
    }
  }

  /// convert string to num, return 0 if conversion fails
  num get stringToNum {
    final numValue = num.tryParse(this ?? '0');
    return numValue ?? 0;
  }

  /// convert string to int, return 0 if conversion fails
  int stringToInt({int defaultValue = 0}) {
    final intValue = int.tryParse(this ?? '$defaultValue');
    return intValue ?? defaultValue;
  }

  /// convert string to List, return [] if conversion fails
  List<String> toList({String separator = ','}) {
    if (this == null || this!.isEmpty) return [];
    return this!.split(separator).map((e) => e.trim()).toList();
  }

  /// convert string to currency, ngăn cách nhau bởi dấu chấm, không có phần thập phân
  String get toCurrency {
    if (this == null || this!.isEmpty) return '0';
    final numValue = num.tryParse(this ?? '0') ?? 0;
    final intValue = numValue.toInt();
    final formatted = intValue.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
    return formatted;
  }

  /// remove currency, bỏ '.' khỏi chuỗi
  String get removeCurrency => this?.replaceAll('.', '') ?? '0';
}

extension ExtensionList<T> on List<T> {
  Iterable<T> distinctBy(Object Function(T e) getCompareValue) {
    final idSet = <Object>{};
    final distinct = <T>[];
    for (final d in this) {
      if (idSet.add(getCompareValue(d))) {
        distinct.add(d);
      }
    }
    return distinct;
  }

  Iterable<T> replaceLast(T element) {
    last = element;
    return this;
  }

  /// Find the first element that matches the condition
  T? firstWhereOrNull(bool Function(T element) test) {
    try {
      return firstWhere(test);
    } catch (e) {
      return null;
    }
  }
}
