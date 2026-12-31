import 'dart:math' as math;

abstract final class IdGenerator {
  static final math.Random _random = math.Random();
  static int _counter = 0;

  static String nextId(String prefix) {
    _counter += 1;
    final millis = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final suffix = _random.nextInt(46656).toRadixString(36).padLeft(3, '0');
    return '${prefix}_${millis}_${_counter}_$suffix';
  }

  static String nextReceiptNumber({DateTime? date}) {
    final now = date ?? DateTime.now();
    final year = now.year.toString();
    final month = now.month.toString().padLeft(2, '0');
    final code = (_random.nextInt(9000) + 1000).toString();
    return 'DNR-$year$month-$code';
  }
}
