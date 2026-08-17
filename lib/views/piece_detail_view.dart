import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/piece_theatre.dart';
import '../utils/image_helper.dart';
import '../services/storage_service.dart';
import '../services/database_service.dart';

class PieceDetailView extends StatefulWidget {
  final PieceTheatre piece;
  final String? cycleId; // Needed to update in Firestore

  const PieceDetailView({super.key, required this.piece, this.cycleId});

  @override
  State<PieceDetailView> createState() => _PieceDetailViewState();
}

class _PieceDetailViewState extends State<PieceDetailView> {
  String? _remoteImageUrl;
  bool _isUploading = false;

  Future<void> _changeImage() async {
    final user = context.read<User?>();
    if (user == null) return;

    final image = await ImageHelper.pickImageFromGallery();
    if (image != null) {
      setState(() => _isUploading = true);
      
      final storage = context.read<StorageService>();
      final db = context.read<DatabaseService>();

      try {
        // Ajout d'un timeout de 30 secondes pour éviter le blocage infini
        final url = await storage.uploadImage(image, 'pieces').timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            debugPrint("Upload timeout reached");
            return null;
          },
        );
        
        if (mounted) {
          setState(() => _isUploading = false);
        }

        if (url != null) {
          setState(() {
            _remoteImageUrl = url;
          });

          if (widget.cycleId != null) {
            final updatedPiece = widget.piece.copyWith(imageUrl: url);
            await db.updatePiece(widget.cycleId!, updatedPiece);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Image mise à jour avec succès !")),
              );
            }
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Échec du téléchargement (vérifiez votre connexion ou les règles Firebase).")),
            );
          }
        }
      } catch (e) {
        debugPrint("Exception during upload flow: $e");
        if (mounted) {
          setState(() => _isUploading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erreur inattendue : $e")),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<User?>();
    final isAdmin = user != null;
    final piece = widget.piece;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: theme.colorScheme.primary,
            actions: [
              if (isAdmin)
                IconButton(
                  icon: const Icon(Icons.photo_camera),
                  onPressed: _changeImage,
                  tooltip: "Changer l'image",
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  _remoteImageUrl != null
                      ? Image.network(_remoteImageUrl!, fit: BoxFit.cover)
                      : piece.imageUrl != null
                          ? Image.network(piece.imageUrl!, fit: BoxFit.cover)
                          : Container(color: theme.colorScheme.primary.withOpacity(0.1)),
                  if (_isUploading)
                    Container(
                      color: Colors.black45,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                ],
              ),
            ),
            iconTheme: IconThemeData(color: theme.colorScheme.secondary),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Hero(
                    tag: 'piece_${piece.id}',
                    child: Material(
                      color: Colors.transparent,
                      child: Text(
                        piece.title.toUpperCase(),
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontSize: 24,
                          letterSpacing: 2,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(height: 2, width: 30, color: theme.colorScheme.secondary),
                  const SizedBox(height: 30),
                  Text(
                    "RÉSUMÉ",
                    style: theme.textTheme.labelLarge?.copyWith(
                      letterSpacing: 2,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    piece.summary,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      height: 1.6,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface.withOpacity(0.5),
                      border: Border.all(color: theme.colorScheme.secondary.withOpacity(0.2)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "EXTRAIT DE L'ŒUVRE",
                          style: TextStyle(
                            letterSpacing: 3,
                            fontWeight: FontWeight.w400,
                            fontSize: 10,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          piece.extract,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontStyle: FontStyle.italic,
                            height: 1.8,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
