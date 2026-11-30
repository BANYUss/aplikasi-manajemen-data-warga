import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  factory StatusBadge.role(String role) {
    final isAdmin = role.toLowerCase() == 'admin';
    return StatusBadge(
      label: isAdmin ? 'Admin' : 'Petugas',
      backgroundColor: isAdmin ? AppColors.primarySoft : AppColors.infoSoft,
      textColor: isAdmin ? AppColors.primary : AppColors.info,
      icon: isAdmin ? Icons.verified_user_outlined : Icons.badge_outlined,
    );
  }

  factory StatusBadge.wargaStatus(String status) {
    switch (status.toLowerCase()) {
      case 'aktif':
        return const StatusBadge(
          label: 'Aktif',
          backgroundColor: AppColors.successSoft,
          textColor: AppColors.success,
        );
      case 'pindah':
        return const StatusBadge(
          label: 'Pindah',
          backgroundColor: AppColors.warningSoft,
          textColor: AppColors.warning,
        );
      case 'meninggal':
        return const StatusBadge(
          label: 'Meninggal',
          backgroundColor: AppColors.dangerSoft,
          textColor: AppColors.danger,
        );
      default:
        return StatusBadge(
          label: status,
          backgroundColor: AppColors.neutralSoft,
          textColor: AppColors.textSecondary,
        );
    }
  }

  factory StatusBadge.gender(String gender) {
    final isMale = gender.toLowerCase().contains('laki');
    return StatusBadge(
      label: gender,
      backgroundColor: isMale ? AppColors.infoSoft : AppColors.roseSoft,
      textColor: isMale ? AppColors.info : AppColors.rose,
    );
  }

  factory StatusBadge.memberCount(int count) {
    final hasMembers = count > 0;
    return StatusBadge(
      label: '$count Anggota',
      backgroundColor: hasMembers ? AppColors.primarySoft : AppColors.neutralSoft,
      textColor: hasMembers ? AppColors.primary : AppColors.textSecondary,
      icon: Icons.people_outline,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: AppTheme.tabularStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
