import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../utils/portfolio_image.dart';
import 'package:provider/provider.dart';
import '../models/piece_theatre.dart';
import '../models/cycle.dart';
import '../services/database_service.dart';
import '../utils/artistic_background.dart';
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
          backgroundColor: Colors.transparent,
          body: ArtisticBackground(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 300,
                  pinned: true,
                  backgroundColor: const Color(0xFF020617),
                  actions: [
                    if (isAdmin && cycleId != null) ...[
                      IconButton(
                        icon: const Icon(Icons.edit),
                        tooltip: "Modifier la pièce",
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PieceForm(
                              cycleId: cycleId!,
                              piece: currentPiece,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        tooltip: "Supprimer la pièce",
                        onPressed: () => _confirmDelete(context, db),
                      ),
                    ],
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (currentPiece.imageUrl != null)
                          Image(
                            image: PortfolioImage.provider(
                              currentPiece.imageUrl!,
                            ),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const ColoredBox(
                                  color: Color(0xFF102033),
                                  child: Icon(
                                    Icons.broken_image,
                                    color: Colors.white24,
                                    size: 50,
                                  ),
                                ),
                          )
                        else
                          const ColoredBox(color: Color(0xFF102033)),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.08),
                                Colors.black.withValues(alpha: 0.72),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  iconTheme: const IconThemeData(color: Color(0xFFF3D878)),
                ),
                SliverToBoxAdapter(
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 34,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 860),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Hero(
                                tag: 'piece_${currentPiece.id}',
                                child: Material(
                                  color: Colors.transparent,
                                  child: Text(
                                    currentPiece.title.toUpperCase(),
                                    style: theme.textTheme.displayLarge
                                        ?.copyWith(
                                          color: const Color(0xFFF8FAFC),
                                          fontSize: 28,
                                          letterSpacing: 3.2,
                                          height: 1.16,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black.withValues(
                                                alpha: 0.44,
                                              ),
                                              blurRadius: 18,
                                              offset: const Offset(0, 8),
                                            ),
                                          ],
                                        ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              const ArtisticSectionMark(),
                              const SizedBox(height: 30),
                              Text(
                                "RÉSUMÉ",
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: const Color(0xFFD7B646),
                                  letterSpacing: 2.4,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ArtisticSurface(
                                child: Text(
                                  currentPiece.summary,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: const Color(0xFFE8EDF5),
                                    height: 1.65,
                                    fontSize: 17,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 34),
                              ArtisticSurface(
                                padding: const EdgeInsets.all(28),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "EXTRAIT DE L'ŒUVRE",
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(
                                            color: const Color(0xFFD7B646),
                                            letterSpacing: 3,
                                            fontSize: 10,
                                          ),
                                    ),
                                    const SizedBox(height: 20),
                                    Text(
                                      currentPiece.extract,
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            color: const Color(0xFFE8EDF5),
                                            fontStyle: FontStyle.italic,
                                            height: 1.84,
                                            fontSize: 16,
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
                    ),
                  ),
                ),
              ],
            ),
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
        content: Text(
          "Voulez-vous vraiment supprimer la pièce '${piece.title}' ?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ANNULER"),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              await db.deletePiece(cycleId!, piece.id);
              if (navigator.mounted) {
                navigator.pop();
                navigator.pop();
              }
            },
            child: const Text(
              "SUPPRIMER",
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }
}
