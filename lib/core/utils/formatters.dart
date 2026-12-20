/// Utilitas pemformatan mata uang Rupiah (IDR) dan tanggal berbahasa Indonesia.
class CurrencyFormatter {
  const CurrencyFormatter._();

  /// Memformat angka menjadi string Rupiah, contoh: `Rp 1.250.000`.
  static String formatIdr(
    num amount, {
    bool withSign = false,
    bool isIncome = true,
  }) {
    final isNegative = amount < 0;
    final absRounded = amount.abs().round();
    final digits = absRounded.toString();
    final formatted = 'Rp ${groupDigits(digits)}';
    if (withSign) {
      return isIncome ? '+ $formatted' : '- $formatted';
    }
    if (isNegative) {
      return '-$formatted';
    }
    return formatted;
  }

  static String groupDigits(String digits) {
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      final positionFromRight = digits.length - i;
      buffer.write(digits[i]);
      if (positionFromRight > 1 && positionFromRight % 3 == 1) {
        buffer.write('.');
      }
    }

    return buffer.toString();
  }

  /// Memformat nominal besar secara ringkas, contoh: `Rp 1,5 jt` atau `Rp 250 rb`.
  static String formatCompactIdr(num amount) {
    final absValue = amount.abs();
    final prefix = amount < 0 ? '-' : '';
    if (absValue >= 1000000000) {
      return '${prefix}Rp ${(absValue / 1000000000).toStringAsFixed(1).replaceAll('.', ',')} M';
    }
    if (absValue >= 1000000) {
      return '${prefix}Rp ${(absValue / 1000000).toStringAsFixed(1).replaceAll('.', ',')} jt';
    }
    if (absValue >= 1000) {
      return '${prefix}Rp ${(absValue / 1000).round()} rb';
    }
    return formatIdr(amount);
  }
}

class DateFormatter {
  const DateFormatter._();

  static const List<String> _dayNames = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _fullMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static String formatFullDate(DateTime date) {
    final dayName = _dayNames[date.weekday - 1];
    final monthName = _shortMonths[date.month - 1];
    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  static String formatShortDate(DateTime date) {
    final monthName = _shortMonths[date.month - 1];
    return '${date.day} $monthName ${date.year}';
  }

  static String formatDayMonth(DateTime date) {
    final monthName = _shortMonths[date.month - 1];
    return '${date.day} $monthName';
  }

  static String formatMonthYear(DateTime date) {
    final monthName = _fullMonths[date.month - 1];
    return '$monthName ${date.year}';
  }

  static String formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static String formatGroupHeader(DateTime date, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final target = DateTime(date.year, date.month, date.day);
    final diffDays = today.difference(target).inDays;

    if (diffDays == 0) return 'Hari Ini';
    if (diffDays == 1) return 'Kemarin';
    return formatFullDate(date);
  }

  static String monthKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}-$month';
  }
}
