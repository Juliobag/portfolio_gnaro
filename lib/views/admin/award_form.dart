import 'package:flutter/material.dart';
import '../../models/award.dart';
import '../../services/database_service.dart';
import 'package:provider/provider.dart';

class AwardForm extends StatefulWidget {
  final Award? award;

  const AwardForm({super.key, this.award});

  @override
  State<AwardForm> createState() => _AwardFormState();
}

class _AwardFormState extends State<AwardForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _yearController;
  late TextEditingController _descriptionController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.award?.title ?? '');
    _yearController = TextEditingController(text: widget.award?.year ?? '');
    _descriptionController = TextEditingController(text: widget.award?.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _yearController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final db = context.read<DatabaseService>();

    try {
      final award = Award(
        id: widget.award?.id ?? '',
        title: _titleController.text,
        year: _yearController.text,
        description: _descriptionController.text,
      );

      if (widget.award == null) {
        await db.addAward(award);
      } else {
        await db.updateAward(award);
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
        title: Text(widget.award == null ? "AJOUTER UN PRIX" : "MODIFIER LE PRIX"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Titre du prix"),
                validator: (value) => value == null || value.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _yearController,
                decoration: const InputDecoration(labelText: "Année"),
                keyboardType: TextInputType.number,
                validator: (value) => value == null || value.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: "Description"),
                maxLines: 3,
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
