// ignore_for_file: invalid_use_of_protected_member

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:campsense/features/evenement/models/evenement.dart';
import 'package:campsense/features/evenement/providers/evenement_provider.dart';
import 'package:campsense/features/evenement/data/evenement_repository.dart';
import 'package:campsense/features/evenement/screens/evenement_list_screen.dart';
import 'package:campsense/features/evenement/screens/evenement_detail_screen.dart';
import 'package:campsense/features/evenement/screens/evenement_form_screen.dart';
import 'package:campsense/features/evenement/widgets/evenement_card.dart';
import 'package:campsense/features/evenement/widgets/evenement_statut_badge.dart';
import 'package:campsense/features/evenement/services/evenement_validators.dart';
import 'package:campsense/features/user/providers/auth_provider.dart';
import 'package:campsense/features/user/services/auth_service.dart';
import 'package:campsense/features/user/data/user_repository.dart';
import 'package:campsense/features/user/services/identity_verifier.dart';
import 'package:campsense/features/user/models/user.dart';
import 'package:campsense/features/user/models/stay.dart';
import 'package:campsense/core/theme/app_theme.dart';

// ═══════════════════════════════════════════════════════════════════════════
// FAKE DATA LAYER
// ═══════════════════════════════════════════════════════════════════════════

Evenement _makeEvent({
  int id = 1,
  int userId = 42,
  String nom = 'Bivouac des Dunes',
  bool upcoming = true,
  bool complet = false,
}) {
  final base = DateTime.now();
  final debut = upcoming
      ? base.add(const Duration(days: 10))
      : base.subtract(const Duration(days: 5));
  final fin = debut.add(const Duration(days: 2));
  return Evenement(
    id: id,
    userId: userId,
    nom: nom,
    lieu: 'Douz, Kébili',
    campsiteName: 'Camp du Sahara',
    dateDebut: debut,
    dateFin: fin,
    description: 'Trois jours de bivouac au cœur du désert tunisien.',
    placesDisponibles: complet ? 10 : 20,
    placesInscrites: complet ? 10 : 3,
    contact: 'test@camp.tn',
    createdAt: DateTime.now().toIso8601String(),
    updatedAt: DateTime.now().toIso8601String(),
  );
}

class FakeEvenementRepository implements EvenementRepository {
  final List<Evenement> data;

  FakeEvenementRepository([List<Evenement>? initial])
      : data = initial ??
            [
              _makeEvent(),
              _makeEvent(id: 2, nom: 'Randonnée Ain Drahem'),
            ];

  @override
  Future<List<Evenement>> getEvenements(
      {String? query, int? userId, bool? upcoming}) async {
    var list = List<Evenement>.from(data);
    if (query != null) list = list.where((e) => e.nom.contains(query)).toList();
    if (userId != null) list = list.where((e) => e.userId == userId).toList();
    if (upcoming == true) {
      list = list.where((e) => e.isUpcoming).toList();
    }
    return list;
  }

  @override
  Future<Evenement?> getEvenementById(int id) async =>
      data.where((e) => e.id == id).firstOrNull;

  @override
  Future<Evenement> createEvenement(Evenement e) async {
    final created = e.copyWith(id: data.length + 1);
    data.add(created);
    return created;
  }

  @override
  Future<int> updateEvenement(Evenement e) async {
    final idx = data.indexWhere((x) => x.id == e.id);
    if (idx < 0) return 0;
    data[idx] = e;
    return 1;
  }

  @override
  Future<int> deleteEvenement(int id) async {
    final before = data.length;
    data.removeWhere((e) => e.id == id);
    return before - data.length;
  }
}

/// Full stub UserRepository (all methods return safe defaults).
class FakeUserRepository implements UserRepository {
  final User? _user;
  FakeUserRepository([this._user]);

  @override
  Future<User?> getUserById(int id) async => _user?.id == id ? _user : null;
  @override
  Future<User?> getUserByEmail(String email) async =>
      _user?.email == email ? _user : null;
  @override
  Future<User> createUser(User user) async => user;
  @override
  Future<int> updateUser(User user) async => 1;
  @override
  Future<int> deleteUser(int id) async => 1;
  @override
  Future<bool> emailExists(String email, {int? excludeUserId}) async => false;
  @override
  Future<List<Stay>> getStaysForUser(int userId) async => [];
  @override
  Future<Stay> addStay(Stay stay) async => stay;
  @override
  Future<int> deleteStay(int stayId) async => 1;
  @override
  Future<int> getStaysCountForUser(int userId) async => 0;
  @override
  Future<List<User>> getAllUsers({String? query, String? role}) async => [];
  @override
  Future<Map<String, int>> countByRole() async => {};
  @override
  Future<User> createUserByAdmin(User user) async => user;
  @override
  Future<int> updateUserByAdmin(User user) async => 1;
  @override
  Future<int> deleteUserByAdmin(int id) async => 1;
  @override
  Future<int> getStayCount(int userId) async => 0;
}

/// AuthProvider that returns a fixed user without touching SharedPreferences.
class _FakeAuthProvider extends AuthProvider {
  final User? _fakeUser;

  _FakeAuthProvider(this._fakeUser)
      : super(
          authService: AuthService(
            userRepository: FakeUserRepository(_fakeUser),
            identityVerifier: const PasswordIdentityVerifier(),
          ),
        );

  @override
  User? get currentUser => _fakeUser;
}

// ═══════════════════════════════════════════════════════════════════════════
// WIDGET HELPER
// ═══════════════════════════════════════════════════════════════════════════

Widget _wrap(Widget child,
    {EvenementProvider? provider, User? user}) {
  final repo = FakeEvenementRepository();
  final prov = provider ?? EvenementProvider(repo);
  final authProv = _FakeAuthProvider(user);

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<EvenementProvider>.value(value: prov),
      ChangeNotifierProvider<AuthProvider>.value(value: authProv),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: child,
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// TESTS
// ═══════════════════════════════════════════════════════════════════════════

void main() {
  // ── 1. Model ─────────────────────────────────────────────────────────────

  group('Evenement model', () {
    test('toMap / fromMap roundtrip', () {
      final e = _makeEvent();
      final e2 = Evenement.fromMap({...e.toMap(), 'id': e.id});
      expect(e2.nom, e.nom);
      expect(e2.lieu, e.lieu);
      expect(e2.campsiteName, e.campsiteName);
      expect(e2.userId, e.userId);
    });

    test('isUpcoming true when dateDebut is future', () {
      final e = _makeEvent(upcoming: true);
      expect(e.isUpcoming, isTrue);
      expect(e.isPast, isFalse);
    });

    test('isPast true when dateFin is past', () {
      final e = _makeEvent(upcoming: false);
      expect(e.isPast, isTrue);
      expect(e.isUpcoming, isFalse);
    });

    test('isOngoing true when current time is between dates', () {
      final now = DateTime.now();
      final e = Evenement(
        userId: 1,
        nom: 'En cours',
        lieu: 'Tunis',
        dateDebut: now.subtract(const Duration(hours: 1)),
        dateFin: now.add(const Duration(hours: 1)),
        createdAt: now.toIso8601String(),
        updatedAt: now.toIso8601String(),
      );
      expect(e.isOngoing, isTrue);
      expect(e.isUpcoming, isFalse);
      expect(e.isPast, isFalse);
    });

    test('placesRestantes computed correctly', () {
      final e = _makeEvent(complet: false); // 3/20
      expect(e.placesRestantes, 17);
      expect(e.isComplet, isFalse);
    });

    test('isComplet true when full', () {
      final e = _makeEvent(complet: true); // 10/10
      expect(e.isComplet, isTrue);
      expect(e.placesRestantes, 0);
    });

    test('placesRestantes null when placesDisponibles is null', () {
      final e = Evenement(
        userId: 1,
        nom: 'Test',
        lieu: 'Tunis',
        dateDebut: DateTime.now().add(const Duration(days: 1)),
        dateFin: DateTime.now().add(const Duration(days: 2)),
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );
      expect(e.placesRestantes, isNull);
      expect(e.isComplet, isFalse);
    });

    test('copyWith preserves unchanged fields', () {
      final e = _makeEvent();
      final e2 = e.copyWith(nom: 'Modifié');
      expect(e2.nom, 'Modifié');
      expect(e2.lieu, e.lieu);
      expect(e2.id, e.id);
    });
  });

  // ── 2. Validators ─────────────────────────────────────────────────────────

  group('EvenementValidators', () {
    test('nom null → error', () => expect(EvenementValidators.nom(null), isNotNull));
    test('nom empty → error', () => expect(EvenementValidators.nom('  '), isNotNull));
    test('nom 101 chars → error', () => expect(EvenementValidators.nom('a' * 101), isNotNull));
    test('nom valid → null', () => expect(EvenementValidators.nom('Bivouac'), isNull));

    test('lieu empty → error', () => expect(EvenementValidators.lieu(''), isNotNull));
    test('lieu valid → null', () => expect(EvenementValidators.lieu('Douz'), isNull));

    test('places null → null (illimité)', () => expect(EvenementValidators.places(null), isNull));
    test('places empty → null', () => expect(EvenementValidators.places(''), isNull));
    test('places -5 → error', () => expect(EvenementValidators.places('-5'), isNotNull));
    test('places 0 → error', () => expect(EvenementValidators.places('0'), isNotNull));
    test('places 20 → null', () => expect(EvenementValidators.places('20'), isNull));

    test('dateFin before debut → error', () {
      expect(EvenementValidators.dateFin(DateTime(2027, 6, 10), DateTime(2027, 6, 9)), isNotNull);
    });
    test('dateFin same as debut → error', () {
      final d = DateTime(2027, 6, 10);
      expect(EvenementValidators.dateFin(d, d), isNotNull);
    });
    test('dateFin after debut → null', () {
      expect(EvenementValidators.dateFin(DateTime(2027, 6, 10), DateTime(2027, 6, 12)), isNull);
    });
  });

  // ── 3. Provider (business logic) ──────────────────────────────────────────

  group('EvenementProvider', () {
    late FakeEvenementRepository repo;
    late EvenementProvider provider;

    setUp(() {
      repo = FakeEvenementRepository();
      provider = EvenementProvider(repo);
    });

    test('loadEvenements fills list with 2 items', () async {
      await provider.loadEvenements(currentUserId: null);
      expect(provider.evenements.length, 2);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
    });

    test('createEvenement adds to list', () async {
      await provider.loadEvenements(currentUserId: 42);
      final e = await provider.createEvenement(
        currentUserId: 42,
        nom: 'Nouveau camp',
        lieu: 'Tabarka',
        dateDebut: DateTime.now().add(const Duration(days: 5)),
        dateFin: DateTime.now().add(const Duration(days: 7)),
      );
      expect(e, isNotNull);
      expect(e!.nom, 'Nouveau camp');
      expect(provider.evenements.length, 3);
    });

    test('createEvenement fails without userId', () async {
      final e = await provider.createEvenement(
        currentUserId: null,
        nom: 'X',
        lieu: 'Y',
        dateDebut: DateTime.now().add(const Duration(days: 1)),
        dateFin: DateTime.now().add(const Duration(days: 2)),
      );
      expect(e, isNull);
      expect(provider.errorMessage, isNotNull);
    });

    test('updateEvenement fails for non-owner', () async {
      await provider.loadEvenements(currentUserId: 42);
      final event = repo.data.first;
      final ok = await provider.updateEvenement(
        currentUserId: 999,
        evenement: event.copyWith(nom: 'Modifié'),
      );
      expect(ok, isFalse);
      expect(provider.errorMessage, isNotNull);
    });

    test('updateEvenement succeeds for owner', () async {
      await provider.loadEvenements(currentUserId: 42);
      final event = repo.data.first;
      final ok = await provider.updateEvenement(
        currentUserId: 42,
        evenement: event.copyWith(nom: 'Modifié'),
      );
      expect(ok, isTrue);
      expect(provider.evenements.any((e) => e.nom == 'Modifié'), isTrue);
    });

    test('deleteEvenement fails for non-owner', () async {
      await provider.loadEvenements(currentUserId: 42);
      final ok = await provider.deleteEvenement(currentUserId: 999, evenementId: 1);
      expect(ok, isFalse);
    });

    test('deleteEvenement succeeds for owner', () async {
      await provider.loadEvenements(currentUserId: 42);
      final ok = await provider.deleteEvenement(currentUserId: 42, evenementId: 1);
      expect(ok, isTrue);
      expect(provider.evenements.any((e) => e.id == 1), isFalse);
    });

    test('setUpcomingOnly sets flag', () async {
      await provider.loadEvenements(currentUserId: null);
      await provider.setUpcomingOnly(true);
      expect(provider.upcomingOnly, isTrue);
    });

    test('setMineOnly sets flag', () async {
      await provider.loadEvenements(currentUserId: 42);
      await provider.setMineOnly(true);
      expect(provider.mineOnly, isTrue);
    });

    test('setSearchQuery updates query', () async {
      await provider.loadEvenements(currentUserId: null);
      await provider.setSearchQuery('Bivouac');
      expect(provider.searchQuery, 'Bivouac');
    });
  });

  // ── 4. EvenementCard widget ───────────────────────────────────────────────

  group('EvenementCard', () {
    testWidgets('renders nom and lieu', (tester) async {
      final e = _makeEvent();
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: EvenementCard(evenement: e, onTap: () {})),
      ));
      expect(find.text('Bivouac des Dunes'), findsOneWidget);
      expect(find.textContaining('Douz'), findsOneWidget);
    });

    testWidgets('shows COMPLET badge when full', (tester) async {
      final e = _makeEvent(complet: true);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: EvenementCard(evenement: e, onTap: () {})),
      ));
      expect(find.text('COMPLET'), findsOneWidget);
    });

    testWidgets('onTap fires callback', (tester) async {
      bool tapped = false;
      final e = _makeEvent();
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: EvenementCard(evenement: e, onTap: () => tapped = true)),
      ));
      await tester.tap(find.byType(EvenementCard));
      expect(tapped, isTrue);
    });

    testWidgets('shows camping name when present', (tester) async {
      final e = _makeEvent();
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: EvenementCard(evenement: e, onTap: () {})),
      ));
      expect(find.textContaining('Camp du Sahara'), findsOneWidget);
    });
  });

  // ── 5. EvenementStatutBadge ───────────────────────────────────────────────

  group('EvenementStatutBadge', () {
    testWidgets('shows À VENIR for upcoming', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: EvenementStatutBadge(evenement: _makeEvent(upcoming: true))),
      ));
      expect(find.text('À VENIR'), findsOneWidget);
    });

    testWidgets('shows PASSÉ for past event', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: EvenementStatutBadge(evenement: _makeEvent(upcoming: false))),
      ));
      expect(find.text('PASSÉ'), findsOneWidget);
    });

    testWidgets('shows EN COURS for ongoing event', (tester) async {
      final now = DateTime.now();
      final e = Evenement(
        userId: 1,
        nom: 'En cours',
        lieu: 'Tunis',
        dateDebut: now.subtract(const Duration(hours: 1)),
        dateFin: now.add(const Duration(hours: 1)),
        createdAt: now.toIso8601String(),
        updatedAt: now.toIso8601String(),
      );
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: EvenementStatutBadge(evenement: e)),
      ));
      expect(find.text('EN COURS'), findsOneWidget);
    });
  });

  // ── 6. EvenementListScreen ────────────────────────────────────────────────

  group('EvenementListScreen', () {
    testWidgets('shows both event names after load', (tester) async {
      final prov = EvenementProvider(FakeEvenementRepository());
      await tester.pumpWidget(_wrap(const EvenementListScreen(), provider: prov));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('Bivouac des Dunes'), findsOneWidget);
      expect(find.text('Randonnée Ain Drahem'), findsOneWidget);
    });

    testWidgets('shows FAB with Nouvel événement label', (tester) async {
      final prov = EvenementProvider(FakeEvenementRepository());
      await tester.pumpWidget(_wrap(const EvenementListScreen(), provider: prov));
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.text('Nouvel événement'), findsOneWidget);
    });

    testWidgets('filter chips À venir and Mes sorties are present', (tester) async {
      final prov = EvenementProvider(FakeEvenementRepository());
      await tester.pumpWidget(_wrap(const EvenementListScreen(), provider: prov));
      await tester.pumpAndSettle();
      expect(find.text('À venir'), findsOneWidget);
      expect(find.text('Mes sorties'), findsOneWidget);
    });

    testWidgets('search field present', (tester) async {
      final prov = EvenementProvider(FakeEvenementRepository());
      await tester.pumpWidget(_wrap(const EvenementListScreen(), provider: prov));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsAtLeast(1));
    });

    testWidgets('shows empty state when list is empty', (tester) async {
      final prov = EvenementProvider(FakeEvenementRepository([]));
      await tester.pumpWidget(_wrap(const EvenementListScreen(), provider: prov));
      await tester.pumpAndSettle();
      expect(find.text('Aucun événement trouvé'), findsOneWidget);
    });
  });

  // ── 7. EvenementDetailScreen ──────────────────────────────────────────────

  group('EvenementDetailScreen', () {
    testWidgets('shows lieu, camping, and description', (tester) async {
      final e = _makeEvent();
      final prov = EvenementProvider(FakeEvenementRepository([e]));
      await tester.pumpWidget(_wrap(const EvenementDetailScreen(evenementId: 1), provider: prov));
      await tester.pumpAndSettle();
      expect(find.text('Douz, Kébili'), findsOneWidget);
      expect(find.text('Camp du Sahara'), findsOneWidget);
      expect(find.textContaining('bivouac'), findsOneWidget);
    });

    testWidgets('shows Modifier and Supprimer for owner', (tester) async {
      const owner = User(
        id: 42,
        fullName: 'Owner',
        email: 'owner@example.com',
        passwordHash: '',
        salt: '',
        role: 'camper',
        experienceLevel: 'beginner',
        createdAt: '',
        updatedAt: '',
      );
      final e = _makeEvent(userId: 42);
      final prov = EvenementProvider(FakeEvenementRepository([e]));
      await tester.pumpWidget(_wrap(
        const EvenementDetailScreen(evenementId: 1),
        provider: prov,
        user: owner,
      ));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pumpAndSettle();
      expect(find.text('Modifier'), findsOneWidget);
      expect(find.text('Supprimer'), findsOneWidget);
    });

    testWidgets('hides actions for non-owner', (tester) async {
      final other = const User(
        id: 99, fullName: 'Other', email: 'o@o.com',
        passwordHash: '', salt: '', role: 'camper',
        experienceLevel: 'beginner', createdAt: '', updatedAt: '',
      );
      final e = _makeEvent(userId: 42);
      final prov = EvenementProvider(FakeEvenementRepository([e]));
      await tester.pumpWidget(_wrap(const EvenementDetailScreen(evenementId: 1), provider: prov, user: other));
      await tester.pumpAndSettle();
      expect(find.text('Modifier'), findsNothing);
      expect(find.text('Supprimer'), findsNothing);
    });

    testWidgets('shows À VENIR badge on upcoming event', (tester) async {
      final e = _makeEvent(upcoming: true);
      final prov = EvenementProvider(FakeEvenementRepository([e]));
      await tester.pumpWidget(_wrap(const EvenementDetailScreen(evenementId: 1), provider: prov));
      await tester.pumpAndSettle();
      expect(find.text('À VENIR'), findsOneWidget);
    });

    testWidgets('shows COMPLET badge when full', (tester) async {
      final e = _makeEvent(complet: true);
      final prov = EvenementProvider(FakeEvenementRepository([e]));
      await tester.pumpWidget(_wrap(const EvenementDetailScreen(evenementId: 1), provider: prov));
      await tester.pumpAndSettle();
      expect(find.text('COMPLET'), findsOneWidget);
    });

    testWidgets('shows not found for missing id', (tester) async {
      final prov = EvenementProvider(FakeEvenementRepository([]));
      await tester.pumpWidget(_wrap(const EvenementDetailScreen(evenementId: 999), provider: prov));
      await tester.pumpAndSettle();
      expect(find.text('Événement introuvable'), findsAtLeast(1));
    });
  });

  // ── 8. EvenementFormScreen ────────────────────────────────────────────────

  group('EvenementFormScreen', () {
    testWidgets('creation mode shows Publier button', (tester) async {
      final prov = EvenementProvider(FakeEvenementRepository());
      await tester.pumpWidget(_wrap(const EvenementFormScreen(evenement: null), provider: prov));
      await tester.pumpAndSettle();
      expect(find.text("Publier l'événement"), findsOneWidget);
    });

    testWidgets('edit mode shows Enregistrer and prefills nom', (tester) async {
      final e = _makeEvent();
      final prov = EvenementProvider(FakeEvenementRepository([e]));
      await tester.pumpWidget(_wrap(EvenementFormScreen(evenement: e), provider: prov));
      await tester.pumpAndSettle();
      expect(find.text('Enregistrer'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Bivouac des Dunes'), findsOneWidget);
    });

    testWidgets('all required fields are present', (tester) async {
      final prov = EvenementProvider(FakeEvenementRepository());
      await tester.pumpWidget(_wrap(const EvenementFormScreen(evenement: null), provider: prov));
      await tester.pumpAndSettle();
      expect(find.textContaining("Nom de l'événement"), findsOneWidget);
      expect(find.textContaining('Lieu'), findsAtLeast(1));
      expect(find.textContaining('Camping associé'), findsOneWidget);
      expect(find.textContaining('Date de début'), findsOneWidget);
      expect(find.textContaining('Date de fin'), findsOneWidget);
    });

    testWidgets('cancel button present', (tester) async {
      final prov = EvenementProvider(FakeEvenementRepository());
      await tester.pumpWidget(_wrap(const EvenementFormScreen(evenement: null), provider: prov));
      await tester.pumpAndSettle();
      expect(find.text('Annuler la création'), findsOneWidget);
    });
  });
}
