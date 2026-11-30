import 'dart:convert';

import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  String? fieldError(String field) {
    final errors = fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  bool get hasFieldErrors => fieldErrors.isNotEmpty;

  factory ApiException.fromDioException(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const ApiException(
        message:
            'Koneksi ke server melebihi batas waktu. Periksa jaringan atau URL Server.',
      );
    }

    if (e.type == DioExceptionType.connectionError) {
      return const ApiException(
        message:
            'Tidak dapat terhubung ke server. Pastikan server Laravel aktif dan URL Server sudah benar.',
      );
    }

    final statusCode = e.response?.statusCode;
    dynamic body = e.response?.data;

    if (body is List<int>) {
      try {
        final decodedText = utf8.decode(body, allowMalformed: true);
        final decodedJson = jsonDecode(decodedText);
        if (decodedJson is Map<String, dynamic>) {
          body = decodedJson;
        }
      } catch (_) {
        // Ignore if bytes response is not JSON.
      }
    }

    if (body is Map<String, dynamic>) {
      final rawMessage = body['message']?.toString();
      final parsedFieldErrors = _parseFieldErrors(body['data']) ??
          _parseFieldErrors(body['errors']) ??
          const {};

      String message = (rawMessage != null && rawMessage.trim().isNotEmpty)
          ? rawMessage
          : _defaultMessageForStatus(statusCode);

      if (parsedFieldErrors.isNotEmpty &&
          (rawMessage == null ||
              rawMessage.toLowerCase().contains('validasi gagal'))) {
        final firstFieldMsg = parsedFieldErrors.values.first.first;
        message = firstFieldMsg;
      }

      return ApiException(
        message: message,
        statusCode: statusCode,
        fieldErrors: parsedFieldErrors,
      );
    }

    return ApiException(
      message: _defaultMessageForStatus(statusCode),
      statusCode: statusCode,
    );
  }

  static Map<String, List<String>>? _parseFieldErrors(dynamic raw) {
    if (raw is! Map) return null;

    final result = <String, List<String>>{};
    raw.forEach((key, value) {
      final field = key.toString();
      if (value is List) {
        final messages = value
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .toList();
        if (messages.isNotEmpty) {
          result[field] = messages;
        }
      } else if (value is String && value.trim().isNotEmpty) {
        result[field] = [value.trim()];
      }
    });

    return result.isEmpty ? null : result;
  }

  static String _defaultMessageForStatus(int? statusCode) {
    switch (statusCode) {
      case 401:
        return 'Sesi berakhir atau tidak terautentikasi. Silakan login kembali.';
      case 403:
        return 'Akses ditolak. Anda tidak memiliki izin untuk aksi ini.';
      case 404:
        return 'Data atau endpoint tidak ditemukan.';
      case 422:
        return 'Data yang dikirim tidak valid. Periksa kembali isian formulir.';
      case 500:
        return 'Terjadi kesalahan pada server. Coba beberapa saat lagi.';
      default:
        return 'Terjadi kesalahan jaringan. Periksa koneksi Anda dan coba lagi.';
    }
  }

  @override
  String toString() => message;
}
