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

  static String formatRtRw(String rt, String rw) {
    final cleanRt = rt.trim();
    final cleanRw = rw.trim();
    return 'RT $cleanRt / RW $cleanRw';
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
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(value.trim())) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  static String? exact16Digits(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi.';
    }
    final digits = value.trim();
    if (!RegExp(r'^\d{16}$').hasMatch(digits)) {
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
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) {
      return 'Kode Pos hanya boleh berisi angka.';
    }
    return null;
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
