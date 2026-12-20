import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modele/endroit.dart';
import '../providers/endroits_provider.dart';
import '../vue/ajout_endroit.dart';
import '../vue/endroit_detail.dart';

class EndroitsList extends ConsumerWidget {
  const EndroitsList({super.key, required this.endroits});

  final List<Endroit> endroits;

  // Afficher les options après un appui long
  Future<void> _afficherOptions(
    BuildContext context,
    WidgetRef ref,
    Endroit endroit,
  ) async {
    final choix = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // En-tête : identification de l'endroit sélectionné
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundImage: FileImage(endroit.image),
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Options de cet endroit',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            endroit.nom,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          if (endroit.adresse != null)
                            Text(
                              endroit.adresse!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Option Modifier
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text('Modifier cet endroit'),
                onTap: () {
                  Navigator.pop(context, 'modifier');
                },
              ),

              // Option Supprimer
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Supprimer cet endroit'),
                onTap: () {
                  Navigator.pop(context, 'supprimer');
                },
              ),
            ],
          ),
        );
      },
    );

    if (!context.mounted) return;

    // MODIFICATION
    if (choix == 'modifier') {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => AjoutEndroit(endroit: endroit)));
    }

    // SUPPRESSION
    if (choix == 'supprimer') {
      final confirmation = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Confirmer la suppression'),

            content: Text('Voulez-vous vraiment supprimer "${endroit.nom}" ?'),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: const Text('Annuler'),
              ),

              TextButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: const Text(
                  'Supprimer',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          );
        },
      );

      if (confirmation == true && context.mounted) {
        try {
          await ref
              .read(endroitsProvider.notifier)
              .supprimerEndroit(endroit.id);

          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Endroit supprimé avec succès.')),
          );
        } catch (e) {
          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de la suppression : $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Liste vide
    if (endroits.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.place_outlined, size: 64, color: Colors.grey),

            SizedBox(height: 16),

            Text(
              'Aucun endroit favori pour le moment.',
              style: TextStyle(color: Colors.grey),
            ),

            SizedBox(height: 8),

            Text(
              'Appuyez sur + pour en ajouter un.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      );
    }

    // Liste des endroits
    return ListView.builder(
      itemCount: endroits.length,
      itemBuilder: (context, index) {
        final endroit = endroits[index];

        return ListTile(
          // Photo
          leading: CircleAvatar(
            backgroundImage: FileImage(endroit.image),
            radius: 26,
          ),

          // Nom
          title: Text(endroit.nom),

          // Adresse
          subtitle: endroit.adresse != null
              ? Text(
                  endroit.adresse!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : null,

          trailing: const Icon(Icons.chevron_right),

          // Appui simple : afficher les détails
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => EndroitDetail(endroit: endroit),
              ),
            );
          },

          // Appui long : afficher les options
          onLongPress: () {
            _afficherOptions(context, ref, endroit);
          },
        );
      },
    );
  }
}
