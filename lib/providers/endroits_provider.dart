// ═══════════════════════════════════════════════════════════════════
// 2. lib/providers/endroits_provider.dart
// ═══════════════════════════════════════════════════════════════════
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modele/endroit.dart';

// Notifier Riverpod moderne
class EndroitsNotifier extends Notifier<List<Endroit>> {

  // build() remplace le constructeur — définit l'état initial
  @override
  List<Endroit> build() => [];

  // Ajouter un endroit en tête de liste
  void ajouterEndroit({
    required String nom,
    required File image,
    double? latitude,
    double? longitude,
    String? adresse,
  }) {
    final nouvelEndroit = Endroit(
      nom: nom,
      image: image,
      latitude: latitude,
      longitude: longitude,
      adresse: adresse,
    );
    state = [nouvelEndroit, ...state];
  }

  // Supprimer un endroit par son id
  void supprimerEndroit(String id) {
    state = state.where((e) => e.id != id).toList();
  }
}

// NotifierProvider Riverpod moderne
final endroitsProvider = NotifierProvider<EndroitsNotifier, List<Endroit>>(
  EndroitsNotifier.new,
);