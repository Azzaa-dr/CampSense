import 'package:flutter/material.dart';
import 'models/evenement.dart';
import 'screens/evenement_detail_screen.dart';
import 'screens/evenement_form_screen.dart';

/// Définition des routes propres au module Événement.
class EvenementRoutes {
  static const String detail = '/evenement/detail';
  static const String form = '/evenement/form';

  /// Map des routes déclarées par le module Événement.
  static final Map<String, WidgetBuilder> routes = {
    detail: (context) => EvenementDetailScreen(
          evenementId: ModalRoute.of(context)!.settings.arguments as int,
        ),
    form: (context) => EvenementFormScreen(
          evenement:
              ModalRoute.of(context)!.settings.arguments as Evenement?,
        ),
  };
}
