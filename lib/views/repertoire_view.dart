import 'package:flutter/material.dart';
import '../data/portfolio_content.dart';
import 'piece_detail_view.dart';

class RepertoireView extends StatelessWidget {
  const RepertoireView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "RÉPERTOIRE",
          style: theme.textTheme.labelLarge?.copyWith(letterSpacing: 4),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
        itemCount: PortfolioContent.cycles.length,
        itemBuilder: (context, index) {
          final cycle = PortfolioContent.cycles[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cycle.title.toUpperCase(),
                style: theme.textTheme.displayMedium?.copyWith(
                  letterSpacing: 2,
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                ),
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
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.9,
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
                        child: Column(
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
                              flex: 5,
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
                                        fontSize: 15,
                                        color: theme.textTheme.bodyLarge?.color,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      height: 1,
                                      width: 20,
                                      color: theme.colorScheme.secondary,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      piece.summary,
                                      textAlign: TextAlign.center,
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontStyle: FontStyle.italic,
                                        height: 1.2,
                                        fontSize: 12,
                                        color: theme.textTheme.bodyMedium?.color?.withOpacity(0.9),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      "DÉCOUVRIR",
                                      style: TextStyle(
                                        fontSize: 9,
                                        letterSpacing: 2,
                                        color: theme.colorScheme.secondary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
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
              if (index < PortfolioContent.cycles.length - 1)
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
      ),
    );
  }
}
