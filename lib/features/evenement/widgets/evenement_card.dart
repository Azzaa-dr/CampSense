import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/theme_x.dart';
import '../evenement_strings.dart';
import '../models/evenement.dart';
import 'evenement_statut_badge.dart';

/// Carte de résumé d'un événement dans la liste.
///
/// Affiche : nom, lieu, camping associé, date de début, statut et places.
class EvenementCard extends StatelessWidget {
  final Evenement evenement;
  final VoidCallback onTap;

  const EvenementCard({
    super.key,
    required this.evenement,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final e = evenement;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.colors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nom + badge statut
              Row(
                children: [
                  Expanded(
                    child: Text(
                      e.nom,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: context.colors.title,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  EvenementStatutBadge(evenement: e),
                ],
              ),
              const SizedBox(height: 8),

              // Lieu et camping
              Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 14, color: context.colors.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      e.campsiteName != null
                          ? '${e.lieu} · ${e.campsiteName}'
                          : e.lieu,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: context.colors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Date + durée
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 14, color: context.colors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(e.dateDebut),
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: context.colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: context.colors.tile,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      EvenementStrings.dureeLabel(e.dateDebut, e.dateFin),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: context.colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Places
              Row(
                children: [
                  Icon(Icons.people_outline_rounded,
                      size: 14, color: context.colors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    EvenementStrings.placesLabel(
                        e.placesDisponibles, e.placesInscrites),
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: e.isComplet
                          ? context.colors.danger
                          : context.colors.textSecondary,
                      fontWeight: e.isComplet ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  if (e.isComplet) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: context.colors.dangerTile,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        EvenementStrings.badgeComplet,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: context.colors.danger,
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              // Flèche droite
              Align(
                alignment: Alignment.centerRight,
                child: Icon(Icons.arrow_forward_ios_rounded,
                    size: 14, color: context.colors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final months = [
      '', 'jan', 'fév', 'mar', 'avr', 'mai', 'jun',
      'jul', 'aoû', 'sep', 'oct', 'nov', 'déc'
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month]} ${dt.year}';
  }
}
