import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_confirm_dialog.dart';
import '../../../core/widgets/cs_icon_tile.dart';
import '../../user/user_api.dart';
import '../evenement_routes.dart';
import '../evenement_strings.dart';
import '../models/evenement.dart';
import '../providers/evenement_provider.dart';
import '../widgets/evenement_statut_badge.dart';
import '../widgets/event_map_card.dart';
import '../widgets/weather_card.dart';

/// Écran de détail d'un événement avec météo et carte.
class EvenementDetailScreen extends StatefulWidget {
  final int evenementId;

  const EvenementDetailScreen({super.key, required this.evenementId});

  @override
  State<EvenementDetailScreen> createState() => _EvenementDetailScreenState();
}

class _EvenementDetailScreenState extends State<EvenementDetailScreen> {
  late Future<Evenement?> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _future = context
          .read<EvenementProvider>()
          .getEvenement(widget.evenementId);
    });
  }

  Future<void> _openEdit(Evenement evenement) async {
    final updated = await Navigator.of(context).pushNamed(
      EvenementRoutes.form,
      arguments: evenement,
    );
    if (updated == true && mounted) _reload();
  }

  Future<void> _confirmDelete(Evenement evenement, int? currentUserId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => CsConfirmDialog(
        icon: Icons.delete_rounded,
        tileVariant: CsTileVariant.danger,
        title: EvenementStrings.deleteConfirmTitle,
        message: EvenementStrings.deleteConfirmMessage(evenement.nom),
        confirmLabel: EvenementStrings.deleteConfirmButton,
        cancelLabel: 'Annuler',
        isDanger: true,
        onConfirm: () => Navigator.of(ctx).pop(true),
      ),
    );

    if (confirmed == true && mounted) {
      final success = await context.read<EvenementProvider>().deleteEvenement(
            currentUserId: currentUserId,
            evenementId: evenement.id!,
          );
      if (success && mounted) {
        Navigator.of(context).pop(true); // signal changement à la liste
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(EvenementStrings.snackbarDeleted)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.currentUserId;

    return FutureBuilder<Evenement?>(
      future: _future,
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return _scaffold(
            context,
            title: '',
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snap.hasError || snap.data == null) {
          return _scaffold(
            context,
            title: EvenementStrings.eventNotFound,
            body: Center(
              child: Text(
                EvenementStrings.eventNotFound,
                style: GoogleFonts.inter(color: context.colors.textSecondary),
              ),
            ),
          );
        }

        final e = snap.data!;
        final isOwner = currentUserId != null && e.userId == currentUserId;

        return _scaffold(
          context,
          title: e.nom,
          body: _buildBody(context, e, isOwner, currentUserId),
        );
      },
    );
  }

  Scaffold _scaffold(BuildContext context,
      {required String title, required Widget body}) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: context.colors.title,
          ),
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: context.colors.background,
      ),
      body: SafeArea(child: body),
    );
  }

  Widget _buildBody(
      BuildContext context, Evenement e, bool isOwner, int? currentUserId) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        // ---- Badge statut ----
        Row(
          children: [
            EvenementStatutBadge(evenement: e),
            if (e.isComplet) ...[
              const SizedBox(width: 8),
              _badge(context, EvenementStrings.badgeComplet,
                  context.colors.danger, context.colors.dangerTile),
            ],
          ],
        ),
        const SizedBox(height: 20),

        // ---- Bloc informations ----
        CsCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(context, EvenementStrings.detailSectionInfo),
              const SizedBox(height: 14),
              _infoRow(context, Icons.location_on_rounded,
                  EvenementStrings.labelLieu, e.lieu),
              if (e.campsiteName != null) ...[
                const SizedBox(height: 10),
                _infoRow(context, Icons.cabin_rounded,
                    EvenementStrings.labelCamping, e.campsiteName!),
              ],
              const SizedBox(height: 10),
              _infoRow(context, Icons.calendar_today_rounded,
                  EvenementStrings.labelDate,
                  _formatDateRange(e.dateDebut, e.dateFin)),
              if (e.contact != null) ...[
                const SizedBox(height: 10),
                _infoRow(context, Icons.alternate_email_rounded,
                    EvenementStrings.labelContact, e.contact!),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- Météo du jour de l'événement ----
        WeatherCard(evenement: e),
        const SizedBox(height: 14),

        // ---- Carte Localisation GPS ----
        EventMapCard(evenement: e),
        const SizedBox(height: 14),

        // ---- Description ----
        if (e.description != null) ...[
          CsCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(context, EvenementStrings.labelDescription),
                const SizedBox(height: 10),
                Text(
                  e.description!,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    height: 1.55,
                    color: context.colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // ---- Participation ----
        CsCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(context, EvenementStrings.detailSectionParticipation),
              const SizedBox(height: 14),
              _participationRow(context, e),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // ---- Actions propriétaire ----
        if (isOwner) ...[
          CsButtonSecondary(
            label: 'Modifier',
            onPressed: () => _openEdit(e),
          ),
          const SizedBox(height: 10),
          CsButtonSecondary(
            label: 'Supprimer',
            isDanger: true,
            onPressed: () => _confirmDelete(e, currentUserId),
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String label) {
    return Text(
      label,
      style: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: context.colors.textSecondary,
      ),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: context.colors.tile,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: context.colors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: context.colors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: context.colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _badge(
      BuildContext context, String label, Color fg, Color bg) {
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

  Widget _participationRow(BuildContext context, Evenement e) {
    final restantes = e.placesRestantes;
    return Row(
      children: [
        Expanded(
          child: _statBox(
            context,
            label: EvenementStrings.labelInscrits,
            value: '${e.placesInscrites}',
            icon: Icons.people_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statBox(
            context,
            label: EvenementStrings.labelPlaces,
            value: restantes == null
                ? EvenementStrings.badgeIllimite
                : '$restantes restantes',
            icon: Icons.event_seat_rounded,
            highlight: restantes != null && restantes == 0,
          ),
        ),
      ],
    );
  }

  Widget _statBox(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    bool highlight = false,
  }) {
    final bg = highlight ? context.colors.dangerTile : context.colors.tile;
    final fg = highlight ? context.colors.danger : context.colors.primary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: fg),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: fg,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateRange(DateTime debut, DateTime fin) {
    final d = _fmt(debut);
    final f = _fmt(fin);
    if (d == f) return d;
    return '$d → $f';
  }

  String _fmt(DateTime dt) {
    final months = [
      '', 'jan', 'fév', 'mar', 'avr', 'mai', 'jun',
      'jul', 'aoû', 'sep', 'oct', 'nov', 'déc'
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month]} ${dt.year}';
  }
}
