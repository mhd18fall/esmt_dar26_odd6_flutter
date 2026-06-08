import 'package:flutter/material.dart';
import '../models/releve_model.dart';
import '../widgets/releve_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<ReleveQualite> _allReleves = [
    ReleveQualite(id: '1', forage: 'Forage Pout 2', ph: 7.2, turbidite: 1.5, date: DateTime.now()),
    ReleveQualite(id: '2', forage: 'Forage Touba Ndiaye', ph: 6.1, turbidite: 4.2, date: DateTime.now().subtract(const Duration(days: 1))),
    ReleveQualite(id: '3', forage: 'Forage Ndoyene', ph: 8.9, turbidite: 2.0, date: DateTime.now().subtract(const Duration(days: 2))),
    ReleveQualite(id: '4', forage: 'Forage Richard Toll B', ph: 7.8, turbidite: 0.8, date: DateTime.now()),
  ];

  bool _showOnlyNonPotable = false;

  // C - CREATE : Ajouter un nouvel élément
  void _navigateAndCreate() async {
    final result = await Navigator.pushNamed(context, '/form');
    if (result != null && result is ReleveQualite) {
      setState(() {
        _allReleves.add(result);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nouveau relevé enregistré !')),
      );
    }
  }

  // U - UPDATE : Modifier un élément existant
  void _navigateAndEdit(ReleveQualite releve) async {
    // On passe le relevé entier en argument pour pré-remplir le formulaire
    final result = await Navigator.pushNamed(context, '/form', arguments: releve);
    if (result != null && result is ReleveQualite) {
      setState(() {
        final index = _allReleves.indexWhere((element) => element.id == result.id);
        if (index != -1) {
          _allReleves[index] = result; // Remplacement des anciennes valeurs
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Relevé mis à jour avec succès !')),
      );
    }
  }

  // D - DELETE : Supprimer avec dialogue de confirmation
  void _deleteReleve(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer ce relevé de qualité ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _allReleves.removeWhere((item) => item.id == id);
              });
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Relevé supprimé de la liste.')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<ReleveQualite> displayedReleves = _showOnlyNonPotable
        ? _allReleves.where((r) => !r.isPotable).toList()
        : _allReleves;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Qualité de l\'Eau - ODD 6'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.pushNamed(context, '/about'),
          )
        ],
      ),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text(
              "Filtrer les relevés non potables",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text("Affiche uniquement les anomalies (pH hors normes)"),
            value: _showOnlyNonPotable,
            activeColor: Theme.of(context).primaryColor,
            onChanged: (value) {
              setState(() {
                _showOnlyNonPotable = value;
              });
            },
          ),
          const Divider(height: 1),
          Expanded(
            child: displayedReleves.isEmpty
                ? const Center(child: Text('Aucun relevé disponible.'))
                : ListView.builder(
                    itemCount: displayedReleves.length,
                    itemBuilder: (context, index) {
                      final releve = displayedReleves[index];
                      return ReleveCard(
                        releve: releve,
                        onDelete: () => _deleteReleve(releve.id),
                        onEdit: () => _navigateAndEdit(releve), // Lancement de la modification
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/detail',
                            arguments: releve.forage,
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateAndCreate,
        child: const Icon(Icons.add),
      ),
    );
  }
}