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

class BioView extends StatelessWidget {
  const BioView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final db = context.read<DatabaseService>();
    final auth = context.read<AuthService>();
    final isAdmin = auth.isAdmin;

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
            _buildSectionHeader(context, "Prix et Reconnaissances", isAdmin, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AwardForm()))),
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
                        if (isAdmin) ...[
                          IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AwardForm(award: a)))),
                          IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.redAccent), onPressed: () => db.deleteAward(a.id)),
                        ]
                      ],
                    ),
                  )).toList(),
                );
              },
            ),

            const SizedBox(height: 40),
            _buildSectionHeader(context, "Expériences", isAdmin, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExperienceForm()))),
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
                        if (isAdmin) ...[
                          IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ExperienceForm(experience: e)))),
                          IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.redAccent), onPressed: () => db.deleteExperience(e.id)),
                        ]
                      ],
                    ),
                  )).toList(),
                );
              },
            ),

            const SizedBox(height: 40),
            _buildSectionHeader(context, "Formations", isAdmin, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FormationForm()))),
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
                        if (isAdmin) ...[
                          IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FormationForm(formation: f)))),
                          IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.redAccent), onPressed: () => db.deleteFormation(f.id)),
                        ]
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

  Widget _buildSectionHeader(BuildContext context, String title, bool isAdmin, VoidCallback onAdd) {
    return Row(
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.displayMedium)),
        if (isAdmin)
          IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: onAdd),
      ],
    );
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
