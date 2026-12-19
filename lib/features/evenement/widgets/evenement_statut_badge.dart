import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_x.dart';
import '../evenement_strings.dart';
import '../models/evenement.dart';

/// Badge de statut d'un événement (À venir / En cours / Passé).
class EvenementStatutBadge extends StatelessWidget {
  final Evenement evenement;

  const EvenementStatutBadge({super.key, required this.evenement});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    String label;
    Color bg;
    Color fg;

    if (evenement.isOngoing) {
      label = EvenementStrings.badgeOngoing;
      bg = isDark ? AppColors.darkTile : AppColors.lightTile;
      fg = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    } else if (evenement.isUpcoming) {
      label = EvenementStrings.badgeUpcoming;
      bg = isDark ? AppColors.darkAmberBackground : AppColors.lightAmberBackground;
      fg = isDark ? AppColors.darkAmberText : AppColors.lightAmberText;
    } else {
      label = EvenementStrings.badgePast;
      bg = isDark
          ? AppColors.darkCard.withAlpha(180)
          : AppColors.lightCard.withAlpha(200);
      fg = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
