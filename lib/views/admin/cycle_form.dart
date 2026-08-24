import 'package:flutter/material.dart';
import '../../models/cycle.dart';
import '../../services/database_service.dart';
import 'package:provider/provider.dart';

class CycleForm extends StatefulWidget {
  final Cycle? cycle;

  const CycleForm({super.key, this.cycle});

  @override
  State<CycleForm> createState() => _CycleFormState();
}

class _CycleFormState extends State<CycleForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.cycle?.title ?? '');
    _descriptionController = TextEditingController(text: widget.cycle?.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final db = context.read<DatabaseService>();

    try {
      final cycle = Cycle(
        id: widget.cycle?.id ?? '',
        title: _titleController.text,
        description: _descriptionController.text,
        pieces: widget.cycle?.pieces ?? [],
      );

      if (widget.cycle == null) {
        await db.addCycle(cycle);
      } else {
        await db.updateCycle(cycle);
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
        title: Text(widget.cycle == null ? "AJOUTER UN CYCLE" : "MODIFIER LE CYCLE"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Titre du cycle"),
                validator: (value) => value == null || value.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: "Description"),
                maxLines: 5,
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
