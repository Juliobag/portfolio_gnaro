import 'package:flutter/material.dart';
import '../../models/formation.dart';
import '../../services/database_service.dart';
import 'package:provider/provider.dart';

class FormationForm extends StatefulWidget {
  final Formation? formation;

  const FormationForm({super.key, this.formation});

  @override
  State<FormationForm> createState() => _FormationFormState();
}

class _FormationFormState extends State<FormationForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _dateController;
  late TextEditingController _trainerController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.formation?.title ?? '');
    _dateController = TextEditingController(text: widget.formation?.date ?? '');
    _trainerController = TextEditingController(text: widget.formation?.trainer ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _trainerController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final db = context.read<DatabaseService>();

    try {
      final formation = Formation(
        id: widget.formation?.id ?? '',
        title: _titleController.text,
        date: _dateController.text,
        trainer: _trainerController.text,
      );

      if (widget.formation == null) {
        await db.addFormation(formation);
      } else {
        await db.updateFormation(formation);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.formation == null ? "AJOUTER UNE FORMATION" : "MODIFIER LA FORMATION"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Titre de la formation"),
                validator: (value) => value == null || value.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(labelText: "Date"),
                validator: (value) => value == null || value.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _trainerController,
                decoration: const InputDecoration(labelText: "Formateur / École"),
                validator: (value) => value == null || value.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 32),
              _isLoading
                  ? const CircularProgressIndicator()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.5)),
                          ),
                          child: const Text("ANNULER"),
                        ),
                        ElevatedButton(
                          onPressed: _save,
                          child: const Text("ENREGISTRER"),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
