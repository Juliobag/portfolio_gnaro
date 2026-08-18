import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/piece_theatre.dart';
import '../models/cycle.dart';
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

    return StreamBuilder<List<Cycle>>(
      stream: db.getCycles(),
      builder: (context, snapshot) {
        // Find the latest version of this piece in the stream
        PieceTheatre currentPiece = piece;
        if (snapshot.hasData && cycleId != null) {
          try {
            final cycle = snapshot.data!.firstWhere((c) => c.id == cycleId);
            currentPiece = cycle.pieces.firstWhere((p) => p.id == piece.id);
          } catch (_) {
            // Cycle or piece might have been deleted, or not yet in DB
          }
        }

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
                        MaterialPageRoute(builder: (_) => PieceForm(cycleId: cycleId!, piece: currentPiece)),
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
                  background: currentPiece.imageUrl != null
                      ? Image.network(
                          currentPiece.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: theme.colorScheme.primary.withOpacity(0.1),
                            child: const Icon(Icons.broken_image, color: Colors.white24, size: 50),
                          ),
                        )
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
                        tag: 'piece_${currentPiece.id}',
                        child: Material(
                          color: Colors.transparent,
                          child: Text(
                            currentPiece.title.toUpperCase(),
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
                        currentPiece.summary,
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
                              currentPiece.extract,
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
      },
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
