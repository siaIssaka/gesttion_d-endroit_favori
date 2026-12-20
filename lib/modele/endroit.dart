import 'dart:io';

import 'package:uuid/uuid.dart';

// Générateur d'identifiants uniques
const uuid = Uuid();

class Endroit {
  Endroit({
    String? id,
    required this.nom,
    required this.image,
    this.latitude,
    this.longitude,
    this.adresse,
  }) : id = id ?? uuid.v4();

  final String id;
  final String nom;
  final File image;
  final double? latitude;
  final double? longitude;
  final String? adresse;

  // Vérifie si une localisation GPS est disponible
  bool get aLocalisation => latitude != null && longitude != null;

  // Convertit un objet Endroit en Map pour SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'image': image.path,
      'latitude': latitude,
      'longitude': longitude,
      'adresse': adresse,
    };
  }

  // Reconstruit un objet Endroit à partir des données SQLite
  factory Endroit.fromMap(Map<String, dynamic> map) {
    return Endroit(
      id: map['id'] as String,
      nom: map['nom'] as String,
      image: File(map['image'] as String),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      adresse: map['adresse'] as String?,
    );
  }
}
