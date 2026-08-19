import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/image_picker_dialog.dart';
import '../../models/piece_theatre.dart';
import '../../services/database_service.dart';
import '../../services/storage_service.dart';
import '../../utils/portfolio_image.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class PieceForm extends StatefulWidget {
  final String cycleId;
  final PieceTheatre? piece;

  const PieceForm({super.key, required this.cycleId, this.piece});

  @override
  State<PieceForm> createState() => _PieceFormState();
}

class _PieceFormState extends State<PieceForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _summaryController;
  late TextEditingController _extractController;
  String? _imageUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.piece?.title ?? '');
    _summaryController = TextEditingController(
      text: widget.piece?.summary ?? '',
    );
    _extractController = TextEditingController(
      text: widget.piece?.extract ?? '',
    );
    _imageUrl = widget.piece?.imageUrl;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    _extractController.dispose();
    super.dispose();
  }

  Future<void> _selectImage() async {
    final result = await ImagePickerDialog.show(context);
    if (result == null) return;

    if (result is XFile) {
      setState(() => _isLoading = true);
      try {
        final url = await StorageService().uploadImage(result, 'pieces');
        if (mounted) setState(() => _imageUrl = url);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Erreur image : $e')));
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    } else if (result == "url") {
      final url = await UrlInputDialog.show(context, initialValue: _imageUrl);
      if (url != null && url.isNotEmpty) {
        setState(() {
          _imageUrl = url;
        });
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final db = context.read<DatabaseService>();

    try {
      final piece = PieceTheatre(
        id: widget.piece?.id ?? const Uuid().v4(),
        title: _titleController.text,
        summary: _summaryController.text,
        extract: _extractController.text,
        imageUrl: _imageUrl,
      );

      if (widget.piece == null) {
        await db.addPiece(widget.cycleId, piece);
      } else {
        await db.updatePiece(widget.cycleId, piece);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Erreur : $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.piece == null ? "AJOUTER UNE PIÈCE" : "MODIFIER LA PIÈCE",
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _selectImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(8),
                    image: _imageUrl != null
                        ? DecorationImage(
                            image: PortfolioImage.provider(_imageUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _imageUrl == null
                      ? const Icon(
                          Icons.add_a_photo,
                          size: 50,
                          color: Colors.white54,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "Titre de la pièce",
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _summaryController,
                decoration: const InputDecoration(labelText: "Résumé"),
                maxLines: 3,
                validator: (value) =>
                    value == null || value.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _extractController,
                decoration: const InputDecoration(labelText: "Extrait"),
                maxLines: 10,
                validator: (value) =>
                    value == null || value.isEmpty ? "Champ requis" : null,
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
                            side: BorderSide(
                              color: Theme.of(
                                context,
                              ).colorScheme.secondary.withOpacity(0.5),
                            ),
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
