import '../models/item.dart';
import '../models/match_result.dart';
import 'item_service.dart';

class MatchingService {
  static Future<List<MatchResult>> getMatches({Item? referenceItem}) async {
    final allItems = await ItemService.getItems();
    final lostItems = allItems.where((i) => i.isLost && i.isActive).toList();
    final foundItems = allItems.where((i) => i.isFound && i.isActive).toList();

    List<MatchResult> results = [];

    if (referenceItem != null) {
      // Matching ciblé sur une annonce
      final targets = referenceItem.isLost ? foundItems : lostItems;
      for (final target in targets) {
        final lost = referenceItem.isLost ? referenceItem : target;
        final found = referenceItem.isLost ? target : referenceItem;
        final scoreAndExp = calculateMatch(lost, found);
        if (scoreAndExp.score >= 20) {
          results.add(MatchResult(
            lostItem: lost,
            foundItem: found,
            score: scoreAndExp.score,
            explanation: scoreAndExp.explanation,
          ));
        }
      }
    } else {
      // Matching global entre tous les objets perdus et trouvés
      for (final lost in lostItems) {
        for (final found in foundItems) {
          final scoreAndExp = calculateMatch(lost, found);
          if (scoreAndExp.score >= 20) {
            results.add(MatchResult(
              lostItem: lost,
              foundItem: found,
              score: scoreAndExp.score,
              explanation: scoreAndExp.explanation,
            ));
          }
        }
      }
    }

    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  /// Implémentation conforme à la logique du service SOAP `MatchingService`
  static ({int score, String explanation}) calculateMatch(Item lost, Item found) {
    int score = 0;
    List<String> criteria = [];

    // 1. Mêmes catégories (+40)
    final bool categorySame = lost.categoryId == found.categoryId;
    if (categorySame) {
      score += 40;
      criteria.add('Même catégorie');
    }

    // 2. Mots-clés communs (+10 par mot, max 30)
    final lostWords = _extractWords('${lost.title} ${lost.description}');
    final foundWords = _extractWords('${found.title} ${found.description}');
    final commonWords = lostWords.intersection(foundWords);
    if (commonWords.isNotEmpty) {
      final keywordScore = (commonWords.length * 10).clamp(0, 30);
      score += keywordScore;
      criteria.add('${commonWords.length} mot(s)-clé(s) commun(s) (${commonWords.take(3).join(', ')})');
    }

    // 3. Zone similaire (+20)
    final lostAreaWords = _extractWords(lost.area);
    final foundAreaWords = _extractWords(found.area);
    final commonArea = lostAreaWords.intersection(foundAreaWords);
    if (commonArea.isNotEmpty || lost.area.toLowerCase() == found.area.toLowerCase()) {
      score += 20;
      criteria.add('Même zone géographique (${lost.area})');
    }

    // 4. Proximité de date (+10 si <= 3 jours, +5 si <= 7 jours)
    try {
      final lostDate = DateTime.parse(lost.dateOccurred);
      final foundDate = DateTime.parse(found.dateOccurred);
      final daysDiff = lostDate.difference(foundDate).inDays.abs();

      if (daysDiff <= 3) {
        score += 10;
        criteria.add('Événements survenus à $daysDiff jour(s) d\'intervalle');
      } else if (daysDiff <= 7) {
        score += 5;
        criteria.add('Événements dans la même semaine ($daysDiff jours)');
      }
    } catch (_) {}

    final finalScore = score.clamp(0, 100);
    final explanation = criteria.isEmpty
        ? 'Aucun critère significatif commun'
        : criteria.join(' • ');

    return (score: finalScore, explanation: explanation);
  }

  static Set<String> _extractWords(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s\u00C0-\u017F]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 3 && !_stopWords.contains(w))
        .toSet();
  }

  static const _stopWords = {
    'dans', 'avec', 'pour', 'sur', 'pres', 'près', 'vers', 'sous', 'sans',
    'cette', 'ceci', 'cela', 'votre', 'notre', 'mon', 'ma', 'mes', 'tes', 'ses',
    'parc', 'station', 'rue', 'avenue', 'place', 'centre', 'ville'
  };
}
