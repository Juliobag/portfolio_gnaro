import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/award.dart';
import '../models/experience.dart';
import '../models/formation.dart';
import '../services/database_service.dart';
import '../utils/artistic_background.dart';
import 'admin/award_form.dart';
import 'admin/experience_form.dart';
import 'admin/formation_form.dart';
import 'admin/reorder_dialog.dart';
import 'repertoire_view.dart';

class BioView extends StatelessWidget {
  const BioView({super.key});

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
          "BIOGRAPHIE",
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
        ],
      ),
      body: ArtisticBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PageTitle(
                      title: "Parcours",
                      subtitle:
                          "Une trajectoire d'ecriture, de scene et de transmission.",
                    ),
                    const SizedBox(height: 28),
                    StreamBuilder(
                      stream: db.getGlobalContent(),
                      builder: (context, snapshot) {
                        final bio =
                            (snapshot.data?.data()
                                as Map<String, dynamic>?)?['biography'] ??
                            "...";
                        return GestureDetector(
                          onLongPress: () {
                            if (isAdmin) {
                              _editGlobalField(context, db, "biography", bio);
                            }
                          },
                          child: ArtisticSurface(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 26,
                            ),
                            child: Stack(
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(
                                    right: isAdmin ? 42 : 0,
                                  ),
                                  child: Text(
                                    bio,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: const Color(0xFFE8EDF5),
                                      height: 1.75,
                                    ),
                                  ),
                                ),
                                if (isAdmin)
                                  Positioned(
                                    top: -8,
                                    right: -8,
                                    child: IconButton(
                                      tooltip: 'Modifier la biographie',
                                      onPressed: () => _editGlobalField(
                                        context,
                                        db,
                                        'biography',
                                        bio,
                                      ),
                                      icon: const Icon(Icons.edit_outlined),
                                      color: const Color(0xFFF3D878),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 44),
                    StreamBuilder<List<Award>>(
                      stream: db.getAwards(),
                      builder: (context, snapshot) {
                        final awards = (snapshot.data ?? [])
                            .where(
                              (award) =>
                                  award.title.trim().isNotEmpty &&
                                  (award.year.trim().isNotEmpty ||
                                      award.description.trim().isNotEmpty),
                            )
                            .toList();
                        if (awards.isEmpty) return const SizedBox.shrink();
                        return Column(
                          children: [
                            _buildSectionHeader(
                              context,
                              "Prix et Reconnaissances",
                              isAdmin,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AwardForm(),
                                ),
                              ),
                              onReorder: () => _showReorderAwards(context, db),
                            ),
                            const SizedBox(height: 16),
                            ...awards.map(
                              (award) => _InfoItem(
                                icon: Icons.workspace_premium_outlined,
                                title: "${award.title} (${award.year})",
                                description: award.description,
                                actions: isAdmin
                                    ? _adminActions(
                                        context,
                                        edit: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AwardForm(award: award),
                                          ),
                                        ),
                                        delete: () => _confirmDelete(
                                          context,
                                          "ce prix",
                                          () => db.deleteAward(award.id),
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 38),
                    StreamBuilder<List<Experience>>(
                      stream: db.getExperiences(),
                      builder: (context, snapshot) {
                        final experiences = (snapshot.data ?? [])
                            .where(
                              (experience) =>
                                  experience.title.trim().isNotEmpty &&
                                  (experience.organization.trim().isNotEmpty ||
                                      experience.period.trim().isNotEmpty ||
                                      experience.description.trim().isNotEmpty),
                            )
                            .toList();
                        if (experiences.isEmpty) return const SizedBox.shrink();
                        return Column(
                          children: [
                            _buildSectionHeader(
                              context,
                              "Experiences",
                              isAdmin,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ExperienceForm(),
                                ),
                              ),
                              onReorder: () =>
                                  _showReorderExperiences(context, db),
                            ),
                            const SizedBox(height: 16),
                            ...experiences.map(
                              (experience) => _InfoItem(
                                icon: Icons.theater_comedy_outlined,
                                title: experience.title,
                                subtitle:
                                    "${experience.organization} - ${experience.period}",
                                description: experience.description,
                                actions: isAdmin
                                    ? _adminActions(
                                        context,
                                        edit: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => ExperienceForm(
                                              experience: experience,
                                            ),
                                          ),
                                        ),
                                        delete: () => _confirmDelete(
                                          context,
                                          "cette experience",
                                          () => db.deleteExperience(
                                            experience.id,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 38),
                    StreamBuilder<List<Formation>>(
                      stream: db.getFormations(),
                      builder: (context, snapshot) {
                        final formations = (snapshot.data ?? [])
                            .where(
                              (formation) =>
                                  formation.title.trim().isNotEmpty &&
                                  (formation.date.trim().isNotEmpty ||
                                      formation.trainer.trim().isNotEmpty),
                            )
                            .toList();
                        if (formations.isEmpty) return const SizedBox.shrink();
                        return Column(
                          children: [
                            _buildSectionHeader(
                              context,
                              "Formations",
                              isAdmin,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const FormationForm(),
                                ),
                              ),
                              onReorder: () =>
                                  _showReorderFormations(context, db),
                            ),
                            const SizedBox(height: 16),
                            ...formations.map(
                              (formation) => _InfoItem(
                                icon: Icons.school_outlined,
                                title: "${formation.date} - ${formation.title}",
                                subtitle: "Anime par ${formation.trainer}",
                                actions: isAdmin
                                    ? _adminActions(
                                        context,
                                        edit: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => FormationForm(
                                              formation: formation,
                                            ),
                                          ),
                                        ),
                                        delete: () => _confirmDelete(
                                          context,
                                          "cette formation",
                                          () =>
                                              db.deleteFormation(formation.id),
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _adminActions(
    BuildContext context, {
    required VoidCallback edit,
    required VoidCallback delete,
  }) {
    return [
      _buildAdminActionButton(
        icon: Icons.edit,
        color: const Color(0xFFD7B646),
        label: "MODIFIER",
        onPressed: edit,
      ),
      _buildAdminActionButton(
        icon: Icons.delete_outline,
        color: Colors.redAccent,
        label: "SUPPRIMER",
        onPressed: delete,
      ),
    ];
  }

  Widget _buildAdminActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    required String label,
  }) {
    return Tooltip(
      message: label,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 18, color: color),
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFF07101D).withValues(alpha: 0.82),
          side: BorderSide(color: color.withValues(alpha: 0.28)),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    bool isAdmin,
    VoidCallback onAdd, {
    VoidCallback? onReorder,
  }) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: theme.textTheme.displayMedium?.copyWith(
                  color: const Color(0xFFF8FAFC),
                  fontSize: 21,
                  letterSpacing: 2.4,
                ),
              ),
              const SizedBox(height: 10),
              const ArtisticSectionMark(width: 30),
            ],
          ),
        ),
        if (isAdmin) ...[
          if (onReorder != null)
            TextButton.icon(
              onPressed: onReorder,
              icon: const Icon(Icons.reorder, size: 16),
              label: const Text("ORDRE", style: TextStyle(fontSize: 10)),
            ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add, size: 18),
            label: const Text("AJOUTER"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD7B646),
              foregroundColor: const Color(0xFF06101D),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _showReorderAwards(BuildContext context, DatabaseService db) async {
    final items = await db.getAwards().first;
    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReorderItemsDialog<Award>(
        title: "Ordre des Prix",
        initialItems: items,
        itemBuilder: (award) =>
            Text(award.title, style: const TextStyle(color: Colors.white)),
        onSave: (newList) => db.updateAwardsOrder(newList),
      ),
    );
  }

  void _showReorderExperiences(BuildContext context, DatabaseService db) async {
    final items = await db.getExperiences().first;
    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReorderItemsDialog<Experience>(
        title: "Ordre des Experiences",
        initialItems: items,
        itemBuilder: (exp) =>
            Text(exp.title, style: const TextStyle(color: Colors.white)),
        onSave: (newList) => db.updateExperiencesOrder(newList),
      ),
    );
  }

  void _showReorderFormations(BuildContext context, DatabaseService db) async {
    final items = await db.getFormations().first;
    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReorderItemsDialog<Formation>(
        title: "Ordre des Formations",
        initialItems: items,
        itemBuilder: (formation) =>
            Text(formation.title, style: const TextStyle(color: Colors.white)),
        onSave: (newList) => db.updateFormationsOrder(newList),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    String itemLabel,
    VoidCallback onDelete,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmation"),
        content: Text(
          "Voulez-vous vraiment supprimer $itemLabel ? Cette action est irreversible.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("ANNULER"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              "SUPPRIMER",
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      onDelete();
    }
  }

  Future<void> _editGlobalField(
    BuildContext context,
    DatabaseService db,
    String field,
    String currentValue,
  ) async {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Modifier $field"),
        content: TextField(
          controller: controller,
          maxLines: 10,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ANNULER"),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              await db.updateGlobalContent({field: controller.text});
              if (navigator.mounted) navigator.pop();
            },
            child: const Text("ENREGISTRER"),
          ),
        ],
      ),
    );
  }
}

class _PageTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _PageTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: theme.textTheme.displayLarge?.copyWith(
            color: const Color(0xFFF8FAFC),
            fontSize: 30,
            letterSpacing: 5,
          ),
        ),
        const SizedBox(height: 12),
        const ArtisticSectionMark(),
        const SizedBox(height: 16),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: const Color(0xFFCBD5E1),
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? description;
  final List<Widget>? actions;

  const _InfoItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.description,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ArtisticSurface(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFFD7B646), size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFFF8FAFC),
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFFD7B646),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  if (description != null && description!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      description!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFDDE6F3),
                        height: 1.55,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (actions != null) ...[
              const SizedBox(width: 12),
              Wrap(spacing: 6, runSpacing: 6, children: actions!),
            ],
          ],
        ),
      ),
    );
  }
}
