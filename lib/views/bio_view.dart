import 'package:flutter/material.dart';
import '../data/portfolio_content.dart';
import '../models/experience.dart';
import '../models/formation.dart';

class BioView extends StatelessWidget {
  const BioView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text("BIOGRAPHIE")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Parcours", style: theme.textTheme.displayMedium),
            const SizedBox(height: 16),
            Text(PortfolioContent.biography, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 40),
            Text("Prix et Reconnaissances", style: theme.textTheme.displayMedium),
            const SizedBox(height: 16),
            ...PortfolioContent.awards.map((a) => Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("${a.title} (${a.year})",
                          style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(a.description, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                )),
            const SizedBox(height: 40),
            Text("Formations", style: theme.textTheme.displayMedium),
            const SizedBox(height: 16),
            ...PortfolioContent.training.map((f) => Padding(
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
                            Text(
                              "${f.date} — ${f.title}",
                              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              "Animé par ${f.trainer}",
                              style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 40),
            Text("Répertoire des œuvres", style: theme.textTheme.displayMedium),
            const SizedBox(height: 16),
            ...PortfolioContent.cycles.expand((c) => c.pieces).map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.title, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(p.summary, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
