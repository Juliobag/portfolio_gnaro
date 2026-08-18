import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/piece_theatre.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import 'admin/piece_form.dart';

class PieceDetailView extends StatelessWidget {
  final PieceTheatre piece;
  final String? cycleId;

  const PieceDetailView({super.key, required this.piece, this.cycleId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<User?>();
    final db = context.read<DatabaseService>();
    final isAdmin = user != null;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: theme.colorScheme.primary,
            actions: [
              if (isAdmin && cycleId != null) ...[
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: "Modifier la pièce",
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PieceForm(cycleId: cycleId!, piece: piece)),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: "Supprimer la pièce",
                  onPressed: () => _confirmDelete(context, db),
                ),
              ],
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: piece.imageUrl != null
                  ? Image.network(piece.imageUrl!, fit: BoxFit.cover)
                  : Container(color: theme.colorScheme.primary.withOpacity(0.1)),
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

  void _confirmDelete(BuildContext context, DatabaseService db) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer la pièce ?"),
        content: Text("Voulez-vous vraiment supprimer la pièce '${piece.title}' ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ANNULER")),
          TextButton(
            onPressed: () async {
              await db.deletePiece(cycleId!, piece.id);
              if (context.mounted) {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Back to repertoire
              }
            },
            child: const Text("SUPPRIMER", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
