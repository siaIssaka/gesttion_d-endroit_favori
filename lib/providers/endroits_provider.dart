import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../modele/endroit.dart';
import '../database/database_helper.dart';

class EndroitsNotifier extends Notifier<List<Endroit>> {
  @override
  List<Endroit> build() {
    Future.microtask(chargerEndroits);
    return [];
  }

  // Charger les endroits sauvegardés dans SQLite
  Future<void> chargerEndroits() async {
    try {
      final donnees = await DatabaseHelper.instance.recupererEndroits();

      state = donnees.map((map) => Endroit.fromMap(map)).toList();
    } catch (e) {
      debugPrint('Erreur lors du chargement des endroits : $e');
    }
  }

  // Copier une photo temporaire vers le stockage permanent
  Future<File> _sauvegarderPhoto(File image, String id) async {
    final dossierApplication = await getApplicationDocumentsDirectory();

    final dossierPhotos = Directory(p.join(dossierApplication.path, 'photos'));

    if (!await dossierPhotos.exists()) {
      await dossierPhotos.create(recursive: true);
    }

    String extension = p.extension(image.path);

    if (extension.isEmpty) {
      extension = '.jpg';
    }

    var cheminDestination = p.join(dossierPhotos.path, '$id$extension');

    // Éviter de recopier une photo déjà enregistrée au même emplacement.
    if (p.normalize(image.path) == p.normalize(cheminDestination)) {
      return image;
    }

    // Un nouveau chemin évite de réutiliser l'image précédente dans le cache Flutter.
    if (await File(cheminDestination).exists()) {
      cheminDestination = p.join(
        dossierPhotos.path,
        '$id-${const Uuid().v4()}$extension',
      );
    }

    return await image.copy(cheminDestination);
  }

  // Ajouter un nouvel endroit
  Future<void> ajouterEndroit({
    required String nom,
    required File image,
    double? latitude,
    double? longitude,
    String? adresse,
  }) async {
    final endroitTemporaire = Endroit(
      nom: nom,
      image: image,
      latitude: latitude,
      longitude: longitude,
      adresse: adresse,
    );

    try {
      final photoPermanente = await _sauvegarderPhoto(
        image,
        endroitTemporaire.id,
      );

      final nouvelEndroit = Endroit(
        id: endroitTemporaire.id,
        nom: nom,
        image: photoPermanente,
        latitude: latitude,
        longitude: longitude,
        adresse: adresse,
      );

      await DatabaseHelper.instance.insererEndroit(nouvelEndroit.toMap());

      state = [nouvelEndroit, ...state];
    } catch (e) {
      debugPrint('Erreur lors de l’enregistrement : $e');
      rethrow;
    }
  }

  // Modifier un endroit existant
  Future<void> modifierEndroit({
    required String id,
    required String nom,
    required File image,
    double? latitude,
    double? longitude,
    String? adresse,
  }) async {
    try {
      // Retrouver l'endroit à modifier
      final ancienEndroit = state.firstWhere((e) => e.id == id);

      // Sauvegarder la photo (ou conserver l'ancienne)
      final photoPermanente = image.path == ancienEndroit.image.path
          ? image
          : await _sauvegarderPhoto(image, id);

      // Construire l'endroit modifié en conservant son identifiant
      final endroitModifie = Endroit(
        id: id,
        nom: nom,
        image: photoPermanente,
        latitude: latitude,
        longitude: longitude,
        adresse: adresse,
      );

      // Mettre à jour SQLite
      await DatabaseHelper.instance.modifierEndroit(endroitModifie.toMap());

      // Actualiser la liste affichée
      state = [
        for (final endroit in state)
          if (endroit.id == id) endroitModifie else endroit,
      ];

      // Supprimer l'ancienne photo si elle a été remplacée
      if (ancienEndroit.image.path != photoPermanente.path) {
        try {
          if (await ancienEndroit.image.exists()) {
            await ancienEndroit.image.delete();
          }
        } catch (e) {
          debugPrint('Impossible de supprimer l’ancienne photo : $e');
        }
      }
    } catch (e) {
      debugPrint('Erreur lors de la modification : $e');
      rethrow;
    }
  }

  // Supprimer un endroit
  Future<void> supprimerEndroit(String id) async {
    try {
      final endroit = state.firstWhere((e) => e.id == id);

      // Supprimer d'abord l'enregistrement SQLite
      await DatabaseHelper.instance.supprimerEndroit(id);

      // Actualiser la liste
      state = state.where((e) => e.id != id).toList();

      // Supprimer également la photo permanente
      try {
        if (await endroit.image.exists()) {
          await endroit.image.delete();
        }
      } catch (e) {
        debugPrint('Impossible de supprimer la photo : $e');
      }
    } catch (e) {
      debugPrint('Erreur lors de la suppression : $e');
      rethrow;
    }
  }
}

final endroitsProvider = NotifierProvider<EndroitsNotifier, List<Endroit>>(
  EndroitsNotifier.new,
);
