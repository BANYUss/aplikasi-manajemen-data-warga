import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

class WargaAvatar extends StatelessWidget {
  const WargaAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.localFilePath,
    this.size = 44,
    this.borderRadius = 10,
  });

  final String name;
  final String? imageUrl;
  final String? localFilePath;
  final double size;
  final double borderRadius;

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    Widget buildFallback() {
      final initials = _initials;
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.primaryMuted,
          borderRadius: radius,
          border: Border.all(color: AppColors.primarySoft, width: 1),
        ),
        alignment: Alignment.center,
        child: initials.isNotEmpty
            ? Text(
                initials,
                style: AppTheme.tabularStyle(
                  fontSize: size * 0.34,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              )
            : Icon(
                Icons.person_outline,
                size: size * 0.5,
                color: AppColors.primary,
              ),
      );
    }

    if (localFilePath != null && localFilePath!.trim().isNotEmpty) {
      final file = File(localFilePath!.trim());
      return ClipRRect(
        borderRadius: radius,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border, width: 1),
            borderRadius: radius,
          ),
          child: Image.file(
            file,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => buildFallback(),
          ),
        ),
      );
    }

    if (imageUrl != null && imageUrl!.trim().isNotEmpty) {
      return ClipRRect(
        borderRadius: radius,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.neutralSoft,
            border: Border.all(color: AppColors.border, width: 1),
            borderRadius: radius,
          ),
          child: Image.network(
            imageUrl!.trim(),
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => buildFallback(),
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                width: size,
                height: size,
                color: AppColors.neutralSoft,
                alignment: Alignment.center,
                child: SizedBox(
                  width: size * 0.35,
                  height: size * 0.35,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    return buildFallback();
  }
}
