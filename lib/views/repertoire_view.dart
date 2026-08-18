import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cycle.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import 'piece_detail_view.dart';
import 'admin/cycle_form.dart';
import 'admin/piece_form.dart';

class RepertoireView extends StatelessWidget {
  const RepertoireView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final db = context.read<DatabaseService>();
    final auth = context.read<AuthService>();
    final isAdmin = auth.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "RÉPERTOIRE",
          style: theme.textTheme.labelLarge?.copyWith(letterSpacing: 4),
        ),
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CycleForm()),
              ),
            ),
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
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => CycleForm(cycle: cycle)),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20, color: Colors.redAccent),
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
                      child: TextButton.icon(
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        label: const Text("AJOUTER UNE PIÈCE"),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => PieceForm(cycleId: cycle.id)),
                        ),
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
                                    top: 4,
                                    right: 4,
                                    child: CircleAvatar(
                                      backgroundColor: Colors.black54,
                                      radius: 16,
                                      child: IconButton(
                                        icon: const Icon(Icons.edit, size: 14, color: Colors.white),
                                        onPressed: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (_) => PieceForm(cycleId: cycle.id, piece: piece)),
                                        ),
                                      ),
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

  void _confirmDeleteCycle(BuildContext context, DatabaseService db, Cycle cycle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer le cycle ?"),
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
}
