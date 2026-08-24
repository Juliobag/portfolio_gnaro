import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../utils/portfolio_image.dart';
import 'package:provider/provider.dart';
import '../models/cycle.dart';
import '../services/database_service.dart';
import '../utils/artistic_background.dart';
import 'piece_detail_view.dart';
import 'admin/cycle_form.dart';
import 'admin/piece_form.dart';
import 'admin/reorder_dialog.dart';
import '../models/piece_theatre.dart';
import '../services/cv_export_service.dart';

class RepertoireView extends StatelessWidget {
  const RepertoireView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final db = context.read<DatabaseService>();
    final user = context.watch<User?>();
    final isAdmin = user != null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          "RÉPERTOIRE",
          style: theme.textTheme.labelLarge?.copyWith(
            color: const Color(0xFFF3D878),
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.4,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => showCvExportSheet(context, db),
            icon: const Icon(Icons.description_outlined, size: 17),
            label: const Text('GÉNÉRER LE CV', style: TextStyle(fontSize: 10)),
          ),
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
      body: ArtisticBackground(
        child: StreamBuilder<List<Cycle>>(
          stream: db.getCycles(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final cycles = (snapshot.data ?? [])
                .map(
                  (cycle) => cycle.copyWith(
                    pieces: cycle.pieces
                        .where(
                          (piece) =>
                              piece.title.trim().isNotEmpty &&
                              (piece.summary.trim().isNotEmpty ||
                                  piece.extract.trim().isNotEmpty),
                        )
                        .toList(),
                  ),
                )
                .where(
                  (cycle) =>
                      cycle.title.trim().isNotEmpty && cycle.pieces.isNotEmpty,
                )
                .toList();

            if (cycles.isEmpty) {
              return Center(
                child: ArtisticSurface(
                  child: Text(
                    "Aucun cycle disponible.",
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFFE8EDF5),
                    ),
                  ),
                ),
              );
            }

            return SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.maxWidth >= 980
                      ? 3
                      : constraints.maxWidth >= 560
                      ? 2
                      : 1;

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 34,
                    ),
                    itemCount: cycles.length,
                    itemBuilder: (context, index) {
                      final cycle = cycles[index];
                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 54),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _CycleHeader(
                                  cycle: cycle,
                                  isAdmin: isAdmin,
                                  onEdit: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CycleForm(cycle: cycle),
                                    ),
                                  ),
                                  onDelete: () =>
                                      _confirmDeleteCycle(context, db, cycle),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  cycle.description,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: const Color(0xFFDDE6F3),
                                    fontStyle: FontStyle.italic,
                                    height: 1.55,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                if (isAdmin)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 18),
                                    child: Wrap(
                                      spacing: 12,
                                      runSpacing: 10,
                                      children: [
                                        TextButton.icon(
                                          icon: const Icon(
                                            Icons.add_circle_outline,
                                            size: 18,
                                          ),
                                          label: const Text(
                                            "AJOUTER UNE PIÈCE",
                                          ),
                                          onPressed: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  PieceForm(cycleId: cycle.id),
                                            ),
                                          ),
                                        ),
                                        TextButton.icon(
                                          onPressed: () => _showReorderPieces(
                                            context,
                                            db,
                                            cycle,
                                          ),
                                          icon: const Icon(
                                            Icons.reorder,
                                            size: 16,
                                          ),
                                          label: const Text(
                                            "RÉORDONNER LES PIÈCES",
                                            style: TextStyle(fontSize: 10),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: crossAxisCount,
                                        crossAxisSpacing: 22,
                                        mainAxisSpacing: 22,
                                        childAspectRatio: 0.82,
                                      ),
                                  itemCount: cycle.pieces.length,
                                  itemBuilder: (context, pIndex) {
                                    final piece = cycle.pieces[pIndex];
                                    return _PieceCard(
                                      piece: piece,
                                      cycleId: cycle.id,
                                      isAdmin: isAdmin,
                                      onEdit: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PieceForm(
                                            cycleId: cycle.id,
                                            piece: piece,
                                          ),
                                        ),
                                      ),
                                      onDelete: () => _confirmDeletePiece(
                                        context,
                                        db,
                                        cycle.id,
                                        piece,
                                      ),
                                    );
                                  },
                                ),
                                if (index < cycles.length - 1) ...[
                                  const SizedBox(height: 48),
                                  Center(child: ArtisticSectionMark(width: 58)),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  void _confirmDeleteCycle(
    BuildContext context,
    DatabaseService db,
    Cycle cycle,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmation"),
        content: Text(
          "Voulez-vous vraiment supprimer le cycle '${cycle.title}' et toutes ses pièces ?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ANNULER"),
          ),
          TextButton(
            onPressed: () async {
              await db.deleteCycle(cycle.id);
              if (context.mounted) Navigator.pop(context);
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

  void _confirmDeletePiece(
    BuildContext context,
    DatabaseService db,
    String cycleId,
    dynamic piece,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmation"),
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
              await db.deletePiece(cycleId, piece.id);
              if (context.mounted) Navigator.pop(context);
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
        itemBuilder: (cycle) =>
            Text(cycle.title, style: const TextStyle(color: Colors.white)),
        onSave: (newList) => db.updateCyclesOrder(newList),
      ),
    );
  }

  void _showReorderPieces(
    BuildContext context,
    DatabaseService db,
    Cycle cycle,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReorderItemsDialog<PieceTheatre>(
        title: "Ordre des Pièces — ${cycle.title}",
        initialItems: cycle.pieces,
        itemBuilder: (piece) =>
            Text(piece.title, style: const TextStyle(color: Colors.white)),
        onSave: (newList) => db.updatePiecesOrder(cycle.id, newList),
      ),
    );
  }
}

/// Ouvre le panneau d'export depuis le répertoire, la biographie ou la page auteur.
void showCvExportSheet(BuildContext context, DatabaseService db) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF07101D),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _CvExportSheet(db: db),
  );
}

class _CvExportSheet extends StatefulWidget {
  const _CvExportSheet({required this.db});

  final DatabaseService db;

  @override
  State<_CvExportSheet> createState() => _CvExportSheetState();
}

class _CvExportSheetState extends State<_CvExportSheet> {
  late final Future<CvData> _data = _loadData();
  bool _isExporting = false;

  Future<CvData> _loadData() async {
    final profileDocument = await widget.db.getGlobalContent().first;
    final experiences = await widget.db.getExperiences().first;
    final formations = await widget.db.getFormations().first;
    final awards = await widget.db.getAwards().first;
    final cycles = await widget.db.getCycles().first;
    final profile = profileDocument.data() as Map<String, dynamic>?;
    return CvExportService.fallback(
      profile: profile,
      experiences: experiences,
      formations: formations,
      awards: awards,
      cycles: cycles,
    );
  }

  Future<void> _export(
    CvData data,
    Future<void> Function(CvData data) action,
    String format,
  ) async {
    setState(() => _isExporting = true);
    try {
      await action(data);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('CV exporté au format $format.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("L'export du CV a échoué.")),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: FutureBuilder<CvData>(
          future: _data,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox(
                height: 180,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final data = snapshot.data!;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GÉNÉRER LE CV',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xFFF3D878),
                    letterSpacing: 2.2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Un CV structuré avec profil, expériences, formations, distinctions et œuvres du répertoire.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFDDE6F3),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(220, 50),
                        backgroundColor: const Color(0xFFF3D878),
                        foregroundColor: const Color(0xFF07101D),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      onPressed: _isExporting
                          ? null
                          : () =>
                                _export(data, CvExportService.exportPdf, 'PDF'),
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: const Text('TÉLÉCHARGER LE PDF'),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(220, 50),
                        backgroundColor: const Color(0xFF1E3A5F),
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFFF3D878)),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      onPressed: _isExporting
                          ? null
                          : () => _export(
                              data,
                              CvExportService.exportWord,
                              'Word',
                            ),
                      icon: const Icon(Icons.article_outlined),
                      label: const Text('TÉLÉCHARGER WORD'),
                    ),
                  ],
                ),
                if (_isExporting) ...[
                  const SizedBox(height: 18),
                  const LinearProgressIndicator(),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CycleHeader extends StatelessWidget {
  final Cycle cycle;
  final bool isAdmin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CycleHeader({
    required this.cycle,
    required this.isAdmin,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cycle.title.toUpperCase(),
                style: theme.textTheme.displayMedium?.copyWith(
                  color: const Color(0xFFF8FAFC),
                  letterSpacing: 2.8,
                  fontSize: 23,
                  fontWeight: FontWeight.w400,
                  height: 1.18,
                ),
              ),
              const SizedBox(height: 12),
              const ArtisticSectionMark(width: 34),
            ],
          ),
        ),
        if (isAdmin) ...[
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.edit, size: 20),
            tooltip: "Modifier le cycle",
            onPressed: onEdit,
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF07101D).withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(
              Icons.delete_outline,
              size: 20,
              color: Colors.redAccent,
            ),
            tooltip: "Supprimer le cycle",
            onPressed: onDelete,
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF07101D).withValues(alpha: 0.82),
            ),
          ),
        ],
      ],
    );
  }
}

class _PieceCard extends StatelessWidget {
  final PieceTheatre piece;
  final String cycleId;
  final bool isAdmin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PieceCard({
    required this.piece,
    required this.cycleId,
    required this.isAdmin,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Hero(
      tag: 'piece_${piece.id}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PieceDetailView(piece: piece, cycleId: cycleId),
            ),
          ),
          borderRadius: BorderRadius.circular(6),
          child: Ink(
            decoration: BoxDecoration(
              color: const Color(0xFF07101D).withValues(alpha: 0.82),
              border: Border.all(
                color: const Color(0xFFD7B646).withValues(alpha: 0.22),
              ),
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 28,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (piece.imageUrl != null)
                              Image(
                                image: PortfolioImage.provider(piece.imageUrl!),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const ColoredBox(
                                      color: Color(0xFF102033),
                                      child: Icon(
                                        Icons.image_not_supported_outlined,
                                        color: Colors.white24,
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
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.42),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 5,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          child: Column(
                            children: [
                              Text(
                                piece.title,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: const Color(0xFFF8FAFC),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  height: 1.22,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const ArtisticSectionMark(width: 18),
                              const SizedBox(height: 10),
                              Expanded(
                                child: Text(
                                  piece.summary,
                                  textAlign: TextAlign.center,
                                  maxLines: 4,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: const Color(0xFFDDE6F3),
                                    fontStyle: FontStyle.italic,
                                    height: 1.32,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "DÉCOUVRIR",
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: const Color(0xFFD7B646),
                                  fontSize: 9,
                                  letterSpacing: 2.4,
                                ),
                              ),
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
                          _CardAction(
                            icon: Icons.edit,
                            color: Colors.white,
                            tooltip: "Modifier la pièce",
                            onPressed: onEdit,
                          ),
                          const SizedBox(width: 8),
                          _CardAction(
                            icon: Icons.delete_outline,
                            color: Colors.redAccent,
                            tooltip: "Supprimer la pièce",
                            onPressed: onDelete,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  const _CardAction({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xFF07101D).withValues(alpha: 0.86),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 16, color: color),
          ),
        ),
      ),
    );
  }
}
