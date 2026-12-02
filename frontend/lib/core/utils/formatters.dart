import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final NumberFormat _intFormat = NumberFormat('#,##0', 'id_ID');

  static String number(int value) {
    return _intFormat.format(value);
  }

  static String percentage(int value, int total) {
    if (total <= 0) return '0%';
    final pct = (value / total) * 100;
    if (pct == pct.roundToDouble()) {
      return '${pct.toInt()}%';
    }
    return '${pct.toStringAsFixed(1)}%';
  }

  static String formatDate(String? isoDate) {
    if (isoDate == null || isoDate.trim().isEmpty) return '-';
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return isoDate;
    return DateFormat('dd/MM/yyyy').format(parsed);
  }

  static String formatIsoDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String formatRtRw(String rt, String rw) {
    final cleanRt = rt.trim();
    final cleanRw = rw.trim();
    return 'RT $cleanRt / RW $cleanRw';
  }

  static String greetingByTime([DateTime? dateTime]) {
    final hour = (dateTime ?? DateTime.now()).hour;
    if (hour >= 4 && hour < 11) return 'Selamat Pagi';
    if (hour >= 11 && hour < 15) return 'Selamat Siang';
    if (hour >= 15 && hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  static String formatIndonesianFullDate(DateTime date) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const months = [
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
    final dayName = days[(date.weekday - 1).clamp(0, 6)];
    final monthName = months[(date.month - 1).clamp(0, 11)];
    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  static String formatRelativeTime(DateTime? timestamp) {
    if (timestamp == null) return '-';
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.isNegative || diff.inSeconds < 60) {
      return 'Baru saja';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit lalu';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours} jam lalu';
    }
    if (diff.inDays == 1) {
      return 'Kemarin';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays} hari lalu';
    }
    return DateFormat('dd/MM/yyyy').format(timestamp);
  }
}

class AppValidators {
  AppValidators._();

  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi.';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi.';
    }
    if (!_isValidEmail(value.trim())) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  static String? exact16Digits(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi.';
    }
    final digits = value.trim();
    if (digits.length != 16 || !_isAsciiDigitsOnly(digits)) {
      return '$label harus terdiri dari tepat 16 digit angka.';
    }
    return null;
  }

  static String? maxLength(String? value, int max, String label) {
    if (value != null && value.trim().length > max) {
      return '$label maksimal $max karakter.';
    }
    return null;
  }

  static String? optionalPostalCode(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final trimmed = value.trim();
    if (trimmed.length > 10) {
      return 'Kode Pos maksimal 10 karakter.';
    }
    if (!_isAsciiDigitsOnly(trimmed)) {
      return 'Kode Pos hanya boleh berisi angka.';
    }
    return null;
  }

  static String? optionalPhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final trimmed = value.trim();
    if (trimmed.length > 20) {
      return 'Nomor telepon maksimal 20 karakter.';
    }
    return null;
  }

  static bool _isAsciiDigitsOnly(String input) {
    if (input.isEmpty) return false;
    for (final codeUnit in input.codeUnits) {
      if (codeUnit < 48 || codeUnit > 57) {
        return false;
      }
    }
    return true;
  }

  static bool _isValidEmail(String input) {
    for (final codeUnit in input.codeUnits) {
      if (codeUnit <= 32) return false;
    }
    final parts = input.split('@');
    if (parts.length != 2) return false;
    final local = parts[0];
    final domain = parts[1];
    if (local.isEmpty || domain.isEmpty) return false;
    final dotIndex = domain.indexOf('.');
    return dotIndex > 0 && dotIndex < domain.length - 1;
  }

  static String? serverUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'URL Server wajib diisi.';
    }
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      return 'Gunakan format URL valid, misal http://192.168.1.10:8000/api';
    }
    return null;
  }
}
