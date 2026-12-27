import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_screen_header.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../../user/user_api.dart';
import '../evenement_routes.dart';
import '../evenement_strings.dart';
import '../models/evenement.dart';
import '../providers/evenement_provider.dart';
import '../widgets/evenement_card.dart';
import 'evenement_detail_screen.dart';
import 'evenement_form_screen.dart';

/// Écran d'accueil du module Événement.
///
/// Affiche la liste des événements avec filtres : recherche, "À venir", "Mes sorties".
/// Chaque carte affiche le nom de l'événement et navigue vers le détail au tap.
class EvenementListScreen extends StatefulWidget {
  const EvenementListScreen({super.key});

  @override
  State<EvenementListScreen> createState() => _EvenementListScreenState();
}

class _EvenementListScreenState extends State<EvenementListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.currentUserId;
      context.read<EvenementProvider>().loadEvenements(currentUserId: userId);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreate() async {
    final created = await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute(
        builder: (_) => const EvenementFormScreen(),
      ),
    );
    if (created == true && mounted) {
      context
          .read<EvenementProvider>()
          .loadEvenements(currentUserId: context.currentUserId);
    }
  }

  Future<void> _openDetail(Evenement evenement) async {
    if (evenement.id == null) return;
    final changed = await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute(
        builder: (_) => EvenementDetailScreen(evenementId: evenement.id!),
      ),
    );
    if (changed == true && mounted) {
      context
          .read<EvenementProvider>()
          .loadEvenements(currentUserId: context.currentUserId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EvenementProvider>();

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---- En-tête ----
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: CsScreenHeader(
                overtitle: EvenementStrings.moduleLabel,
                title: EvenementStrings.homeTitle,
                showBrand: false,
              ),
            ),
            const SizedBox(height: 20),

            // ---- Barre de recherche ----
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: CsTextField(
                controller: _searchController,
                label: '',
                hint: EvenementStrings.searchHint,
                prefixIcon: Icons.search_rounded,
                onChanged: (q) => context
                    .read<EvenementProvider>()
                    .setSearchQuery(q),
              ),
            ),
            const SizedBox(height: 12),

            // ---- Filtres rapides ----
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _FilterRow(provider: provider),
            ),
            const SizedBox(height: 16),

            // ---- Liste ----
            Expanded(
              child: _buildList(context, provider),
            ),
          ],
        ),
      ),

      // ---- FAB Créer ----
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.primaryText,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Nouvel événement',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, EvenementProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(EvenementStrings.errorLoad,
                style: GoogleFonts.inter(color: context.colors.textSecondary)),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context
                  .read<EvenementProvider>()
                  .loadEvenements(currentUserId: context.currentUserId),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (provider.evenements.isEmpty) {
      return Center(
        child: Text(
          EvenementStrings.emptyState,
          style: GoogleFonts.inter(color: context.colors.textSecondary),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      itemCount: provider.evenements.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (_, index) {
        final e = provider.evenements[index];
        return EvenementCard(
          evenement: e,
          onTap: () => _openDetail(e),
        );
      },
    );
  }
}

/// Ligne de filtres rapides (chips).
class _FilterRow extends StatelessWidget {
  final EvenementProvider provider;

  const _FilterRow({required this.provider});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: EvenementStrings.filterUpcoming,
            isSelected: provider.upcomingOnly,
            onTap: () => context
                .read<EvenementProvider>()
                .setUpcomingOnly(!provider.upcomingOnly),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: EvenementStrings.filterMine,
            isSelected: provider.mineOnly,
            onTap: () => context
                .read<EvenementProvider>()
                .setMineOnly(!provider.mineOnly),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg =
        isSelected ? context.colors.primary : context.colors.tile;
    final fg =
        isSelected ? context.colors.primaryText : context.colors.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: fg,
          ),
        ),
      ),
    );
  }
}
