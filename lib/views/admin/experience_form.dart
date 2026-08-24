import 'package:flutter/material.dart';
import '../../models/experience.dart';
import '../../services/database_service.dart';
import 'package:provider/provider.dart';

class ExperienceForm extends StatefulWidget {
  final Experience? experience;

  const ExperienceForm({super.key, this.experience});

  @override
  State<ExperienceForm> createState() => _ExperienceFormState();
}

class _ExperienceFormState extends State<ExperienceForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _orgController;
  late TextEditingController _periodController;
  late TextEditingController _descController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.experience?.title ?? '');
    _orgController = TextEditingController(text: widget.experience?.organization ?? '');
    _periodController = TextEditingController(text: widget.experience?.period ?? '');
    _descController = TextEditingController(text: widget.experience?.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _orgController.dispose();
    _periodController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final db = context.read<DatabaseService>();

    try {
      final experience = Experience(
        id: widget.experience?.id ?? '',
        title: _titleController.text,
        organization: _orgController.text,
        period: _periodController.text,
        description: _descController.text,
      );

      if (widget.experience == null) {
        await db.addExperience(experience);
      } else {
        await db.updateExperience(experience);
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
        title: Text(widget.experience == null ? "AJOUTER UNE EXPÉRIENCE" : "MODIFIER L'EXPÉRIENCE"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Poste / Titre"),
                validator: (value) => value == null || value.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _orgController,
                decoration: const InputDecoration(labelText: "Organisation"),
                validator: (value) => value == null || value.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _periodController,
                decoration: const InputDecoration(labelText: "Période"),
                validator: (value) => value == null || value.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: "Description"),
                maxLines: 4,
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
