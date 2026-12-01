import '../core/utils/json_parsers.dart';

class PaginationMetaModel {
  const PaginationMetaModel({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.from,
    this.to,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int? from;
  final int? to;

  bool get hasMore => currentPage < lastPage;

  factory PaginationMetaModel.fromJson(Map<String, dynamic> json) {
    return PaginationMetaModel(
      currentPage: JsonParsers.parseInt(json['current_page'], fallback: 1),
      lastPage: JsonParsers.parseInt(json['last_page'], fallback: 1),
      perPage: JsonParsers.parseInt(json['per_page'], fallback: 10),
      total: JsonParsers.parseInt(json['total']),
      from: JsonParsers.parseNullableInt(json['from']),
      to: JsonParsers.parseNullableInt(json['to']),
    );
  }
}
