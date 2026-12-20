import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modele/endroit.dart';
import '../providers/endroits_provider.dart';
import '../widgets/image_prise.dart';
import '../widgets/localisation_prise.dart';

class AjoutEndroit extends ConsumerStatefulWidget {
  const AjoutEndroit({super.key, this.endroit});

  // Si endroit est fourni, le formulaire fonctionne en mode modification.
  final Endroit? endroit;

  @override
  ConsumerState<AjoutEndroit> createState() => _AjoutEndroitState();
}

class _AjoutEndroitState extends ConsumerState<AjoutEndroit> {
  final _nomController = TextEditingController();

  File? _imageSelectionnee;
  double? _latitude;
  double? _longitude;
  String? _adresse;

  bool _nouvellePhotoChoisie = false;
  bool _enregistrementEnCours = false;

  // Détermine si nous sommes en mode modification.
  bool get _estEnModification => widget.endroit != null;

  @override
  void initState() {
    super.initState();

    // Préremplir les informations si un endroit existe déjà.
    final endroit = widget.endroit;

    if (endroit != null) {
      _nomController.text = endroit.nom;
      _imageSelectionnee = endroit.image;
      _latitude = endroit.latitude;
      _longitude = endroit.longitude;
      _adresse = endroit.adresse;
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    super.dispose();
  }

  void _surPhotoSelectionnee(File image) {
    setState(() {
      _imageSelectionnee = image;
      _nouvellePhotoChoisie = true;
    });
  }

  void _surLocalisationSelectionnee(double lat, double lng, String adresse) {
    setState(() {
      _latitude = lat;
      _longitude = lng;
      _adresse = adresse;
    });
  }

  // Enregistrer un nouvel endroit ou modifier un endroit existant.
  Future<void> _enregistrerEndroit() async {
    final nom = _nomController.text.trim();

    if (nom.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Veuillez saisir un nom.')));
      return;
    }

    if (_imageSelectionnee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez prendre une photo.')),
      );
      return;
    }

    if (_enregistrementEnCours) return;

    setState(() => _enregistrementEnCours = true);

    try {
      final notifier = ref.read(endroitsProvider.notifier);

      if (_estEnModification) {
        // Modifier l'endroit existant.
        await notifier.modifierEndroit(
          id: widget.endroit!.id,
          nom: nom,
          image: _imageSelectionnee!,
          latitude: _latitude,
          longitude: _longitude,
          adresse: _adresse,
        );
      } else {
        // Ajouter un nouvel endroit.
        await notifier.ajouterEndroit(
          nom: nom,
          image: _imageSelectionnee!,
          latitude: _latitude,
          longitude: _longitude,
          adresse: _adresse,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _estEnModification
                ? 'Endroit modifié avec succès !'
                : 'Endroit ajouté avec succès !',
          ),
        ),
      );

      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l’enregistrement : $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _enregistrementEnCours = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _estEnModification
              ? "Modifier l'endroit"
              : "Ajout d'un nouvel endroit",
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Nom de l'endroit
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(
                labelText: "Nom de l'endroit",
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 16),

            const Text('Photo', style: TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 8),

            // Afficher la photo actuelle en mode modification.
            if (_estEnModification && !_nouvellePhotoChoisie) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  widget.endroit!.image,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Photo actuelle. Vous pouvez en prendre une nouvelle ci-dessous.',
              ),
              const SizedBox(height: 8),
            ],

            // Prendre ou remplacer la photo.
            ImagePrise(onPhotoSelectionnee: _surPhotoSelectionnee),

            const SizedBox(height: 16),

            const Text(
              'Localisation',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            if (_adresse != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Localisation actuelle : $_adresse',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),

            LocalisationPrise(
              onLocalisationSelectionnee: _surLocalisationSelectionnee,
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: _enregistrementEnCours ? null : _enregistrerEndroit,
              icon: _enregistrementEnCours
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(
                _enregistrementEnCours
                    ? 'Enregistrement...'
                    : _estEnModification
                    ? "Enregistrer les modifications"
                    : "Enregistrer l'endroit",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
