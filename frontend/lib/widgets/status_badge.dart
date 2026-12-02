import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;
  final EdgeInsetsGeometry? padding;

  const StatusBadge({
    super.key,
    required this.status,
    this.fontSize = 11.0,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color textColor;
    String display = status;

    final lower = status.toLowerCase();

    if (lower == 'baru') {
      bg = AppColors.statusNewBg;
      textColor = AppColors.statusNewText;
      display = 'Baru';
    } else if (lower == 'diproses') {
      bg = AppColors.statusProcessingBg;
      textColor = AppColors.statusProcessingText;
      display = 'Diproses';
    } else if (lower == 'selesai') {
      bg = AppColors.statusCompletedBg;
      textColor = AppColors.statusCompletedText;
      display = 'Selesai';
    } else if (lower == 'aktif hari ini') {
      bg = AppColors.statusCompletedBg;
      textColor = AppColors.statusCompletedText;
      display = 'Aktif hari ini';
    } else if (lower == 'pelanggan baru') {
      bg = AppColors.badgeNewCustomerBg;
      textColor = AppColors.badgeNewCustomerText;
      display = 'Pelanggan baru';
    } else if (lower == 'admin' || lower == 'area admin') {
      bg = AppColors.badgeAdminBg;
      textColor = AppColors.badgeAdminText;
      display = status.toUpperCase();
    } else if (lower == 'tersedia') {
      bg = AppColors.statusCompletedBg;
      textColor = AppColors.statusCompletedText;
      display = 'Tersedia';
    } else if (lower == 'habis') {
      bg = AppColors.statusNewBg;
      textColor = AppColors.statusNewText;
      display = 'Habis';
    } else {
      bg = AppColors.chipInactive;
      textColor = AppColors.textMuted;
    }

    return Container(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        display,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: textColor,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}
