import '../data/portfolio_content.dart';
import '../services/database_service.dart';
import 'package:flutter/foundation.dart';

class MigrationHelper {
  static Future<void> migrateToFirestore(DatabaseService db) async {
    debugPrint("--- Début de la migration ---");

    try {
      // 1. Global Content
      await db.updateGlobalContent({
        'authorName': PortfolioContent.authorName,
        'authorImageUrl': PortfolioContent.authorImageUrl,
        'biography': PortfolioContent.biography,
        'vision': PortfolioContent.vision,
      });
      debugPrint("✅ Global Content migré");

      // 2. Awards
      for (var award in PortfolioContent.awards) {
        await db.addAward(award);
      }
      debugPrint("✅ Awards migrés");

      // 3. Formations
      for (var formation in PortfolioContent.training) {
        await db.addFormation(formation);
      }
      debugPrint("✅ Formations migrées");

      // 4. Cycles & Pieces
      for (var cycle in PortfolioContent.cycles) {
        await db.addCycle(cycle);
      }
      debugPrint("✅ Cycles et Pièces migrés");

      debugPrint("--- Migration terminée avec succès ---");
    } catch (e) {
      debugPrint("❌ Erreur de migration : $e");
    }
  }
}
