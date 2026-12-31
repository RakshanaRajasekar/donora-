import 'constants.dart';

abstract final class DonoraFormatters {
  static const List<String> _monthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String currency(
    double amount, {
    String currencyCode = 'USD',
    int? decimalDigits,
  }) {
    final option = CurrencyOption.byCode(currencyCode);
    final isNegative = amount < 0;
    final absAmount = amount.abs();
    final digits = decimalDigits ?? (absAmount == absAmount.truncateToDouble() ? 0 : 2);
    final fixed = absAmount.toStringAsFixed(digits);
    final parts = fixed.split('.');
    final integerPart = _addThousandsSeparators(parts[0]);
    final formatted = parts.length > 1 ? '$integerPart.${parts[1]}' : integerPart;
    return '${isNegative ? '-' : ''}${option.symbol}$formatted';
  }

  static String compactCurrency(double amount, {String currencyCode = 'USD'}) {
    final option = CurrencyOption.byCode(currencyCode);
    final isNegative = amount < 0;
    final abs = amount.abs();
    String body;
    if (abs >= 1000000) {
      body = '${(abs / 1000000).toStringAsFixed(abs >= 10000000 ? 0 : 1)}M';
    } else if (abs >= 1000) {
      body = '${(abs / 1000).toStringAsFixed(abs >= 100000 ? 0 : 1)}k';
    } else {
      body = abs.toStringAsFixed(abs == abs.truncateToDouble() ? 0 : 1);
    }
    if (body.endsWith('.0M')) body = body.replaceAll('.0M', 'M');
    if (body.endsWith('.0k')) body = body.replaceAll('.0k', 'k');
    return '${isNegative ? '-' : ''}${option.symbol}$body';
  }

  static String _addThousandsSeparators(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final positionFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }

  static String shortDate(DateTime date) {
    final month = _monthsShort[date.month - 1];
    return '$month ${date.day}, ${date.year}';
  }

  static String monthShort(DateTime date) => _monthsShort[date.month - 1];

  static String monthYear(DateTime date) {
    final month = _monthsShort[date.month - 1];
    return '$month ${date.year}';
  }

  static String isoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String relativeDate(DateTime date, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff > 1 && diff < 7) return '$diff days ago';
    if (diff == -1) return 'Tomorrow';
    if (diff < -1) return 'In ${diff.abs()} days';
    return shortDate(date);
  }

  static String daysRemaining(DateTime endDate, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final target = DateTime(endDate.year, endDate.month, endDate.day);
    final diff = target.difference(today).inDays;
    if (diff < 0) return 'Ended';
    if (diff == 0) return 'Ends today';
    if (diff == 1) return '1 day left';
    return '$diff days left';
  }

  static String percent(double ratio) {
    final clamped = (ratio * 100).clamp(0, 999);
    return '${clamped.round()}%';
  }

  static String initials(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  static String csvCell(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }
}
