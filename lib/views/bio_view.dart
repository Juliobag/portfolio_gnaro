import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../models/award.dart';
import '../models/experience.dart';
import '../models/formation.dart';
import 'admin/award_form.dart';
import 'admin/experience_form.dart';
import 'admin/formation_form.dart';
import 'admin/reorder_dialog.dart';

class BioView extends StatelessWidget {
  const BioView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final db = context.read<DatabaseService>();
    final user = context.watch<User?>();
    final isAdmin = user != null;

    return Scaffold(
      appBar: AppBar(title: const Text("BIOGRAPHIE")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Parcours", style: theme.textTheme.displayMedium),
            const SizedBox(height: 16),
            StreamBuilder(
              stream: db.getGlobalContent(),
              builder: (context, snapshot) {
                final bio = (snapshot.data?.data() as Map<String, dynamic>?)?['biography'] ?? "...";
                return GestureDetector(
                  onLongPress: () {
                    if (isAdmin) {
                      _editGlobalField(context, "biography", bio);
                    }
                  },
                  child: Text(bio, style: theme.textTheme.bodyLarge),
                );
              },
            ),
            
            const SizedBox(height: 40),
            _buildSectionHeader(
              context, 
              "Prix et Reconnaissances", 
              isAdmin, 
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AwardForm())),
              onReorder: () => _showReorderAwards(context, db),
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Award>>(
              stream: db.getAwards(),
              builder: (context, snapshot) {
                final awards = snapshot.data ?? [];
                return Column(
                  children: awards.map((a) => Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${a.title} (${a.year})",
                                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(a.description, style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                        if (isAdmin) 
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildAdminActionButton(
                                icon: Icons.edit, 
                                color: theme.colorScheme.secondary,
                                label: "MODIFIER",
                                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AwardForm(award: a)))
                              ),
                              _buildAdminActionButton(
                                icon: Icons.delete_outline, 
                                color: Colors.redAccent,
                                label: "SUPPRIMER",
                                onPressed: () => _confirmDelete(context, "ce prix", () => db.deleteAward(a.id))
                              ),
                            ],
                          ),
                      ],
                    ),
                  )).toList(),
                );
              },
            ),

            const SizedBox(height: 40),
            _buildSectionHeader(
              context, 
              "Expériences", 
              isAdmin, 
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExperienceForm())),
              onReorder: () => _showReorderExperiences(context, db),
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Experience>>(
              stream: db.getExperiences(),
              builder: (context, snapshot) {
                final experiences = snapshot.data ?? [];
                return Column(
                  children: experiences.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.title, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                              Text(e.organization, style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                              Text(e.period, style: theme.textTheme.bodySmall),
                              const SizedBox(height: 4),
                              Text(e.description, style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                        if (isAdmin)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildAdminActionButton(
                                icon: Icons.edit, 
                                color: theme.colorScheme.secondary,
                                label: "MODIFIER",
                                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ExperienceForm(experience: e)))
                              ),
                              _buildAdminActionButton(
                                icon: Icons.delete_outline, 
                                color: Colors.redAccent,
                                label: "SUPPRIMER",
                                onPressed: () => _confirmDelete(context, "cette expérience", () => db.deleteExperience(e.id))
                              ),
                            ],
                          ),
                      ],
                    ),
                  )).toList(),
                );
              },
            ),

            const SizedBox(height: 40),
            _buildSectionHeader(
              context, 
              "Formations", 
              isAdmin, 
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FormationForm())),
              onReorder: () => _showReorderFormations(context, db),
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Formation>>(
              stream: db.getFormations(),
              builder: (context, snapshot) {
                final formations = snapshot.data ?? [];
                return Column(
                  children: formations.map((f) => Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Icon(Icons.school_outlined, size: 16, color: theme.colorScheme.secondary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${f.date} — ${f.title}", style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                              Text("Animé par ${f.trainer}", style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
                            ],
                          ),
                        ),
                        if (isAdmin)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildAdminActionButton(
                                icon: Icons.edit, 
                                color: theme.colorScheme.secondary,
                                label: "MODIFIER",
                                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FormationForm(formation: f)))
                              ),
                              _buildAdminActionButton(
                                icon: Icons.delete_outline, 
                                color: Colors.redAccent,
                                label: "SUPPRIMER",
                                onPressed: () => _confirmDelete(context, "cette formation", () => db.deleteFormation(f.id))
                              ),
                            ],
                          ),
                      ],
                    ),
                  )).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    required String label,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: const Color(0xFF1E293B), // Slate 800
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 14, color: color),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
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

  Widget _buildSectionHeader(BuildContext context, String title, bool isAdmin, VoidCallback onAdd, {VoidCallback? onReorder}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.displayMedium)),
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
              backgroundColor: Theme.of(context).colorScheme.secondary,
              foregroundColor: Theme.of(context).colorScheme.primary,
              elevation: 4,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
        itemBuilder: (award) => Text(award.title, style: const TextStyle(color: Colors.white)),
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
        title: "Ordre des Expériences",
        initialItems: items,
        itemBuilder: (exp) => Text(exp.title, style: const TextStyle(color: Colors.white)),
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
        itemBuilder: (f) => Text(f.title, style: const TextStyle(color: Colors.white)),
        onSave: (newList) => db.updateFormationsOrder(newList),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String itemLabel, VoidCallback onDelete) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmation"),
        content: Text("Voulez-vous vraiment supprimer $itemLabel ? Cette action est irréversible."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("ANNULER"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("SUPPRIMER", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      onDelete();
    }
  }

  Future<void> _editGlobalField(BuildContext context, String field, String currentValue) async {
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
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ANNULER")),
          TextButton(
            onPressed: () async {
              await context.read<DatabaseService>().updateGlobalContent({field: controller.text});
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("ENREGISTRER"),
          ),
        ],
      ),
    );
  }
}
