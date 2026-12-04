import 'item.dart';

class MatchResult {
  final Item lostItem;
  final Item foundItem;
  final int score; // 0 à 100
  final String explanation;

  MatchResult({
    required this.lostItem,
    required this.foundItem,
    required this.score,
    required this.explanation,
  });

  factory MatchResult.fromJson(Map<String, dynamic> json) {
    return MatchResult(
      lostItem: Item.fromJson(json['lostItem'] ?? {}),
      foundItem: Item.fromJson(json['foundItem'] ?? {}),
      score: (json['score'] as num?)?.toInt() ?? 0,
      explanation: json['explanation'] ?? json['details'] ?? 'Correspondance trouvée',
    );
  }
}
