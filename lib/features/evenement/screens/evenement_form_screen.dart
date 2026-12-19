import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../../core/widgets/cs_confirm_dialog.dart';
import '../../../core/widgets/cs_screen_header.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../../user/user_api.dart';
import '../evenement_strings.dart';
import '../models/evenement.dart';
import '../providers/evenement_provider.dart';
import '../services/evenement_validators.dart';

/// Écran de création et de modification d'un événement.
///
/// [evenement] est null en mode création, sinon prérempli en mode édition.
class EvenementFormScreen extends StatefulWidget {
  final Evenement? evenement;

  const EvenementFormScreen({super.key, this.evenement});

  @override
  State<EvenementFormScreen> createState() => _EvenementFormScreenState();
}

class _EvenementFormScreenState extends State<EvenementFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _lieuController = TextEditingController();
  final _campingController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _placesController = TextEditingController();
  final _contactController = TextEditingController();

  DateTime? _dateDebut;
  DateTime? _dateFin;
  bool _isSaving = false;
  bool _dirty = false;
  int? _currentUserId;

  bool get isEditMode => widget.evenement != null;

  @override
  void initState() {
    super.initState();

    if (isEditMode) {
      final e = widget.evenement!;
      _nomController.text = e.nom;
      _lieuController.text = e.lieu;
      _campingController.text = e.campsiteName ?? '';
      _descriptionController.text = e.description ?? '';
      _placesController.text = e.placesDisponibles?.toString() ?? '';
      _contactController.text = e.contact ?? '';
      _dateDebut = e.dateDebut;
      _dateFin = e.dateFin;
    }

    for (final c in [
      _nomController, _lieuController, _campingController,
      _descriptionController, _placesController, _contactController,
    ]) {
      c.addListener(() => setState(() => _dirty = true));
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _lieuController.dispose();
    _campingController.dispose();
    _descriptionController.dispose();
    _placesController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isDebut}) async {
    final initial = isDebut
        ? (_dateDebut ?? DateTime.now())
        : (_dateFin ?? (_dateDebut ?? DateTime.now()).add(const Duration(days: 1)));

    if (!mounted) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      locale: const Locale('fr', 'FR'),
    );
    if (picked == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (!mounted) return;

    final merged = time == null
        ? picked
        : DateTime(picked.year, picked.month, picked.day, time.hour, time.minute);

    setState(() {
      if (isDebut) {
        _dateDebut = merged;
        if (_dateFin != null && _dateFin!.isBefore(merged)) {
          _dateFin = null;
        }
      } else {
        _dateFin = merged;
      }
      _dirty = true;
    });
  }

  Future<void> _onCancel() async {
    if (!_dirty) {
      Navigator.of(context).pop();
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => CsConfirmDialog(
        icon: Icons.close_rounded,
        title: isEditMode
            ? EvenementStrings.formCancelEditButton
            : EvenementStrings.formCancelCreateButton,
        message: EvenementStrings.formCancelConfirmMessage,
        confirmLabel: 'Confirmer',
        cancelLabel: 'Annuler',
        onConfirm: () => Navigator.of(ctx).pop(true),
      ),
    );

    if (confirmed == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _onSave() async {
    // Validate date fields manually
    if (_dateDebut == null) {
      _showError('${EvenementStrings.errorRequired} (date de début)');
      return;
    }
    if (_dateFin == null) {
      _showError('${EvenementStrings.errorRequired} (date de fin)');
      return;
    }
    final dateError = EvenementValidators.dateFin(_dateDebut, _dateFin);
    if (dateError != null) {
      _showError(dateError);
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final provider = context.read<EvenementProvider>();
    final places = _placesController.text.trim().isEmpty
        ? null
        : int.tryParse(_placesController.text.trim());

    bool success;
    if (isEditMode) {
      final existing = widget.evenement!;
      success = await provider.updateEvenement(
        currentUserId: _currentUserId,
        evenement: existing.copyWith(
          nom: _nomController.text.trim(),
          lieu: _lieuController.text.trim(),
          campsiteName: _campingController.text.trim().isEmpty
              ? null
              : _campingController.text.trim(),
          dateDebut: _dateDebut,
          dateFin: _dateFin,
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          placesDisponibles: places,
          contact: _contactController.text.trim().isEmpty
              ? null
              : _contactController.text.trim(),
        ),
      );
    } else {
      final created = await provider.createEvenement(
        currentUserId: _currentUserId,
        nom: _nomController.text.trim(),
        lieu: _lieuController.text.trim(),
        campsiteName: _campingController.text.trim().isEmpty
            ? null
            : _campingController.text.trim(),
        dateDebut: _dateDebut!,
        dateFin: _dateFin!,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        placesDisponibles: places,
        contact: _contactController.text.trim().isEmpty
            ? null
            : _contactController.text.trim(),
      );
      success = created != null;
    }

    setState(() => _isSaving = false);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditMode
              ? EvenementStrings.snackbarUpdated
              : EvenementStrings.snackbarCreated),
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      _showError(provider.errorMessage ?? 'Une erreur est survenue.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: TextStyle(color: context.colors.primaryText)),
        backgroundColor: context.colors.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _currentUserId = context.currentUserId;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onCancel();
      },
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: AppBar(
          leading: const BackButton(),
          title: Text(
            isEditMode
                ? EvenementStrings.formTitleEdit
                : EvenementStrings.formTitleCreate,
            style: GoogleFonts.inter(
                fontSize: 18, fontWeight: FontWeight.bold),
          ),
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: context.colors.background,
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: CsScreenHeader(
                    overtitle: EvenementStrings.moduleLabel,
                    title: isEditMode
                        ? EvenementStrings.formTitleEdit
                        : EvenementStrings.formTitleCreate,
                    showBrand: false,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nom
                        CsTextField(
                          controller: _nomController,
                          label: EvenementStrings.formNomLabel,
                          hint: EvenementStrings.formNomHint,
                          prefixIcon: Icons.event_rounded,
                          validator: EvenementValidators.nom,
                          onChanged: (_) => setState(() => _dirty = true),
                        ),
                        const SizedBox(height: 14),

                        // Lieu
                        CsTextField(
                          controller: _lieuController,
                          label: EvenementStrings.formLieuLabel,
                          hint: EvenementStrings.formLieuHint,
                          prefixIcon: Icons.location_on_rounded,
                          validator: EvenementValidators.lieu,
                          onChanged: (_) => setState(() => _dirty = true),
                        ),
                        const SizedBox(height: 14),

                        // Camping
                        CsTextField(
                          controller: _campingController,
                          label: EvenementStrings.formCampingLabel,
                          hint: EvenementStrings.formCampingHint,
                          prefixIcon: Icons.cabin_rounded,
                          onChanged: (_) => setState(() => _dirty = true),
                        ),
                        const SizedBox(height: 14),

                        // Dates
                        Row(
                          children: [
                            Expanded(
                              child: _DatePickerField(
                                label: EvenementStrings.formDateDebutLabel,
                                value: _dateDebut,
                                onTap: () => _pickDate(isDebut: true),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _DatePickerField(
                                label: EvenementStrings.formDateFinLabel,
                                value: _dateFin,
                                onTap: () => _pickDate(isDebut: false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Description
                        CsTextField(
                          controller: _descriptionController,
                          label: EvenementStrings.formDescriptionLabel,
                          hint: EvenementStrings.formDescriptionHint,
                          prefixIcon: Icons.notes_rounded,
                          maxLines: 3,
                          onChanged: (_) => setState(() => _dirty = true),
                        ),
                        const SizedBox(height: 14),

                        // Places et contact
                        Row(
                          children: [
                            Expanded(
                              child: CsTextField(
                                controller: _placesController,
                                label: EvenementStrings.formPlacesLabel,
                                hint: EvenementStrings.formPlacesHint,
                                prefixIcon: Icons.event_seat_rounded,
                                keyboardType: TextInputType.number,
                                validator: EvenementValidators.places,
                                onChanged: (_) =>
                                    setState(() => _dirty = true),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: CsTextField(
                                controller: _contactController,
                                label: EvenementStrings.formContactLabel,
                                hint: EvenementStrings.formContactHint,
                                prefixIcon: Icons.alternate_email_rounded,
                                keyboardType:
                                    TextInputType.emailAddress,
                                onChanged: (_) =>
                                    setState(() => _dirty = true),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                      ],
                    ),
                  ),
                ),

                // Boutons bas
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CsButtonPrimary(
                        label: isEditMode
                            ? EvenementStrings.formSaveButton
                            : EvenementStrings.formPublishButton,
                        onPressed: _isSaving ? null : _onSave,
                        isLoading: _isSaving,
                      ),
                      const SizedBox(height: 10),
                      CsButtonSecondary(
                        label: isEditMode
                            ? EvenementStrings.formCancelEditButton
                            : EvenementStrings.formCancelCreateButton,
                        onPressed: _isSaving ? null : _onCancel,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Champ de sélection de date stylisé.
class _DatePickerField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  const _DatePickerField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  String _fmt(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}  ${dt.hour.toString().padLeft(2, '0')}h${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: context.colors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colors.cardBorder),
        ),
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
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded,
                    size: 16,
                    color: hasValue
                        ? context.colors.primary
                        : context.colors.textSecondary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    hasValue ? _fmt(value!) : 'Choisir…',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                      color: hasValue
                          ? context.colors.textPrimary
                          : context.colors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
