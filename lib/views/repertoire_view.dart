import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cycle.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import 'piece_detail_view.dart';
import 'admin/cycle_form.dart';
import 'admin/piece_form.dart';
import 'admin/reorder_dialog.dart';
import '../models/piece_theatre.dart';

class RepertoireView extends StatelessWidget {
  const RepertoireView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final db = context.read<DatabaseService>();
    final user = context.watch<User?>();
    final isAdmin = user != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "RÉPERTOIRE",
          style: theme.textTheme.labelLarge?.copyWith(letterSpacing: 4),
        ),
        actions: [
          if (isAdmin) ...[
            TextButton.icon(
              onPressed: () => _showReorderCycles(context, db),
              icon: const Icon(Icons.reorder, size: 16),
              label: const Text("ORDRE", style: TextStyle(fontSize: 10)),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: "Ajouter un cycle",
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CycleForm()),
              ),
            ),
          ],
        ],
      ),
      body: StreamBuilder<List<Cycle>>(
        stream: db.getCycles(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final cycles = snapshot.data ?? [];
          
          if (cycles.isEmpty) {
            return const Center(child: Text("Aucun cycle disponible."));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
            itemCount: cycles.length,
            itemBuilder: (context, index) {
              final cycle = cycles[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          cycle.title.toUpperCase(),
                          style: theme.textTheme.displayMedium?.copyWith(
                            letterSpacing: 2,
                            fontSize: 20,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      if (isAdmin) ...[
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          tooltip: "Modifier le cycle",
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => CycleForm(cycle: cycle)),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                          tooltip: "Supprimer le cycle",
                          onPressed: () => _confirmDeleteCycle(context, db, cycle),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cycle.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: theme.textTheme.bodyMedium?.color?.withOpacity(0.85),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (isAdmin)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Row(
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.add_circle_outline, size: 18),
                            label: const Text("AJOUTER UNE PIÈCE"),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => PieceForm(cycleId: cycle.id)),
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () => _showReorderPieces(context, db, cycle),
                            icon: const Icon(Icons.reorder, size: 16),
                            label: const Text("RÉORDONNER LES PIÈCES", style: TextStyle(fontSize: 10)),
                          ),
                        ],
                      ),
                    ),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: cycle.pieces.length,
                    itemBuilder: (context, pIndex) {
                      final piece = cycle.pieces[pIndex];
                      return Hero(
                        tag: 'piece_${piece.id}',
                        child: Material(
                          elevation: 4,
                          shadowColor: Colors.black.withOpacity(0.2),
                          color: theme.cardTheme.color,
                          shape: theme.cardTheme.shape,
                          child: InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => PieceDetailView(
                                piece: piece,
                                cycleId: cycle.id,
                              )),
                            ),
                            child: Stack(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: piece.imageUrl != null
                                          ? Image.network(
                                              piece.imageUrl!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) => Container(
                                                color: theme.colorScheme.primary.withOpacity(0.05),
                                                child: const Icon(Icons.image_not_supported_outlined, color: Colors.white10),
                                              ),
                                            )
                                          : Container(color: theme.colorScheme.primary.withOpacity(0.05)),
                                    ),
                                    Expanded(
                                      flex: 6,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          children: [
                                            const SizedBox(height: 4),
                                            Text(
                                              piece.title,
                                              textAlign: TextAlign.center,
                                              style: theme.textTheme.bodyLarge?.copyWith(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14,
                                                color: theme.textTheme.bodyLarge?.color,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Container(
                                              height: 1,
                                              width: 20,
                                              color: theme.colorScheme.secondary,
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              piece.summary,
                                              textAlign: TextAlign.center,
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodySmall?.copyWith(
                                                fontStyle: FontStyle.italic,
                                                height: 1.1,
                                                fontSize: 11,
                                                color: theme.textTheme.bodyMedium?.color?.withOpacity(0.9),
                                              ),
                                            ),
                                            const Spacer(),
                                            Text(
                                              "DÉCOUVRIR",
                                              style: TextStyle(
                                                fontSize: 8,
                                                letterSpacing: 2,
                                                color: theme.colorScheme.secondary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (isAdmin)
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Row(
                                      children: [
                                        _buildCircularAdminButton(
                                          icon: Icons.edit, 
                                          color: Colors.white,
                                          tooltip: "Modifier la pièce",
                                          onPressed: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (_) => PieceForm(cycleId: cycle.id, piece: piece)),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        _buildCircularAdminButton(
                                          icon: Icons.delete_outline, 
                                          color: Colors.redAccent,
                                          tooltip: "Supprimer la pièce",
                                          onPressed: () => _confirmDeletePiece(context, db, cycle.id, piece),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 60),
                  if (index < cycles.length - 1)
                    Center(
                      child: Container(
                        height: 1,
                        width: 100,
                        color: Colors.black12,
                        margin: const EdgeInsets.only(bottom: 60),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCircularAdminButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: const Color(0xFF0F172A), // Slate 900
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(icon, size: 16, color: color),
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDeleteCycle(BuildContext context, DatabaseService db, Cycle cycle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmation"),
        content: Text("Voulez-vous vraiment supprimer le cycle '${cycle.title}' et toutes ses pièces ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ANNULER")),
          TextButton(
            onPressed: () async {
              await db.deleteCycle(cycle.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("SUPPRIMER", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _confirmDeletePiece(BuildContext context, DatabaseService db, String cycleId, dynamic piece) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmation"),
        content: Text("Voulez-vous vraiment supprimer la pièce '${piece.title}' ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ANNULER")),
          TextButton(
            onPressed: () async {
              await db.deletePiece(cycleId, piece.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("SUPPRIMER", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _showReorderCycles(BuildContext context, DatabaseService db) async {
    final items = await db.getCycles().first;
    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReorderItemsDialog<Cycle>(
        title: "Ordre des Cycles",
        initialItems: items,
        itemBuilder: (cycle) => Text(cycle.title, style: const TextStyle(color: Colors.white)),
        onSave: (newList) => db.updateCyclesOrder(newList),
      ),
    );
  }

  void _showReorderPieces(BuildContext context, DatabaseService db, Cycle cycle) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReorderItemsDialog<PieceTheatre>(
        title: "Ordre des Pièces — ${cycle.title}",
        initialItems: cycle.pieces,
        itemBuilder: (piece) => Text(piece.title, style: const TextStyle(color: Colors.white)),
        onSave: (newList) => db.updatePiecesOrder(cycle.id, newList),
      ),
    );
  }
}
