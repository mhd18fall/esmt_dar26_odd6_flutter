import 'package:flutter/material.dart';
import '../models/releve_model.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({Key? key}) : super(key: key);

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _forageController = TextEditingController();
  final _phController = TextEditingController();
  final _turbiditeController = TextEditingController();

  bool _showPhAlert = false;
  ReleveQualite? _existingReleve;
  bool _isInit = List.empty().isEmpty; // Pour exécuter le code d'initialisation une seule fois

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      // On vérifie si un relevé existant a été passé en argument pour modification
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null && args is ReleveQualite) {
        _existingReleve = args;
        // Pré-remplissage du formulaire (exigence CRUD)
        _forageController.text = _existingReleve!.forage;
        _phController.text = _existingReleve!.ph.toString();
        _turbiditeController.text = _existingReleve!.turbidite.toString();
        _checkPhLimit();
      }
      _isInit = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _phController.addListener(_checkPhLimit);
  }

  void _checkPhLimit() {
    final phValue = double.tryParse(_phController.text);
    if (phValue != null && (phValue < 6.5 || phValue > 8.5)) {
      if (!_showPhAlert) {
        setState(() {
          _showPhAlert = true;
        });
      }
    } else {
      if (_showPhAlert) {
        setState(() {
          _showPhAlert = false;
        });
      }
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final updatedOrNewReleve = ReleveQualite(
        // Si on modifie, on garde le même ID, sinon on en génère un nouveau
        id: _existingReleve?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        forage: _forageController.text,
        ph: double.parse(_phController.text),
        turbidite: double.parse(_turbiditeController.text),
        date: _existingReleve?.date ?? DateTime.now(),
      );
      
      // On renvoie l'objet à l'écran précédent
      Navigator.of(context).pop(updatedOrNewReleve);
    }
  }

  @override
  void dispose() {
    _forageController.dispose();
    _phController.dispose();
    _turbiditeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _existingReleve != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier le Relevé' : 'Saisir un Relevé'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _forageController,
                decoration: const InputDecoration(
                  labelText: 'Nom du Forage rattaché',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.maps_home_work),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Veuillez renseigner ce champ' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phController,
                decoration: const InputDecoration(
                  labelText: 'Indice de Potentiel Hydrogène (pH)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.science),
                  hintText: 'Ex: 7.2',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Veuillez entrer une valeur';
                  final parsed = double.tryParse(val);
                  if (parsed == null || parsed < 0 || parsed > 14) return 'Entrez un pH valide entre 0 et 14';
                  return null;
                },
              ),
              
              if (_showPhAlert) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.redAccent),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning, color: Colors.redAccent),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Attention : pH hors de la plage normale d'eau potable [6.5 - 8.5] selon l'OMS.",
                          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 16),
              TextFormField(
                controller: _turbiditeController,
                decoration: const InputDecoration(
                  labelText: 'Turbidité de l\'eau (en NTU)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.opacity),
                  hintText: 'Ex: 1.2',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Veuillez entrer une valeur';
                  if (double.tryParse(val) == null) return 'Nombre décimal requis';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: Text(isEditing ? 'Enregistrer les modifications' : 'Enregistrer le Relevé'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}